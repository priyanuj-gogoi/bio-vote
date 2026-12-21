import io
import uart
import .constants show FP-BAUD PIN-FP-RX PIN-FP-TX TEMPLATE-LEN

// R307 sensor and driver status codes.
FPM-OK ::= 0x00
FPM-NO-FINGER-CODE ::= 0x02
FPM-ERR-MESSY-IMG ::= 0x06
FPM-ERR-FEW-FEATURES ::= 0x07
FPM-NO-MATCH ::= 0x08
FPM-ERR-NO-VALID-IMG ::= 0x15
FPM-ERR-COMM ::= 100
FPM-ERR-FORMAT ::= 101
FPM-ERR-PACKET ::= 102
FPM-ERR-TIMEOUT ::= 103
FPM-ERR-OVERFLOW ::= 104
FPM-NO-FINGER ::= 240

/**
Result of a 1:1 template match operation on the sensor.
*/
class MatchResult:
  code/int
  score/int

  constructor .code .score:

/**
Result of uploading a fingerprint template from a sensor character buffer.
*/
class UploadResult:
  code/int
  template/ByteArray?

  constructor .code .template:

class Packet_:
  pid/int
  payload/ByteArray

  constructor .pid .payload:

/**
Driver for the R307 optical fingerprint reader over UART.

Call $begin before issuing commands, and call $close when done.
*/
class R307Sensor:
  static HEADER-HI_ ::= 0xEF
  static HEADER-LO_ ::= 0x01
  static DEFAULT-ADDR_ ::= 0xFFFF_FFFF

  static PID-COMMAND_ ::= 0x01
  static PID-DATA_ ::= 0x02
  static PID-ACK_ ::= 0x07
  static PID-END-DATA_ ::= 0x08

  static CMD-GET-IMAGE_ ::= 0x01
  static CMD-IMG-2-TZ_ ::= 0x02
  static CMD-MATCH_ ::= 0x03
  static CMD-REG-MODEL_ ::= 0x05
  static CMD-UP-CHAR_ ::= 0x08
  static CMD-DOWN-CHAR_ ::= 0x09
  static CMD-VERIFY-PWD_ ::= 0x13

  static DOWNLOAD-CHUNK-SIZE_ ::= 128
  static MAX-PACKET-LEN_ ::= 258  // 256-byte max payload plus 2-byte checksum.

  static BEGIN-RETRIES_ ::= 3
  static BEGIN-VERIFY-TIMEOUT-MS_ ::= 400
  static DOWNLOAD-ACK-DELAY-MS_ ::= 20
  static DOWNLOAD-CHUNK-DELAY-MS_ ::= 15
  static SETTLE-DELAY-MS_ ::= 300
  static IDLE-RETRY-LIMIT_ ::= 2

  port_/uart.Port? := null
  reader_/io.Reader? := null
  writer_/io.Writer? := null

  constructor --reader/io.Reader?=null --writer/io.Writer?=null:
    reader_ = reader
    writer_ = writer

  /**
  Opens the sensor UART and verifies the default sensor password.

  Uses `--large-buffers` so 768-byte template uploads do not overflow the
  default 768-byte RX buffer, and retries `PS_VfyPwd` in case the module is
  still finishing cold boot.
  */
  begin -> bool:
    close
    succeeded := false
    port/uart.Port? := null

    catch --trace:
      try:
        port = uart.Port
            --tx=PIN-FP-TX
            --rx=PIN-FP-RX
            --baud-rate=FP-BAUD
            --large-buffers
        port_ = port
        sleep --ms=300
        BEGIN-RETRIES_.repeat: |attempt|
          if verify-password --timeout-ms=BEGIN-VERIFY-TIMEOUT-MS_:
            succeeded = true
            return true
          if attempt + 1 < BEGIN-RETRIES_:
            sleep --ms=150
      finally:
        if not succeeded:
          port_ = null
          if port: port.close
    return false

  /**
  Closes the UART port and releases the associated GPIO pins.
  */
  close -> none:
    if port_:
      port_.close
      port_ = null

  /**
  Discards any unread bytes currently queued in the UART receive buffer.
  */
  flush-rx -> none:
    if reader_:
      // Test stream reader: no hardware UART buffer to drain.
      return
    port := port_
    if not port: return
    reader := port.in
    reader.clear
    while true:
      chunk/ByteArray? := null
      catch --unwind=(: it != DEADLINE-EXCEEDED-ERROR):
        with-timeout --ms=2:
          chunk = reader.read
      if not chunk or chunk.is-empty: break

  write-packet_ pid/int payload/ByteArray -> none:
    writer := writer_
    port := port_
    if not writer and not port: return
    len := payload.size + 2
    pkt := ByteArray (9 + len)
    pkt[0] = HEADER-HI_
    pkt[1] = HEADER-LO_
    io.BIG-ENDIAN.put-uint32 pkt 2 DEFAULT-ADDR_
    pkt[6] = pid
    io.BIG-ENDIAN.put-uint16 pkt 7 len
    pkt.replace 9 payload

    sum := pid + pkt[7] + pkt[8]
    payload.do: sum += it
    io.BIG-ENDIAN.put-uint16 pkt (9 + payload.size) (sum & 0xFFFF)
    if writer:
      writer.write pkt
    else if port:
      port.out.write pkt

  read-packet_ --timeout-ms/int=2_000 -> Packet_?:
    reader := reader_
    port := port_
    if not reader and not port: return null
    in-reader := reader ? reader : port.in
    catch --unwind=(: it != DEADLINE-EXCEEDED-ERROR):
      with-timeout --ms=timeout-ms:
        prev := 0
        while true:
          b := in-reader.read-byte
          if prev == HEADER-HI_ and b == HEADER-LO_: break
          prev = b

        hdr := in-reader.read-bytes 7
        pid := hdr[4]
        len := io.BIG-ENDIAN.uint16 hdr 5
        if len < 2 or len > MAX-PACKET-LEN_:
          return null
        payload-len := len - 2
        payload := payload-len > 0 ? (in-reader.read-bytes payload-len) : #[]
        csum := in-reader.read-bytes 2

        expected-sum := pid + hdr[5] + hdr[6]
        payload.do: expected-sum += it
        actual-sum := io.BIG-ENDIAN.uint16 csum 0
        if (expected-sum & 0xFFFF) != actual-sum:
          return null
        return Packet_ pid payload
    return null

  command-ack_ payload/ByteArray --timeout-ms/int=2_000 -> int:
    flush-rx
    write-packet_ PID-COMMAND_ payload
    pkt := read-packet_ --timeout-ms=timeout-ms
    if not pkt or pkt.pid != PID-ACK_: return FPM-ERR-COMM
    if pkt.payload.is-empty: return FPM-ERR-FORMAT
    return pkt.payload[0]

  /**
  Verifies the default all-zero sensor password (`PS_VfyPwd`).
  */
  verify-password --timeout-ms/int=2_000 -> bool:
    return (command-ack_ #[CMD-VERIFY-PWD_, 0x00, 0x00, 0x00, 0x00] --timeout-ms=timeout-ms) == FPM-OK

  /**
  Requests a fingerprint image capture (`PS_GetImage`).
  */
  get-image -> int:
    return command-ack_ #[CMD-GET-IMAGE_]

  /**
  Converts the captured image into a character template in buffer $buf (`1` or `2`).
  */
  image-to-tz buf/int -> int:
    return command-ack_ #[CMD-IMG-2-TZ_, buf]

  is-retryable-capture-code_ code/int -> bool:
    return code == FPM-NO-FINGER-CODE
        or code == FPM-ERR-MESSY-IMG
        or code == FPM-ERR-FEW-FEATURES
        or code == FPM-ERR-NO-VALID-IMG

  /**
  Waits up to $timeout-ms milliseconds for a stable finger placement and stores
    its character file in buffer $buf.

  Retries transient image-quality conversion codes (`0x06`, `0x07`, `0x15`) so
    narrower or dry fingers have time to settle on the optical prism.
  */
  capture buf/int timeout-ms/int -> int:
    deadline-us := Time.monotonic-us
        + (timeout-ms * Duration.MICROSECONDS-PER-MILLISECOND)
    last-err := FPM-NO-FINGER
    short-poll := timeout-ms < 1_000
    short-attempts := 0

    while Time.monotonic-us < deadline-us:
      img := get-image
      if img == FPM-OK:
        sleep --ms=SETTLE-DELAY-MS_
        settled := get-image
        if settled == FPM-OK:
          tz := image-to-tz buf
          if tz == FPM-OK:
            return FPM-OK
          if not (is-retryable-capture-code_ tz):
            return tz
          last-err = tz
        else if settled != FPM-NO-FINGER-CODE:
          return settled
        if short-poll:
          short-attempts++
          if short-attempts < IDLE-RETRY-LIMIT_:
            deadline-us = Time.monotonic-us
                + (250 * Duration.MICROSECONDS-PER-MILLISECOND)
          else:
            return last-err
        sleep --ms=80
        continue
      else if img != FPM-NO-FINGER-CODE:
        return img
      sleep --ms=50
    return last-err

  /**
  Waits up to $timeout-ms milliseconds until no finger is detected on the sensor.
  */
  wait-removal --timeout-ms/int=10_000 -> none:
    deadline-us := Time.monotonic-us
        + (timeout-ms * Duration.MICROSECONDS-PER-MILLISECOND)
    while get-image != FPM-NO-FINGER-CODE:
      if Time.monotonic-us >= deadline-us: break
      sleep --ms=100
    sleep --ms=500

  /**
  Combines character buffers 1 and 2 into a merged fingerprint model (`PS_RegModel`).
  */
  merge-to-model -> int:
    return command-ack_ #[CMD-REG-MODEL_]

  /**
  Uploads the template ($TEMPLATE-LEN bytes) from sensor buffer $buf to the host.
  */
  upload buf/int -> UploadResult:
    ack := command-ack_ #[CMD-UP-CHAR_, buf]
    if ack != FPM-OK:
      return UploadResult ack null

    out := ByteArray TEMPLATE-LEN
    pos := 0
    while true:
      pkt := read-packet_ --timeout-ms=2_000
      if not pkt: return UploadResult FPM-ERR-TIMEOUT null
      if pos + pkt.payload.size > TEMPLATE-LEN:
        return UploadResult FPM-ERR-OVERFLOW null
      out.replace pos pkt.payload
      pos += pkt.payload.size
      if pkt.pid == PID-END-DATA_: break
      if pkt.pid != PID-DATA_: return UploadResult FPM-ERR-PACKET null
    if pos != TEMPLATE-LEN:
      return UploadResult FPM-ERR-FORMAT null
    return UploadResult FPM-OK out

  /**
  Downloads template $data from the host into sensor character buffer $buf.
  */
  download buf/int data/ByteArray -> int:
    if data.is-empty: return FPM-ERR-FORMAT
    ack := command-ack_ #[CMD-DOWN-CHAR_, buf]
    if ack != FPM-OK:
      return ack
    sleep --ms=DOWNLOAD-ACK-DELAY-MS_
    sent := 0
    while sent < data.size:
      take := min DOWNLOAD-CHUNK-SIZE_ (data.size - sent)
      last := (sent + take) >= data.size
      pid := last ? PID-END-DATA_ : PID-DATA_
      write-packet_ pid data[sent .. sent + take]
      sent += take
      if not last:
        sleep --ms=DOWNLOAD-CHUNK-DELAY-MS_
    return FPM-OK

  /**
  Matches character buffer 1 against character buffer 2 (`PS_Match`).
  */
  match -> MatchResult:
    flush-rx
    write-packet_ PID-COMMAND_ #[CMD-MATCH_]
    pkt := read-packet_ --timeout-ms=2_000
    if not pkt or pkt.pid != PID-ACK_: return MatchResult FPM-ERR-COMM 0
    if pkt.payload.size < 3: return MatchResult FPM-ERR-FORMAT 0
    score := io.BIG-ENDIAN.uint16 pkt.payload 1
    return MatchResult pkt.payload[0] score
