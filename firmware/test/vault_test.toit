import io
import system.storage
import ..src.constants
import ..src.crypto show encrypt-cbc-hmac hkdf-sha256 concat-bytes
import ..src.vault
import .test_util

TEST-BUCKET-NAME_ ::= "bio-vote-test/vault-v1"

clear-bucket_ bucket/storage.Bucket -> none:
  MAX-VOTERS.repeat: |i|
    bucket.remove "v_$i"
    bucket.remove "r_$i"
  MAX-CANDIDATES.repeat: |i|
    bucket.remove "c_$i"
    bucket.remove "t_$i"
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
  ].do: bucket.remove it

reset-test-bucket_ -> none:
  b := storage.Bucket.open --flash TEST-BUCKET-NAME_
  clear-bucket_ b
  b.close

run-vault-tests -> none:
  runner := TestRunner "vault"
  dmk := ByteArray KEY-LEN: (it + 7)
  skey := ByteArray KEY-LEN: (it + 99)
  tmpl0 := ByteArray TEMPLATE-LEN: (it & 0xFF)
  tmpl1 := ByteArray TEMPLATE-LEN: ((it + 37) & 0xFF)

  try:
    runner.test "unpaired initial state" ::
      reset-test-bucket_
      v := FlashVault --bucket-name=TEST-BUCKET-NAME_
      v.begin
      assert-false v.is-paired
      assert-false v.is-corrupt
      assert-eq v.device-id "UNPAIRED"
      assert-null v.device-master-key
      assert-eq v.state STATE-UNPAIRED
      v.close

    runner.test "pairing, provisioning, voting, and double-vote rejection" ::
      reset-test-bucket_
      v := FlashVault --bucket-name=TEST-BUCKET-NAME_
      v.begin
      v.set-pairing "EVM-S3-T1" dmk
      assert-true v.is-paired
      assert-eq v.device-id "EVM-S3-T1"
      assert-eq v.state STATE-EMPTY

      assert-true (v.begin-station "ST01" 2)
      assert-eq v.state STATE-LOADING
      assert-eq v.station-id "ST01"
      assert-eq v.cycle-no 2

      // Voters: duplicate ref rejected
      assert-true (v.add-voter "V01" tmpl0)
      assert-false (v.add-voter "V01" tmpl1)
      assert-true (v.add-voter "V02" tmpl1)
      assert-eq v.voter-count 2
      assert-eq (v.ref-at 0) "V01"
      assert-eq (v.ref-at 1) "V02"
      assert-bytes-eq (v.template-at 0) tmpl0
      assert-bytes-eq (v.template-at 1) tmpl1

      // Candidates bounds check
      assert-false (v.set-candidates ["OnlyOne"])
      assert-false (v.set-candidates ["A", "B", "C", "D"])
      assert-true (v.set-candidates ["Alice", "Bob"])
      assert-eq v.candidate-count 2
      assert-eq (v.candidate-name 0) "Alice"
      assert-eq (v.candidate-name 1) "Bob"
      assert-eq (v.tally-at 0) 0
      assert-eq (v.tally-at 1) 0

      // Station signing key bounds check
      assert-false (v.set-station-key #[1, 2, 3])
      assert-true (v.set-station-key skey)
      assert-true v.has-key
      assert-bytes-eq v.station-key skey

      // Vote rejected while not in VOTING state
      assert-false (v.record-vote 0 1)

      v.set-state STATE-VOTING
      // Out-of-range voter/candidate rejected
      assert-false (v.record-vote -1 0)
      assert-false (v.record-vote 5 0)
      assert-false (v.record-vote 0 5)

      assert-true (v.record-vote 0 1)
      assert-true (v.is-voted 0)
      assert-false (v.is-voted 1)
      assert-eq v.voted-count 1
      assert-eq (v.tally-at 1) 1
      // Double vote rejected
      assert-false (v.record-vote 0 0)
      assert-eq (v.tally-at 0) 0
      assert-eq (v.tally-at 1) 1
      v.close

      // Reopen and verify persistence
      v2 := FlashVault --bucket-name=TEST-BUCKET-NAME_
      v2.begin
      assert-true v2.is-paired
      assert-false v2.is-corrupt
      assert-eq v2.state STATE-VOTING
      assert-eq v2.station-id "ST01"
      assert-eq v2.cycle-no 2
      assert-eq v2.voter-count 2
      assert-eq v2.candidate-count 2
      assert-true (v2.is-voted 0)
      assert-false (v2.is-voted 1)
      assert-eq (v2.tally-at 0) 0
      assert-eq (v2.tally-at 1) 1
      assert-bytes-eq v2.station-key skey

      // Wipe keeps pairing intact
      v2.wipe-station
      assert-true v2.is-paired
      assert-eq v2.state STATE-EMPTY
      assert-eq v2.voter-count 0
      assert-eq v2.candidate-count 0
      assert-false v2.has-key
      assert-eq v2.device-id "EVM-S3-T1"
      v2.close

    runner.test "write-ahead journal replays interrupted vote on reboot" ::
      reset-test-bucket_
      v := FlashVault --bucket-name=TEST-BUCKET-NAME_
      v.begin
      v.set-pairing "EVM-S3-WAL" dmk
      v.begin-station "ST02" 1
      v.add-voter "V01" tmpl0
      v.set-candidates ["Alice", "Bob"]
      v.set-station-key skey
      v.set-state STATE-VOTING
      v.close

      // Simulate crash after writing pend_blob before updating tally/bitmap
      b := storage.Bucket.open --flash TEST-BUCKET-NAME_
      flash-enc := hkdf-sha256 dmk --info="EVM_FLASH_ENC".to-byte-array
      flash-mac := hkdf-sha256 dmk --info="EVM_FLASH_MAC".to-byte-array
      journal := ByteArray 12
      io.BIG-ENDIAN.put-uint32 journal 0 0  // voter idx 0
      io.BIG-ENDIAN.put-uint32 journal 4 0  // cand 0
      io.BIG-ENDIAN.put-uint32 journal 8 1  // new tally 1
      box := encrypt-cbc-hmac
          --enc-key=flash-enc
          --mac-key=flash-mac
          --plaintext=journal
          --aad="pending|ST02|1".to-byte-array
      b["pend_blob"] = concat-bytes [box.iv, box.mac, box.ciphertext]
      b.close

      v2 := FlashVault --bucket-name=TEST-BUCKET-NAME_
      v2.begin
      assert-false v2.is-corrupt
      assert-true (v2.is-voted 0)
      assert-eq (v2.tally-at 0) 1
      assert-eq v2.voted-count 1
      v2.close

      b2 := storage.Bucket.open --flash TEST-BUCKET-NAME_
      assert-null (b2.get "pend_blob")
      b2.close

    runner.test "tampered flash blob marks vault corrupt" ::
      reset-test-bucket_
      v := FlashVault --bucket-name=TEST-BUCKET-NAME_
      v.begin
      v.set-pairing "EVM-S3-TMP" dmk
      v.begin-station "ST03" 1
      v.add-voter "V01" tmpl0
      v.set-candidates ["Alice", "Bob"]
      v.set-station-key skey
      v.set-state STATE-VOTING
      v.close

      // Flip one byte in encrypted voter blob
      b := storage.Bucket.open --flash TEST-BUCKET-NAME_
      blob := ((b.get "v_0") as ByteArray).copy
      blob[blob.size - 1] ^= 0xFF
      b["v_0"] = blob
      b.close

      v2 := FlashVault --bucket-name=TEST-BUCKET-NAME_
      v2.begin
      assert-true v2.is-corrupt
      assert-eq v2.voter-count 0
      assert-false (v2.record-vote 0 0)
      v2.close

    runner.finish
  finally:
    reset-test-bucket_

main:
  run-vault-tests
