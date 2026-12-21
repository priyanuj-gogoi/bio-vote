import crypto.aes
import crypto.hmac
import crypto.sha256
import encoding.hex
import io

AES-BLOCK-LEN_ ::= 16
HMAC-SHA256-LEN_ ::= 32
HKDF-MAX-LEN_ ::= 255 * HMAC-SHA256-LEN_

/**
Concatenates the byte arrays in $chunks into a single byte array.
*/
concat-bytes chunks/List -> ByteArray:
  buf := io.Buffer
  chunks.do: buf.write it
  return buf.bytes

/**
Returns a byte array of $size random bytes.
*/
random-bytes size/int -> ByteArray:
  return ByteArray size: random 0 256

/**
Overwrites all bytes in $bytes with zeroes if $bytes is not null.
*/
wipe-bytes bytes/ByteArray? -> none:
  if bytes: bytes.fill 0

/**
Decodes $str as hexadecimal and verifies that it is exactly $expected-bytes long.

Returns null if $str has the wrong length or contains invalid hex characters.
*/
decode-hex-exact str/string expected-bytes/int -> ByteArray?:
  if str.size != expected-bytes * 2: return null
  out/ByteArray? := null
  err := catch:
    out = hex.decode str
  if err or not out or out.size != expected-bytes:
    return null
  return out

/**
Compares $a and $b in constant time when their sizes match.
*/
constant-time-equals a/ByteArray b/ByteArray -> bool:
  if a.size != b.size: return false
  diff := 0
  a.size.repeat:
    diff |= a[it] ^ b[it]
  return diff == 0

/**
Computes the SHA-256 digest of $data.
*/
sha256-bytes data/ByteArray -> ByteArray:
  return sha256.sha256 data

/**
Computes the HMAC-SHA256 tag of $data using $key.
*/
hmac-sha256 key/ByteArray data/ByteArray -> ByteArray:
  return hmac.hmac-sha256 --key=key data

/**
Computes the lowercase hex-encoded HMAC-SHA256 tag of $data using $key.
*/
hmac-sha256-hex key/ByteArray data/ByteArray -> string:
  return hex.encode (hmac-sha256 key data)

/**
Performs the HKDF-SHA256 extract step on $ikm with $salt.

Uses a 32-byte zero salt when $salt is empty, per RFC 5869.
*/
hkdf-extract salt/ByteArray ikm/ByteArray -> ByteArray:
  actual-salt := salt.is-empty ? (ByteArray HMAC-SHA256-LEN_) : salt
  return hmac-sha256 actual-salt ikm

/**
Performs the HKDF-SHA256 expand step on $prk with context $info to produce
  $length bytes.

# Errors
It is an error if $length is negative or exceeds 8160 bytes.
*/
hkdf-expand prk/ByteArray info/ByteArray length/int -> ByteArray:
  if length < 0 or length > HKDF-MAX-LEN_:
    throw "INVALID_ARGUMENT"
  out := ByteArray length
  offset := 0
  t := #[]
  counter := 1
  while offset < length:
    t = hmac-sha256 prk (concat-bytes [t, info, #[counter]])
    take := min (length - offset) t.size
    out.replace offset t 0 take
    offset += take
    counter++
  return out

/**
Derives $length bytes from $ikm using HKDF-SHA256 with optional $salt and $info.
*/
hkdf-sha256 -> ByteArray
    ikm/ByteArray
    --salt/ByteArray=#[]
    --info/ByteArray=#[]
    --length/int=32:
  prk := hkdf-extract salt ikm
  return hkdf-expand prk info length

/**
Applies PKCS#7 padding to $data for a 16-byte AES block size.
*/
pkcs7-pad data/ByteArray -> ByteArray:
  pad-len := AES-BLOCK-LEN_ - (data.size % AES-BLOCK-LEN_)
  out := ByteArray (data.size + pad-len)
  out.replace 0 data
  pad-len.repeat:
    out[data.size + it] = pad-len
  return out

/**
Validates and removes PKCS#7 padding from $data.

# Errors
Throws if $data is not a non-empty multiple of 16 bytes or has invalid padding.
*/
pkcs7-unpad data/ByteArray -> ByteArray:
  if data.is-empty or (data.size % AES-BLOCK-LEN_) != 0:
    throw "Invalid PKCS7 block length"
  pad-len := data[data.size - 1]
  if pad-len < 1 or pad-len > AES-BLOCK-LEN_ or pad-len > data.size:
    throw "Invalid PKCS7 padding byte"
  bad := 0
  pad-len.repeat:
    bad |= data[data.size - 1 - it] ^ pad-len
  if bad != 0:
    throw "Invalid PKCS7 padding"
  return data[0 .. data.size - pad-len]

/**
Authenticated ciphertext bundle produced by $encrypt-cbc-hmac.
*/
class SealedBox:
  iv/ByteArray
  ciphertext/ByteArray
  mac/ByteArray

  constructor .iv .ciphertext .mac:

/**
Encrypts $plaintext with AES-256-CBC (PKCS#7) using $enc-key and authenticates
  $aad, the random IV, and the ciphertext with HMAC-SHA256 using $mac-key.
*/
encrypt-cbc-hmac -> SealedBox
    --enc-key/ByteArray
    --mac-key/ByteArray
    --plaintext/ByteArray
    --aad/ByteArray:
  iv := random-bytes AES-BLOCK-LEN_
  padded := pkcs7-pad plaintext
  cipher := aes.AesCbc.encryptor enc-key iv
  try:
    ciphertext := cipher.encrypt padded
    mac := hmac-sha256 mac-key (concat-bytes [aad, iv, ciphertext])
    return SealedBox iv ciphertext mac
  finally:
    cipher.close

/**
Verifies $mac over $aad, $iv, and $ciphertext using $mac-key in constant time
  before decrypting $ciphertext with AES-256-CBC using $enc-key.

# Errors
Throws if the payload is malformed, MAC verification fails, or padding is
  invalid.
*/
decrypt-cbc-hmac -> ByteArray
    --enc-key/ByteArray
    --mac-key/ByteArray
    --iv/ByteArray
    --ciphertext/ByteArray
    --mac/ByteArray
    --aad/ByteArray:
  if iv.size != AES-BLOCK-LEN_
      or mac.size != HMAC-SHA256-LEN_
      or ciphertext.is-empty
      or (ciphertext.size % AES-BLOCK-LEN_) != 0:
    throw "Malformed encrypted payload"

  expected-mac := hmac-sha256 mac-key (concat-bytes [aad, iv, ciphertext])
  if not (constant-time-equals expected-mac mac):
    throw "MAC verification failed"

  cipher := aes.AesCbc.decryptor enc-key iv
  try:
    return pkcs7-unpad (cipher.decrypt ciphertext)
  finally:
    cipher.close
