import encoding.base64
import encoding.hex
import .crypto show
    concat-bytes
    decode-hex-exact
    decrypt-cbc-hmac
    encrypt-cbc-hmac
    hkdf-expand
    hkdf-extract
    hmac-sha256-hex
    wipe-bytes

/**
Directional encryption and MAC keys derived for a single authenticated session.
*/
class SessionKeys:
  device-id/string
  s2d-enc/ByteArray
  s2d-mac/ByteArray
  d2s-enc/ByteArray
  d2s-mac/ByteArray
  device-proof-hex/string
  server-proof-hex/string

  constructor
      .device-id
      .s2d-enc
      .s2d-mac
      .d2s-enc
      .d2s-mac
      .device-proof-hex
      .server-proof-hex:

  /**
  Derives session keys and mutual authentication proofs for $device-id from
    $dmk, $server-nonce, and $device-nonce.
  */
  static derive -> SessionKeys
      --device-id/string
      --dmk/ByteArray
      --server-nonce/ByteArray
      --device-nonce/ByteArray:
    salt := concat-bytes [server-nonce, device-nonce]
    prk := hkdf-extract salt dmk
    try:
      s2d-enc := hkdf-expand prk "EVM_S2D_ENC".to-byte-array 32
      s2d-mac := hkdf-expand prk "EVM_S2D_MAC".to-byte-array 32
      d2s-enc := hkdf-expand prk "EVM_D2S_ENC".to-byte-array 32
      d2s-mac := hkdf-expand prk "EVM_D2S_MAC".to-byte-array 32

      ns-hex := hex.encode server-nonce
      nd-hex := hex.encode device-nonce
      dev-proof := hmac-sha256-hex
          d2s-mac
          "EVM_DEV_PROOF|$device-id|$ns-hex|$nd-hex".to-byte-array
      srv-proof := hmac-sha256-hex
          s2d-mac
          "EVM_SRV_PROOF|$device-id|$nd-hex|$ns-hex".to-byte-array

      return SessionKeys
          device-id
          s2d-enc
          s2d-mac
          d2s-enc
          d2s-mac
          dev-proof
          srv-proof
    finally:
      wipe-bytes prk

  /**
  Zeroes all symmetric key buffers held by this instance.
  */
  wipe -> none:
    wipe-bytes s2d-enc
    wipe-bytes s2d-mac
    wipe-bytes d2s-enc
    wipe-bytes d2s-mac

/**
Sequence-tracked encoder and decoder for `SEC` wire frames.
*/
class SecureChannelCodec:
  static IV-LEN_ ::= 16
  static MAC-LEN_ ::= 32

  keys/SessionKeys
  tx-seq_/int := 1
  rx-seq_/int := 1

  constructor .keys:

  format-seq_ seq/int -> string:
    return "$(%016x seq)"

  /**
  Encrypts and frames $plaintext for device-to-server transmission.
  */
  encode-line plaintext/string -> string:
    seq := tx-seq_
    tx-seq_++
    seq-hex := format-seq_ seq
    aad := "EVM_FRAME|D2S|$seq-hex".to-byte-array
    box := encrypt-cbc-hmac
        --enc-key=keys.d2s-enc
        --mac-key=keys.d2s-mac
        --plaintext=plaintext.to-byte-array
        --aad=aad
    iv-hex := hex.encode box.iv
    ct-b64 := base64.encode box.ciphertext
    mac-hex := hex.encode box.mac
    return "SEC $seq-hex $iv-hex $ct-b64 $mac-hex"

  /**
  Verifies sequence monotonicity, MAC, and decryption of a server-to-device
    $wire-line.

  # Errors
  Throws if $wire-line is malformed, out of sequence, or fails authentication.
  */
  decode-line wire-line/string -> string:
    parts := wire-line.trim.split " "
    if parts.size != 5 or parts[0] != "SEC":
      throw "Malformed SEC frame"
    seq-hex := parts[1]
    expected-hex := format-seq_ rx-seq_
    if seq-hex != expected-hex:
      throw "Replay or sequence mismatch"
    iv := decode-hex-exact parts[2] IV-LEN_
    mac := decode-hex-exact parts[4] MAC-LEN_
    if not iv or not mac:
      throw "Malformed SEC frame"
    ct := base64.decode parts[3]
    aad := "EVM_FRAME|S2D|$seq-hex".to-byte-array
    plain := decrypt-cbc-hmac
        --enc-key=keys.s2d-enc
        --mac-key=keys.s2d-mac
        --iv=iv
        --ciphertext=ct
        --mac=mac
        --aad=aad
    rx-seq_++
    return plain.to-string

  /**
  Wipes the underlying session keys.
  */
  close -> none:
    keys.wipe
