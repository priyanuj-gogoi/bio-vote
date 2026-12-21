import encoding.base64
import encoding.hex
import system.storage
import ..src.application
import ..src.constants
import ..src.crypto show decode-hex-exact decrypt-cbc-hmac encrypt-cbc-hmac hmac-sha256-hex
import ..src.r307
import ..src.secure_channel
import ..src.ui
import ..src.vault
import .test_util

FULL-BUCKET-NAME_ ::= "bio-vote-test/full-v1"

clear-full-bucket_ -> none:
  b := storage.Bucket.open --flash FULL-BUCKET-NAME_
  MAX-VOTERS.repeat: |i|
    b.remove "v_$i"
    b.remove "r_$i"
  MAX-CANDIDATES.repeat: |i|
    b.remove "c_$i"
    b.remove "t_$i"
  [
    "device_id",
    "dmk",
    "state",
    "station",
    "cycle",
    "nv",
    "nc",
    "key",
    "voted",
    "pend_blob",
    "pend",
    "pidx",
    "pcand",
    "pnew",
  ].do: b.remove it
  b.close

/**
Scripted UI double capturing displayed screens and replaying button presses.
*/
class FakeUi extends DeviceUi:
  screens/List := []
  buttons/List := []
  btn-idx_/int := 0

  set-buttons list/List -> none:
    buttons = list
    btn-idx_ = 0

  begin -> bool:
    return true

  close -> none:

  show-lines lines/List --center/List=[] -> none:
    screens.add lines

  poll-button -> int?:
    if btn-idx_ >= buttons.size: return null
    val := buttons[btn-idx_]
    btn-idx_++
    return val == null ? null : (val as int)

  wait-button-confirm target-idx/int --timeout-ms/int=PAIR-TIMEOUT-MS -> bool:
    while btn-idx_ < buttons.size:
      b := poll-button
      if b == target-idx: return true
    return false

/**
In-memory R307 sensor simulator supporting enroll, duplicate checks, and 1:N match.
*/
class FakeR307 extends R307Sensor:
  buffers/Map := {:}
  next-capture-template/ByteArray? := null
  next-capture-code/int := FPM-NO-FINGER
  capture-queue/List := []

  begin -> bool:
    return true

  close -> none:

  capture buf/int timeout-ms/int -> int:
    if not capture-queue.is-empty:
      item := capture-queue[0]
      capture-queue = capture-queue[1 ..]
      code := item[0] as int
      if code == FPM-OK:
        buffers[buf] = item[1]
      return code
    if next-capture-code == FPM-OK and next-capture-template:
      buffers[buf] = next-capture-template
    return next-capture-code

  wait-removal --timeout-ms/int=10_000 -> none:

  merge-to-model -> int:
    if (buffers.get 1) and (buffers.get 2):
      return FPM-OK
    return FPM-ERR-MESSY-IMG

  upload buf/int -> UploadResult:
    tmpl := buffers.get buf
    if tmpl is ByteArray:
      return UploadResult FPM-OK (tmpl.copy)
    return UploadResult FPM-ERR-COMM null

  download buf/int data/ByteArray -> int:
    buffers[buf] = data.copy
    return FPM-OK

  match -> MatchResult:
    b1 := buffers.get 1
    b2 := buffers.get 2
    if b1 is ByteArray and b2 is ByteArray and b1.size == b2.size:
      same := true
      for i := 0; i < b1.size; i++:
        if b1[i] != b2[i]:
          same = false
          break
      if same: return MatchResult FPM-OK 180
      return MatchResult FPM-NO-MATCH 10
    return MatchResult FPM-ERR-COMM 0

/**
Host-side harness mirroring the Dart server's E2EE wire protocol.
*/
class AppHarness:
  ui/FakeUi
  sensor/FakeR307
  vault/FlashVault
  app/Application
  replies/List
  host-codec/SecureChannelCodec? := null
  host-keys/SessionKeys? := null

  constructor:
    clear-full-bucket_
    u := FakeUi
    s := FakeR307
    v := FlashVault --bucket-name=FULL-BUCKET-NAME_
    v.begin
    r := []
    a := Application
        --ui=u
        --sensor=s
        --vault=v
        --emit-hook=(:: |line| r.add line)
    a.sensor-ok = true
    a.oled-ok = true
    ui = u
    sensor = s
    vault = v
    app = a
    replies = r

  send-plain line/string -> List:
    replies.clear
    app.handle-wire-line_ line
    return replies.copy

  send-enc line/string -> List:
    assert-not-null host-codec "host E2EE session not established"
    replies.clear
    seq-hex := "$(%016x host-codec.tx-seq_)"
    // Re-use server-to-device framing using host-keys
    frame := build-s2d-frame_ host-keys host-codec.tx-seq_ line
    host-codec.tx-seq_++
    app.handle-wire-line_ frame
    decoded := []
    replies.do: |r/string|
      if r.starts-with "SEC ":
        decoded.add (decode-d2s-frame_ host-codec r)
      else:
        decoded.add r
    return decoded

  authenticate dev-id/string dmk/ByteArray -> none:
    ns := ByteArray 32: (it + 11)
    chal-replies := send-plain "HELLO $(hex.encode ns)"
    assert-eq chal-replies.size 1
    chal := chal-replies[0] as string
    assert-true (chal.starts-with "CHALLENGE ")
    parts := chal.split " "
    assert-eq parts.size 4
    assert-eq parts[1] dev-id
    nd := decode-hex-exact parts[2] 32
    assert-not-null nd
    host-keys = SessionKeys.derive
        --device-id=dev-id
        --dmk=dmk
        --server-nonce=ns
        --device-nonce=nd
    assert-eq parts[3] host-keys.device-proof-hex
    auth-replies := send-plain "AUTH $(host-keys.server-proof-hex)"
    assert-eq auth-replies.size 1
    assert-true ((auth-replies[0] as string).starts-with "OK authenticated ")
    host-codec = SecureChannelCodec host-keys

  close -> none:
    app.close
    if host-codec: host-codec.close
    clear-full-bucket_

build-s2d-frame_ keys/SessionKeys seq/int plaintext/string -> string:
  seq-hex := "$(%016x seq)"
  aad := "EVM_FRAME|S2D|$seq-hex".to-byte-array
  box := encrypt-cbc-hmac
      --enc-key=keys.s2d-enc
      --mac-key=keys.s2d-mac
      --plaintext=plaintext.to-byte-array
      --aad=aad
  return "SEC $seq-hex $(hex.encode box.iv) $(base64.encode box.ciphertext) $(hex.encode box.mac)"

decode-d2s-frame_ codec/SecureChannelCodec wire/string -> string:
  parts := wire.trim.split " "
  assert-eq parts[0] "SEC"
  seq-hex := parts[1]
  iv := decode-hex-exact parts[2] 16
  ct := base64.decode parts[3]
  mac := decode-hex-exact parts[4] 32
  aad := "EVM_FRAME|D2S|$seq-hex".to-byte-array
  plain := decrypt-cbc-hmac
      --enc-key=codec.keys.d2s-enc
      --mac-key=codec.keys.d2s-mac
      --iv=iv
      --ciphertext=ct
      --mac=mac
      --aad=aad
  codec.rx-seq_++
  return plain.to-string

run-full-firmware-tests -> none:
  runner := TestRunner "full_firmware"
  dmk := ByteArray KEY-LEN: (it + 3)
  dmk-hex := hex.encode dmk
  skey := ByteArray KEY-LEN: (it + 42)
  skey-hex := hex.encode skey
  tmpl0 := ByteArray TEMPLATE-LEN: (it & 0xFF)
  tmpl1 := ByteArray TEMPLATE-LEN: ((it + 55) & 0xFF)
  unknown := ByteArray TEMPLATE-LEN: ((it + 123) & 0xFF)

  runner.test "complete end-to-end Bio-Vote firmware lifecycle" ::
    h := AppHarness
    try:
      // 1. Unpaired PING and auth enforcement
      r := h.send-plain "PING"
      assert-eq r.size 1
      assert-contains (r[0] as string) "OK BIOVOTE fw=1.0.0 proto=1 device=UNPAIRED state=UNPAIRED auth_required=1"
      assert-eq (h.send-plain "INFO")[0] "ERR auth_required"
      assert-eq (h.send-plain "START")[0] "ERR auth_required"

      // 2. Pairing validation, timeout, and confirmed pairing
      assert-eq (h.send-plain "PAIR_BEGIN BAD ID $dmk-hex")[0] "ERR bad_args"
      assert-eq (h.send-plain "PAIR_BEGIN EVM-S3-FULL deadbeef")[0] "ERR bad_args"

      h.ui.set-buttons [0]
      pair-res := h.send-plain "PAIR_BEGIN EVM-S3-FULL $dmk-hex"
      assert-eq pair-res[0] "EVT confirm_pairing_button"
      assert-eq pair-res[1] "OK paired device=EVM-S3-FULL"
      assert-eq (h.send-plain "PAIR_BEGIN EVM-S3-OTHER $dmk-hex")[0] "ERR already_paired"

      // 3. E2EE handshake error paths + mutual auth
      assert-eq (h.send-plain "HELLO bad")[0] "ERR bad_nonce"
      h.authenticate "EVM-S3-FULL" dmk

      // 4. Encrypted PING and INFO
      p := h.send-enc "PING"
      assert-contains (p[0] as string) "OK BIOVOTE fw=1.0.0 proto=1 device=EVM-S3-FULL state=EMPTY"
      info := h.send-enc "INFO"
      assert-contains (info[0] as string) "voters=0 candidates=0 voted=0 key=0"

      // 5. Reject malformed SEC frame
      bad-sec := h.send-plain "SEC 0000000000000001 invalid"
      assert-eq bad-sec[0] "ERR sec_frame_invalid"

      // 6. Enrollment (2 scans + verify scan)
      h.sensor.capture-queue = [
        [FPM-OK, tmpl0],
        [FPM-OK, tmpl0],
        [FPM-OK, tmpl0],
      ]
      enr := h.send-enc "ENROLL"
      assert-eq enr[0] "EVT place_finger_1"
      assert-eq enr[1] "EVT remove_finger"
      assert-eq enr[2] "EVT place_finger_2"
      assert-eq enr[3] "EVT remove_finger"
      assert-eq enr[4] "EVT verify_place_finger"
      assert-eq enr[5] "TEMPLATE $(hex.encode tmpl0)"
      assert-contains (enr[6] as string) "OK enrolled score="

      // 7. Global duplicate check
      assert-eq (h.send-enc "DUP_SET $(hex.encode tmpl0)")[0] "OK duplicate_candidate_ready"
      assert-contains ((h.send-enc "DUP_COMPARE $(hex.encode tmpl0)")[0] as string) "OK duplicate=1"
      assert-contains ((h.send-enc "DUP_COMPARE $(hex.encode tmpl1)")[0] as string) "OK duplicate=0"
      assert-eq (h.send-enc "DUP_CLEAR")[0] "OK duplicate_candidate_cleared"
      assert-eq (h.send-enc "DUP_COMPARE $(hex.encode tmpl0)")[0] "ERR duplicate_candidate_missing"

      // 8. Station provisioning
      assert-eq (h.send-enc "STATION_BEGIN ST10 3")[0] "OK station_begun"
      assert-eq (h.send-enc "VOTER_ADD V01 $(hex.encode tmpl0)")[0] "OK voter_added index=0"
      assert-eq (h.send-enc "VOTER_ADD V01 $(hex.encode tmpl1)")[0] "ERR add_failed_full_or_duplicate"
      assert-eq (h.send-enc "VOTER_ADD V02 $(hex.encode tmpl1)")[0] "OK voter_added index=1"
      assert-eq (h.send-enc "CANDS OnlyOne")[0] "ERR bad_candidates"
      assert-eq (h.send-enc "CANDS Alice|Bob")[0] "OK candidates=2"
      assert-eq (h.send-enc "STATION_COMMIT badkey")[0] "ERR bad_key"
      assert-eq (h.send-enc "STATION_COMMIT $skey-hex")[0] "OK provisioned"

      // 9. Benchmark
      h.sensor.capture-queue = [[FPM-OK, tmpl0]]
      bench := h.send-enc "BENCH"
      assert-contains (bench[0] as string) "result=match ref=V01"
      h.sensor.capture-queue = [[FPM-OK, unknown]]
      bench2 := h.send-enc "BENCH"
      assert-contains (bench2[0] as string) "result=no_match"

      // 10. Start voting and exercise standalone voting-step_
      assert-eq (h.send-enc "START")[0] "OK voting_started"
      assert-eq (h.send-enc "ENROLL")[0] "ERR busy_voting"

      // Voter 0 votes for Candidate 0 (button 0 pressed twice to confirm)
      h.sensor.capture-queue = [[FPM-OK, tmpl0]]
      h.ui.set-buttons [0, 0]
      h.app.voting-step_
      assert-true (h.vault.is-voted 0)
      assert-eq (h.vault.tally-at 0) 1
      assert-eq (h.vault.tally-at 1) 0

      // Double vote by voter 0 is rejected
      h.sensor.capture-queue = [[FPM-OK, tmpl0]]
      h.app.voting-step_
      assert-eq (h.vault.tally-at 0) 1
      assert-eq h.vault.voted-count 1

      // Unknown finger is rejected
      h.sensor.capture-queue = [[FPM-OK, unknown]]
      h.app.voting-step_
      assert-eq h.vault.voted-count 1

      // 11. Close voting (reject wrong key, accept right key)
      wrong-key := hex.encode (ByteArray KEY-LEN: 0x11)
      assert-eq (h.send-enc "CLOSE $wrong-key")[0] "ERR wrong_key"
      assert-eq (h.send-enc "CLOSE $skey-hex")[0] "OK closed"

      // 12. Fetch and verify HMAC-SHA256 signed RESULT
      res-line := (h.send-enc "RESULT")[0] as string
      expected-body := "station=ST10;cycle=3;t=1,0;voted=1;refs=V01"
      expected-mac := hmac-sha256-hex skey expected-body.to-byte-array
      assert-eq res-line "RESULT $expected-body $expected-mac"

      // 13. Wipe requires explicit YES and keeps pairing intact
      assert-eq (h.send-enc "WIPE")[0] "ERR type_WIPE_YES"
      assert-eq (h.send-enc "WIPE YES")[0] "OK wiped"
      assert-eq h.vault.state STATE-EMPTY
      assert-true h.vault.is-paired
    finally:
      h.close

  runner.finish

main:
  run-full-firmware-tests
