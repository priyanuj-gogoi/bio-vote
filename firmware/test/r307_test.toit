import io
import ..src.constants show TEMPLATE-LEN
import ..src.r307
import .test_util

/**
Builds a valid R307 binary packet with header, default address, PID, length,
  payload, and big-endian checksum.
*/
build-r307-packet pid/int payload/ByteArray -> ByteArray:
  len := payload.size + 2
  pkt := ByteArray (9 + len)
  pkt[0] = 0xEF
  pkt[1] = 0x01
  io.BIG-ENDIAN.put-uint32 pkt 2 0xFFFF_FFFF
  pkt[6] = pid
  io.BIG-ENDIAN.put-uint16 pkt 7 len
  pkt.replace 9 payload
  sum := pid + pkt[7] + pkt[8]
  payload.do: sum += it
  io.BIG-ENDIAN.put-uint16 pkt (9 + payload.size) (sum & 0xFFFF)
  return pkt

/**
Simple in-memory writer capturing packets emitted by R307Sensor.
*/
class CaptureWriter extends io.Writer:
  buf/io.Buffer ::= io.Buffer

  try-write_ data/io.Data from/int to/int -> int:
    buf.write data from to
    return to - from

  bytes -> ByteArray:
    return buf.bytes

run-r307-tests -> none:
  runner := TestRunner "r307"

  runner.test "verify-password encodes command packet and parses ACK" ::
    out := CaptureWriter
    in := io.Reader (build-r307-packet 0x07 #[FPM-OK])
    sensor := R307Sensor --reader=in --writer=out
    assert-true sensor.verify-password

    // Verify wire packet written to sensor: EF 01 FF FF FF FF 01 00 07 13 00 00 00 00 00 1B
    expected := build-r307-packet 0x01 #[0x13, 0x00, 0x00, 0x00, 0x00]
    assert-bytes-eq out.bytes expected

  runner.test "verify-password returns false on non-OK ACK or bad checksum" ::
    in-err := io.Reader (build-r307-packet 0x07 #[0x13])
    s1 := R307Sensor --reader=in-err --writer=CaptureWriter
    assert-false s1.verify-password

    bad := (build-r307-packet 0x07 #[FPM-OK]).copy
    bad[bad.size - 1] ^= 0xFF
    s2 := R307Sensor --reader=(io.Reader bad) --writer=CaptureWriter
    assert-false s2.verify-password

  runner.test "header sync skips leading noise bytes" ::
    buf := io.Buffer
    buf.write #[0x00, 0xAA, 0xEF, 0x00]
    buf.write (build-r307-packet 0x07 #[FPM-OK])
    sensor := R307Sensor --reader=(io.Reader buf.bytes) --writer=CaptureWriter
    assert-eq sensor.get-image FPM-OK

  runner.test "image-to-tz and merge-to-model commands" ::
    out := CaptureWriter
    buf := io.Buffer
    buf.write (build-r307-packet 0x07 #[FPM-OK])
    buf.write (build-r307-packet 0x07 #[FPM-OK])
    sensor := R307Sensor --reader=(io.Reader buf.bytes) --writer=out
    assert-eq (sensor.image-to-tz 2) FPM-OK
    assert-eq sensor.merge-to-model FPM-OK

    expected := io.Buffer
    expected.write (build-r307-packet 0x01 #[0x02, 2])
    expected.write (build-r307-packet 0x01 #[0x05])
    assert-bytes-eq out.bytes expected.bytes

  runner.test "upload reassembles 768-byte template across DATA and END packets" ::
    tmpl := ByteArray TEMPLATE-LEN: (it & 0xFF)
    buf := io.Buffer
    buf.write (build-r307-packet 0x07 #[FPM-OK])
    // Send in 256-byte chunks: DATA, DATA, END_DATA
    buf.write (build-r307-packet 0x02 tmpl[0 .. 256])
    buf.write (build-r307-packet 0x02 tmpl[256 .. 512])
    buf.write (build-r307-packet 0x08 tmpl[512 .. 768])

    sensor := R307Sensor --reader=(io.Reader buf.bytes) --writer=CaptureWriter
    res := sensor.upload 1
    assert-eq res.code FPM-OK
    assert-not-null res.template
    assert-bytes-eq res.template tmpl

  runner.test "upload detects short, overflow, and bad PID responses" ::
    // Short template
    short-buf := io.Buffer
    short-buf.write (build-r307-packet 0x07 #[FPM-OK])
    short-buf.write (build-r307-packet 0x08 (ByteArray 100))
    s1 := R307Sensor --reader=(io.Reader short-buf.bytes) --writer=CaptureWriter
    assert-eq (s1.upload 1).code FPM-ERR-FORMAT

    // Overflow template
    over-buf := io.Buffer
    over-buf.write (build-r307-packet 0x07 #[FPM-OK])
    3.repeat: over-buf.write (build-r307-packet 0x02 (ByteArray 256))
    over-buf.write (build-r307-packet 0x08 #[1])
    s2 := R307Sensor --reader=(io.Reader over-buf.bytes) --writer=CaptureWriter
    assert-eq (s2.upload 1).code FPM-ERR-OVERFLOW

    // Unexpected PID
    bad-pid := io.Buffer
    bad-pid.write (build-r307-packet 0x07 #[FPM-OK])
    bad-pid.write (build-r307-packet 0x07 (ByteArray 16))
    s3 := R307Sensor --reader=(io.Reader bad-pid.bytes) --writer=CaptureWriter
    assert-eq (s3.upload 1).code FPM-ERR-PACKET

  runner.test "download splits template into 128-byte chunks ending with END_DATA" ::
    out := CaptureWriter
    in := io.Reader (build-r307-packet 0x07 #[FPM-OK])
    sensor := R307Sensor --reader=in --writer=out
    tmpl := ByteArray 300: ((it * 3) & 0xFF)
    assert-eq (sensor.download 2 tmpl) FPM-OK

    expected := io.Buffer
    expected.write (build-r307-packet 0x01 #[0x09, 2])
    expected.write (build-r307-packet 0x02 tmpl[0 .. 128])
    expected.write (build-r307-packet 0x02 tmpl[128 .. 256])
    expected.write (build-r307-packet 0x08 tmpl[256 .. 300])
    assert-bytes-eq out.bytes expected.bytes

    // Empty template rejected
    assert-eq (sensor.download 2 #[]) FPM-ERR-FORMAT

  runner.test "match parses big-endian score and handles malformed payload" ::
    m-buf := build-r307-packet 0x07 #[FPM-OK, 0x01, 0x2C]  // score = 300
    s1 := R307Sensor --reader=(io.Reader m-buf) --writer=CaptureWriter
    r1 := s1.match
    assert-eq r1.code FPM-OK
    assert-eq r1.score 300

    bad-buf := build-r307-packet 0x07 #[FPM-OK]
    s2 := R307Sensor --reader=(io.Reader bad-buf) --writer=CaptureWriter
    r2 := s2.match
    assert-eq r2.code FPM-ERR-FORMAT
    assert-eq r2.score 0

  runner.finish

main:
  run-r307-tests
