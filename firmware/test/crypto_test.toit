import encoding.hex
import ..src.crypto
import .test_util

run-crypto-tests -> none:
  runner := TestRunner "crypto"

  runner.test "concat-bytes joins multiple chunks" ::
    joined := concat-bytes [#[1, 2], #[], #[3, 4, 5]]
    assert-bytes-eq joined #[1, 2, 3, 4, 5]

  runner.test "random-bytes returns requested length" ::
    a := random-bytes 32
    b := random-bytes 32
    assert-eq a.size 32
    assert-eq b.size 32
    assert-false (constant-time-equals a b) "two random 32-byte keys should differ"

  runner.test "wipe-bytes zeroes buffer and ignores null" ::
    buf := #[1, 2, 3, 4]
    wipe-bytes buf
    assert-bytes-eq buf #[0, 0, 0, 0]
    wipe-bytes null

  runner.test "decode-hex-exact validates length and characters" ::
    ok := decode-hex-exact "000aFf10" 4
    assert-not-null ok
    assert-bytes-eq ok #[0x00, 0x0A, 0xFF, 0x10]
    assert-null (decode-hex-exact "000a" 4) "short hex"
    assert-null (decode-hex-exact "000aFf1099" 4) "long hex"
    assert-null (decode-hex-exact "zz0aFf10" 4) "invalid hex"

  runner.test "constant-time-equals" ::
    assert-true (constant-time-equals #[1, 2, 3] #[1, 2, 3])
    assert-false (constant-time-equals #[1, 2, 3] #[1, 2, 4])
    assert-false (constant-time-equals #[1, 2, 3] #[1, 2])

  runner.test "sha256-bytes matches standard vector for abc" ::
    digest := hex.encode (sha256-bytes "abc".to-byte-array)
    assert-eq
        digest
        "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"

  runner.test "hmac-sha256 matches RFC 4231 test case 2" ::
    tag := hmac-sha256-hex "Jefe".to-byte-array "what do ya want for nothing?".to-byte-array
    assert-eq
        tag
        "5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843"

  runner.test "hkdf-sha256 matches RFC 5869 test case 1" ::
    ikm := ByteArray 22: 0x0B
    salt := hex.decode "000102030405060708090a0b0c"
    info := hex.decode "f0f1f2f3f4f5f6f7f8f9"
    okm := hkdf-sha256 ikm --salt=salt --info=info --length=42
    assert-eq
        (hex.encode okm)
        "3cb25f25faacd57a90434f64d0362f2a2d2d0a90cf1a5a4c5db02d56ecc4c5bf34007208d5b887185865"

  runner.test "hkdf-sha256 rejects negative and oversized lengths" ::
    prk := ByteArray 32: 1
    assert-throws :: hkdf-expand prk #[] -1
    assert-throws :: hkdf-expand prk #[] (255 * 32 + 1)

  runner.test "pkcs7 pad and unpad roundtrip including block boundary" ::
    [0, 1, 15, 16, 17, 31, 32].do: |n|
      plain := ByteArray n: it & 0xFF
      padded := pkcs7-pad plain
      assert-eq (padded.size % 16) 0
      assert-true padded.size > n
      assert-bytes-eq (pkcs7-unpad padded) plain

  runner.test "pkcs7-unpad rejects invalid inputs" ::
    assert-throws :: pkcs7-unpad #[]
    assert-throws :: pkcs7-unpad (ByteArray 15: 1)
    bad-pad := ByteArray 16: 0
    bad-pad[15] = 0
    assert-throws :: pkcs7-unpad bad-pad
    bad-pad[15] = 17
    assert-throws :: pkcs7-unpad bad-pad
    mismatch := ByteArray 16: 0
    mismatch[14] = 1
    mismatch[15] = 2
    assert-throws :: pkcs7-unpad mismatch

  runner.test "encrypt-cbc-hmac and decrypt-cbc-hmac roundtrip" ::
    enc-key := ByteArray 32: (it + 1)
    mac-key := ByteArray 32: (it + 33)
    plain := "Bio-Vote secret payload".to-byte-array
    aad := "ctx|1".to-byte-array
    box := encrypt-cbc-hmac
        --enc-key=enc-key
        --mac-key=mac-key
        --plaintext=plain
        --aad=aad
    opened := decrypt-cbc-hmac
        --enc-key=enc-key
        --mac-key=mac-key
        --iv=box.iv
        --ciphertext=box.ciphertext
        --mac=box.mac
        --aad=aad
    assert-bytes-eq opened plain

  runner.test "decrypt-cbc-hmac rejects tampering and malformed payloads" ::
    enc-key := ByteArray 32: (it + 5)
    mac-key := ByteArray 32: (it + 40)
    plain := "tamper check".to-byte-array
    aad := "aad|ok".to-byte-array
    box := encrypt-cbc-hmac
        --enc-key=enc-key
        --mac-key=mac-key
        --plaintext=plain
        --aad=aad

    // Wrong AAD
    assert-throws ::
      decrypt-cbc-hmac
          --enc-key=enc-key
          --mac-key=mac-key
          --iv=box.iv
          --ciphertext=box.ciphertext
          --mac=box.mac
          --aad="aad|bad".to-byte-array

    // Flipped ciphertext byte
    tampered-ct := box.ciphertext.copy
    tampered-ct[0] ^= 0x01
    assert-throws ::
      decrypt-cbc-hmac
          --enc-key=enc-key
          --mac-key=mac-key
          --iv=box.iv
          --ciphertext=tampered-ct
          --mac=box.mac
          --aad=aad

    // Flipped MAC byte
    tampered-mac := box.mac.copy
    tampered-mac[0] ^= 0x80
    assert-throws ::
      decrypt-cbc-hmac
          --enc-key=enc-key
          --mac-key=mac-key
          --iv=box.iv
          --ciphertext=box.ciphertext
          --mac=tampered-mac
          --aad=aad

    // Bad IV length
    assert-throws ::
      decrypt-cbc-hmac
          --enc-key=enc-key
          --mac-key=mac-key
          --iv=#[1, 2, 3]
          --ciphertext=box.ciphertext
          --mac=box.mac
          --aad=aad

    // Bad MAC length
    assert-throws ::
      decrypt-cbc-hmac
          --enc-key=enc-key
          --mac-key=mac-key
          --iv=box.iv
          --ciphertext=box.ciphertext
          --mac=#[1, 2, 3]
          --aad=aad

    // Empty ciphertext
    assert-throws ::
      decrypt-cbc-hmac
          --enc-key=enc-key
          --mac-key=mac-key
          --iv=box.iv
          --ciphertext=#[]
          --mac=box.mac
          --aad=aad

  runner.finish

main:
  run-crypto-tests
