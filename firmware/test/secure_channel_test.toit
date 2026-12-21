import encoding.base64
import encoding.hex
import ..src.crypto show encrypt-cbc-hmac
import ..src.secure_channel
import .test_util

/**
Encodes a server-to-device frame using the exact same wire format the host uses.
*/
encode-s2d-frame_ keys/SessionKeys seq/int plaintext/string -> string:
  seq-hex := "$(%016x seq)"
  aad := "EVM_FRAME|S2D|$seq-hex".to-byte-array
  box := encrypt-cbc-hmac
      --enc-key=keys.s2d-enc
      --mac-key=keys.s2d-mac
      --plaintext=plaintext.to-byte-array
      --aad=aad
  return "SEC $seq-hex $(hex.encode box.iv) $(base64.encode box.ciphertext) $(hex.encode box.mac)"

run-secure-channel-tests -> none:
  runner := TestRunner "secure_channel"

  dmk := ByteArray 32: (it + 1)
  ns := ByteArray 32: (it + 10)
  nd := ByteArray 32: (it + 50)

  runner.test "SessionKeys.derive is deterministic and separates directions" ::
    k1 := SessionKeys.derive
        --device-id="EVM-S3-001"
        --dmk=dmk
        --server-nonce=ns
        --device-nonce=nd
    k2 := SessionKeys.derive
        --device-id="EVM-S3-001"
        --dmk=dmk
        --server-nonce=ns
        --device-nonce=nd

    assert-bytes-eq k1.s2d-enc k2.s2d-enc
    assert-bytes-eq k1.s2d-mac k2.s2d-mac
    assert-bytes-eq k1.d2s-enc k2.d2s-enc
    assert-bytes-eq k1.d2s-mac k2.d2s-mac
    assert-eq k1.device-proof-hex k2.device-proof-hex
    assert-eq k1.server-proof-hex k2.server-proof-hex
    assert-neq k1.device-proof-hex k1.server-proof-hex
    assert-eq k1.device-proof-hex.size 64
    assert-eq k1.server-proof-hex.size 64

    // Different device ID produces different proofs
    k3 := SessionKeys.derive
        --device-id="EVM-S3-002"
        --dmk=dmk
        --server-nonce=ns
        --device-nonce=nd
    assert-neq k1.device-proof-hex k3.device-proof-hex
    assert-neq k1.server-proof-hex k3.server-proof-hex

  runner.test "SessionKeys.wipe zeroes all symmetric keys" ::
    k := SessionKeys.derive
        --device-id="EVM-S3-001"
        --dmk=dmk
        --server-nonce=ns
        --device-nonce=nd
    k.wipe
    zeros := ByteArray 32
    assert-bytes-eq k.s2d-enc zeros
    assert-bytes-eq k.s2d-mac zeros
    assert-bytes-eq k.d2s-enc zeros
    assert-bytes-eq k.d2s-mac zeros

  runner.test "SecureChannelCodec encode/decode and strict sequence tracking" ::
    dev-keys := SessionKeys.derive
        --device-id="EVM-S3-001"
        --dmk=dmk
        --server-nonce=ns
        --device-nonce=nd
    srv-keys := SessionKeys.derive
        --device-id="EVM-S3-001"
        --dmk=dmk
        --server-nonce=ns
        --device-nonce=nd
    codec := SecureChannelCodec dev-keys

    // D2S encode increments sequence numbers
    f1 := codec.encode-line "OK first"
    f2 := codec.encode-line "OK second"
    assert-true (f1.starts-with "SEC 0000000000000001 ")
    assert-true (f2.starts-with "SEC 0000000000000002 ")

    // S2D decode succeeds strictly in sequence order
    s1 := encode-s2d-frame_ srv-keys 1 "PING"
    s2 := encode-s2d-frame_ srv-keys 2 "INFO"
    assert-eq (codec.decode-line s1) "PING"
    assert-eq (codec.decode-line s2) "INFO"

    // Replay of frame 2 rejected
    assert-throws :: codec.decode-line s2
    // Out-of-order frame 4 (skipping 3) rejected
    s4 := encode-s2d-frame_ srv-keys 4 "SKIP"
    assert-throws :: codec.decode-line s4
    // Frame 3 is still accepted because rejected frames did not advance rx-seq_
    s3 := encode-s2d-frame_ srv-keys 3 "INFO"
    assert-eq (codec.decode-line s3) "INFO"

    codec.close
    assert-bytes-eq dev-keys.s2d-enc (ByteArray 32)

  runner.test "SecureChannelCodec rejects malformed and tampered frames" ::
    dev-keys := SessionKeys.derive
        --device-id="EVM-S3-001"
        --dmk=dmk
        --server-nonce=ns
        --device-nonce=nd
    srv-keys := SessionKeys.derive
        --device-id="EVM-S3-001"
        --dmk=dmk
        --server-nonce=ns
        --device-nonce=nd
    codec := SecureChannelCodec dev-keys

    assert-throws :: codec.decode-line "PING"
    assert-throws :: codec.decode-line "SEC 0000000000000001 bad"
    assert-throws :: codec.decode-line "SEC 0000000000000001 zz AA bb"

    // Tampered MAC
    valid := encode-s2d-frame_ srv-keys 1 "INFO"
    last := valid[valid.size - 1]
    flipped := last == '0' ? "1" : "0"
    tampered := valid[0 .. valid.size - 1] + flipped
    assert-throws :: codec.decode-line tampered

    codec.close

  runner.finish

main:
  run-secure-channel-tests
