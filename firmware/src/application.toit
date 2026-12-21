import encoding.hex
import io
import uart
import .constants show
    CONFIRM-TIMEOUT-MS
    FINGER-WAIT-MS
    FW-VERSION
    HOST-BAUD
    IDLE-POLL-MS
    KEY-LEN
    MATCH-MIN-SCORE
    MAX-CANDIDATES
    MIN-CANDIDATES
    MSG-MS
    PAIR-TIMEOUT-MS
    PIN-HOST-RX
    PIN-HOST-TX
    PROTO-VERSION
    STATE-CLOSED
    STATE-LOADING
    STATE-PROVISIONED
    STATE-VOTING
    TEMPLATE-LEN
import .crypto show
    constant-time-equals
    decode-hex-exact
    hmac-sha256-hex
    random-bytes
    sha256-bytes
    wipe-bytes
import .r307 show
    FPM-NO-FINGER
    FPM-NO-MATCH
    FPM-OK
    R307Sensor
import .secure_channel show SecureChannelCodec SessionKeys
import .ui show DeviceUi
import .vault show FlashVault

// Identification outcome codes for $IdentifyResult.
IDENTIFY-MATCH ::= 0
IDENTIFY-NO-MATCH ::= 1
IDENTIFY-SENSOR-ERROR ::= 2
IDENTIFY-ABORTED ::= 3

/**
Result of a 1:N biometric identification scan against loaded voters.
*/
class IdentifyResult:
  status/int
  index/int?
  score/int
  elapsed-ms/int

  constructor .status .index .score .elapsed-ms:

/**
Coordinates serial protocol handling, E2EE authentication, OLED UI,
  fingerprint sensor operations, and encrypted flash storage.
*/
class Application:
  static MAX-WIRE-LINE-LENGTH_ ::= 4_096
  static NONCE-LEN_ ::= 32
  static PROOF-LEN_ ::= 32
  static MAX-IDENTIFY-ERRORS_ ::= 3
  static MAX-ID-LEN_ ::= 15
  static MAX-CAND-LEN_ ::= 19

  ui/DeviceUi
  sensor/R307Sensor
  vault/FlashVault
  emit-hook_/Lambda? := null

  host-port_/uart.Port? := null

  oled-ok/bool := false
  sensor-ok/bool := false
  idle-drawn_/bool := false
  voting-active_/bool := false

  dup-candidate_/ByteArray? := null
  pending-ns_/ByteArray? := null
  pending-nd_/ByteArray? := null
  codec_/SecureChannelCodec? := null

  constructor
      --ui/DeviceUi=DeviceUi
      --sensor/R307Sensor=R307Sensor
      --vault/FlashVault=FlashVault
      --emit-hook/Lambda?=null:
    this.ui = ui
    this.sensor = sensor
    this.vault = vault
    emit-hook_ = emit-hook

  /**
  Initializes hardware peripherals, starts the serial command task, and runs
    the stand-alone voting loop indefinitely.
  */
  run -> none:
    host-port_ = uart.Port
        --tx=PIN-HOST-TX
        --rx=PIN-HOST-RX
        --baud-rate=HOST-BAUD
        --high-priority

    oled-ok = ui.begin
    sensor-ok = sensor.begin
    vault.begin

    emit-plain_ "EVT boot fw=$FW-VERSION proto=$PROTO-VERSION device=$(vault.device-id) oled=$(oled-ok ? 1 : 0) sensor=$(sensor-ok ? 1 : 0) state=$(vault.state) corrupt=$(vault.is-corrupt ? 1 : 0)"
    show-status_

    // Spawn serial command reader task concurrently with stand-alone voting loop.
    task:: serial-loop_

    last-sensor-retry-us := Time.monotonic-us
    while true:
      if vault.state == STATE-VOTING and not vault.is-corrupt:
        if sensor-ok:
          voting-step_
        else:
          now-us := Time.monotonic-us
          if now-us - last-sensor-retry-us >= 2_000_000:
            last-sensor-retry-us = now-us
            if sensor.begin:
              sensor-ok = true
              idle-drawn_ = false
          sleep --ms=50
      else:
        sleep --ms=25

  ensure-sensor-ready_ -> bool:
    if sensor-ok: return true
    sensor-ok = sensor.begin
    return sensor-ok

  /**
  Wipes transient secrets and releases all hardware and storage resources.
  */
  close -> none:
    clear-session_
    wipe-bytes dup-candidate_
    dup-candidate_ = null
    wipe-bytes pending-ns_
    wipe-bytes pending-nd_
    pending-ns_ = null
    pending-nd_ = null

    if host-port_:
      host-port_.close
      host-port_ = null

    sensor.close
    ui.close
    vault.close

  clear-session_ -> none:
    if codec_:
      codec_.close
      codec_ = null

  emit-plain_ line/string -> none:
    if emit-hook_:
      emit-hook_.call line
      return
    port := host-port_
    if not port: return
    port.out.write "$line\n".to-byte-array

  emit-reply_ line/string -> none:
    codec := codec_
    if codec:
      emit-plain_ (codec.encode-line line)
    else:
      emit-plain_ line

  reply-err_ reason/string -> none:
    emit-reply_ "ERR $reason"

  reply-err-code_ reason/string code/int -> none:
    emit-reply_ "ERR $reason code=$code"

  show-status_ -> none:
    if not vault.is-paired:
      ui.show
          "::: Bio-Vote :::"
          ""
          "DEVICE UNPAIRED"
          ""
          "Connect to the server,"
          "then click Pair."
          --center=[1, 3]
      return
    if vault.is-corrupt:
      ui.show
          "::: Bio-Vote :::"
          "VAULT CORRUPT"
          "Connect to server"
          "and run WIPE YES"
          --center=[1]
      return
    ui.show
        "::: Bio-Vote :::"
        "State: $(vault.state)"
        "Station: $(vault.station-id.is-empty ? "-" : vault.station-id)"
        "Voters: $(vault.voter-count)"
        "Voted: $(vault.voted-count)"
        (sensor-ok ? "" : "[!] SENSOR ERROR")
        --center=[1]

  // ---------------- Serial Command Loop ----------------

  serial-loop_ -> none:
    port := host-port_
    if not port: return
    reader := port.in
    buf := io.Buffer
    discarding := false

    while chunk := reader.read:
      start := 0
      chunk.size.repeat: |i|
        if chunk[i] == '\n':
          if not discarding:
            if i > start: buf.write chunk[start .. i]
            raw := buf.bytes.to-string-non-throwing.replace --all "\r" ""
            buf.clear
            if not raw.is-empty:
              handle-wire-line_ raw
          else:
            buf.clear
            discarding = false
          start = i + 1

      if start < chunk.size and not discarding:
        rem := chunk.size - start
        if buf.size + rem > MAX-WIRE-LINE-LENGTH_:
          buf.clear
          discarding = true
          emit-plain_ "ERR line_too_long"
        else:
          buf.write chunk[start ..]

  handle-wire-line_ raw/string -> none:
    if raw.starts-with "SEC ":
      codec := codec_
      if not codec:
        emit-plain_ "ERR not_authenticated"
        return
      plain/string? := null
      err := catch:
        plain = codec.decode-line raw
      if err or not plain:
        emit-plain_ "ERR sec_frame_invalid"
        return
      handle-command_ plain --encrypted
      return

    handle-command_ raw --no-encrypted

  handle-command_ line/string --encrypted/bool -> none:
    sp := line.index-of " "
    cmd := sp < 0 ? line : line[0 .. sp]
    args := sp < 0 ? "" : line[sp + 1 ..]

    if not encrypted:
      if cmd == "PING":
        emit-plain_ "OK BIOVOTE fw=$FW-VERSION proto=$PROTO-VERSION device=$(vault.device-id) state=$(vault.state) auth_required=1"
        return
      if cmd == "PAIR_BEGIN":
        do-pair_ args
        return
      if cmd == "HELLO":
        do-hello_ args
        return
      if cmd == "AUTH":
        do-auth_ args
        return
      emit-plain_ "ERR auth_required"
      return

    // Authenticated E2EE channel commands.
    if cmd == "PING":
      emit-reply_ "OK BIOVOTE fw=$FW-VERSION proto=$PROTO-VERSION device=$(vault.device-id) state=$(vault.state)"
      return

    if cmd == "INFO":
      sid := vault.station-id.is-empty ? "-" : vault.station-id
      emit-reply_ "OK fw=$FW-VERSION proto=$PROTO-VERSION device=$(vault.device-id) state=$(vault.state) station=$sid voters=$(vault.voter-count) candidates=$(vault.candidate-count) voted=$(vault.voted-count) key=$(vault.has-key ? 1 : 0) sensor=$(sensor-ok ? 1 : 0) corrupt=$(vault.is-corrupt ? 1 : 0)"
      return

    if cmd == "CLOSE":
      do-close_ args
      return

    if vault.state == STATE-VOTING and not vault.is-corrupt:
      reply-err_ "busy_voting"
      return

    if cmd == "ENROLL":
      do-enroll_
    else if cmd == "DUP_SET":
      do-dup-set_ args
    else if cmd == "DUP_COMPARE":
      do-dup-compare_ args
    else if cmd == "DUP_CLEAR":
      do-dup-clear_
    else if cmd == "STATION_BEGIN":
      do-station-begin_ args
    else if cmd == "VOTER_ADD":
      do-voter-add_ args
    else if cmd == "CANDS":
      do-cands_ args
    else if cmd == "STATION_COMMIT":
      do-station-commit_ args
    else if cmd == "BENCH":
      do-bench_
    else if cmd == "START":
      do-start_
    else if cmd == "RESULT":
      do-result_
    else if cmd == "WIPE":
      do-wipe_ args
    else:
      reply-err_ "unknown_command"

    if vault.state != STATE-VOTING:
      show-status_

  // ---------------- Pairing & E2EE Auth ----------------

  do-pair_ args/string -> none:
    if vault.is-paired:
      emit-plain_ "ERR already_paired"
      return
    parts := args.split " "
    if parts.size != 2 or not (valid-id_ parts[0]):
      emit-plain_ "ERR bad_args"
      return
    dmk := decode-hex-exact parts[1] KEY-LEN
    if not dmk:
      emit-plain_ "ERR bad_args"
      return
    dev-id := parts[0]
    sas := (hex.encode (sha256-bytes dmk))[0 .. 6].to-ascii-upper

    emit-plain_ "EVT confirm_pairing_button"
    ui.show
        "::: Pairing Request :::"
        ""
        "ID: $dev-id"
        "Code: $sas"
        ""
        "Press 1 to confirm."
        --center=[1]
    if not (ui.wait-button-confirm 0 --timeout-ms=PAIR-TIMEOUT-MS):
      wipe-bytes dmk
      emit-plain_ "ERR pairing_timeout"
      show-status_
      return

    vault.set-pairing dev-id dmk
    wipe-bytes dmk
    emit-plain_ "OK paired device=$dev-id"
    show-status_

  do-hello_ args/string -> none:
    dmk := vault.device-master-key
    if not vault.is-paired or not dmk:
      emit-plain_ "ERR unpaired"
      return
    ns := decode-hex-exact args NONCE-LEN_
    if not ns:
      emit-plain_ "ERR bad_nonce"
      return

    clear-session_
    wipe-bytes pending-ns_
    wipe-bytes pending-nd_
    nd := random-bytes NONCE-LEN_
    pending-ns_ = ns
    pending-nd_ = nd
    keys := SessionKeys.derive
        --device-id=vault.device-id
        --dmk=dmk
        --server-nonce=ns
        --device-nonce=nd
    try:
      emit-plain_ "CHALLENGE $(vault.device-id) $(hex.encode nd) $(keys.device-proof-hex)"
    finally:
      keys.wipe

  do-auth_ args/string -> none:
    dmk := vault.device-master-key
    ns := pending-ns_
    nd := pending-nd_
    if not vault.is-paired or not dmk or not ns or not nd:
      emit-plain_ "ERR auth_state"
      return
    supplied := decode-hex-exact args PROOF-LEN_
    if not supplied:
      emit-plain_ "ERR bad_proof"
      return

    keys := SessionKeys.derive
        --device-id=vault.device-id
        --dmk=dmk
        --server-nonce=ns
        --device-nonce=nd
    expected := hex.decode keys.server-proof-hex

    wipe-bytes pending-ns_
    wipe-bytes pending-nd_
    pending-ns_ = null
    pending-nd_ = null

    if not (constant-time-equals supplied expected):
      keys.wipe
      clear-session_
      emit-plain_ "ERR auth_failed"
      return

    clear-session_
    codec_ = SecureChannelCodec keys
    emit-plain_ "OK authenticated proto=$PROTO-VERSION device=$(vault.device-id) state=$(vault.state)"

  // ---------------- Enrollment & Global Duplicate Check ----------------

  do-enroll_ -> none:
    if not ensure-sensor-ready_:
      reply-err_ "sensor_not_ready"
      return
    emit-reply_ "EVT place_finger_1"
    ui.show "ENROLL" "Place finger" "(scan 1 of 2)"
    r := sensor.capture 1 FINGER-WAIT-MS
    if r != FPM-OK:
      reply-err-code_ "scan1" r
      return

    emit-reply_ "EVT remove_finger"
    ui.show "ENROLL" "Remove finger"
    sensor.wait-removal

    emit-reply_ "EVT place_finger_2"
    ui.show "ENROLL" "Place SAME finger" "(scan 2 of 2)"
    r = sensor.capture 2 FINGER-WAIT-MS
    if r != FPM-OK:
      reply-err-code_ "scan2" r
      return

    r = sensor.merge-to-model
    if r != FPM-OK:
      reply-err-code_ "scans_differ" r
      ui.show "Scans differ" "Try again"
      sleep --ms=MSG-MS
      return

    up := sensor.upload 1
    tmpl := up.template
    if up.code != FPM-OK or not tmpl:
      reply-err-code_ "template_read" up.code
      return

    emit-reply_ "EVT remove_finger"
    ui.show "ENROLL" "Remove finger"
    sensor.wait-removal

    emit-reply_ "EVT verify_place_finger"
    ui.show "ENROLL" "Place finger again" "(check)"
    r = sensor.capture 1 FINGER-WAIT-MS
    if r != FPM-OK:
      reply-err-code_ "verify_scan" r
      return

    r = sensor.download 2 tmpl
    if r != FPM-OK:
      reply-err-code_ "verify_download" r
      return

    m := sensor.match
    if m.code != FPM-OK or m.score < MATCH-MIN-SCORE:
      emit-reply_ "ERR verify_failed score=$(m.score)"
      ui.show "Check failed" "Enrol again"
      sleep --ms=MSG-MS
      return

    ui.show "Enrolled" "Remove finger"
    sensor.wait-removal
    emit-reply_ "TEMPLATE $(hex.encode tmpl)"
    emit-reply_ "OK enrolled score=$(m.score)"

  do-dup-set_ args/string -> none:
    if not ensure-sensor-ready_:
      reply-err_ "sensor_not_ready"
      return
    cand := decode-hex-exact args TEMPLATE-LEN
    if not cand:
      reply-err_ "bad_template"
      return
    wipe-bytes dup-candidate_
    dup-candidate_ = cand
    emit-reply_ "OK duplicate_candidate_ready"

  do-dup-compare_ args/string -> none:
    if not ensure-sensor-ready_:
      reply-err_ "sensor_not_ready"
      return
    cand := dup-candidate_
    if not cand:
      reply-err_ "duplicate_candidate_missing"
      return
    other := decode-hex-exact args TEMPLATE-LEN
    if not other:
      reply-err_ "bad_template"
      return
    r := sensor.download 1 cand
    if r != FPM-OK:
      reply-err-code_ "duplicate_candidate_load" r
      return
    r = sensor.download 2 other
    if r != FPM-OK:
      reply-err-code_ "duplicate_registry_load" r
      return
    m := sensor.match
    if m.code != FPM-OK and m.code != FPM-NO-MATCH:
      reply-err-code_ "duplicate_match" m.code
      return
    dup := m.code == FPM-OK and m.score >= MATCH-MIN-SCORE
    emit-reply_ "OK duplicate=$(dup ? 1 : 0) score=$(m.score)"

  do-dup-clear_ -> none:
    wipe-bytes dup-candidate_
    dup-candidate_ = null
    emit-reply_ "OK duplicate_candidate_cleared"

  // ---------------- Station Provisioning & Results ----------------

  do-station-begin_ args/string -> none:
    if vault.state == STATE-CLOSED:
      reply-err_ "closed_wipe_first"
      return
    parts := args.split " "
    sid := parts[0]
    cyc := parts.size > 1
        ? (int.parse parts[1] --if-error=(: 1))
        : 1
    if cyc < 1: cyc = 1
    if not (valid-id_ sid):
      reply-err_ "bad_station_id"
      return
    vault.begin-station sid cyc
    emit-reply_ "OK station_begun"

  do-voter-add_ args/string -> none:
    if vault.state != STATE-LOADING:
      reply-err_ "not_loading"
      return
    sp := args.index-of " "
    if sp <= 0:
      reply-err_ "bad_args"
      return
    ref := args[0 .. sp]
    tmpl-hex := args[sp + 1 ..]
    if not (valid-id_ ref):
      reply-err_ "bad_ref"
      return
    tmpl := decode-hex-exact tmpl-hex TEMPLATE-LEN
    if not tmpl:
      reply-err_ "bad_template"
      return
    if not (vault.add-voter ref tmpl):
      reply-err_ "add_failed_full_or_duplicate"
      return
    emit-reply_ "OK voter_added index=$(vault.voter-count - 1)"

  do-cands_ args/string -> none:
    if vault.state != STATE-LOADING:
      reply-err_ "not_loading"
      return
    names := args.split "|"
    if names.size < MIN-CANDIDATES or names.size > MAX-CANDIDATES:
      reply-err_ "bad_candidates"
      return
    if not (names.every: valid-cand_ (it as string)):
      reply-err_ "bad_candidates"
      return
    if not (vault.set-candidates names):
      reply-err_ "bad_candidates"
      return
    emit-reply_ "OK candidates=$(names.size)"

  do-station-commit_ args/string -> none:
    if vault.state != STATE-LOADING:
      reply-err_ "not_loading"
      return
    key := decode-hex-exact args KEY-LEN
    if not key:
      reply-err_ "bad_key"
      return
    if vault.voter-count == 0:
      reply-err_ "no_voters"
      return
    if vault.candidate-count < MIN-CANDIDATES:
      reply-err_ "no_candidates"
      return
    if not (vault.set-station-key key):
      wipe-bytes key
      reply-err_ "storage"
      return
    wipe-bytes key
    vault.set-state STATE-PROVISIONED
    emit-reply_ "OK provisioned"

  do-bench_ -> none:
    if vault.is-corrupt:
      reply-err_ "vault_corrupt"
      return
    n := vault.voter-count
    if n == 0:
      reply-err_ "no_voters"
      return
    if not ensure-sensor-ready_:
      reply-err_ "sensor_not_ready"
      return
    ui.show "BENCH" "Place finger"
    r := sensor.capture 1 FINGER-WAIT-MS
    if r != FPM-OK:
      reply-err-code_ "scan" r
      return
    res := identify_ --no-abort-unless-voting
    sensor.wait-removal
    per := res.elapsed-ms / n
    idx := res.index
    if res.status == IDENTIFY-MATCH and idx:
      emit-reply_ "OK bench voters=$n total_ms=$(res.elapsed-ms) per_voter_ms=$per result=match ref=$(vault.ref-at idx) score=$(res.score)"
    else if res.status == IDENTIFY-NO-MATCH:
      emit-reply_ "OK bench voters=$n total_ms=$(res.elapsed-ms) per_voter_ms=$per result=no_match"
    else:
      emit-reply_ "OK bench voters=$n total_ms=$(res.elapsed-ms) per_voter_ms=$per result=sensor_error"

  do-start_ -> none:
    if vault.is-corrupt:
      reply-err_ "vault_corrupt"
      return
    if not ensure-sensor-ready_:
      reply-err_ "sensor_not_ready"
      return
    if vault.state != STATE-PROVISIONED:
      reply-err_ "not_provisioned"
      return
    vault.set-state STATE-VOTING
    idle-drawn_ = false
    emit-reply_ "OK voting_started"

  do-close_ args/string -> none:
    if vault.state != STATE-VOTING:
      reply-err_ "not_voting"
      return
    supplied := decode-hex-exact args KEY-LEN
    if not supplied:
      reply-err_ "bad_key"
      return
    skey := vault.station-key
    if not skey or not (constant-time-equals supplied skey):
      wipe-bytes supplied
      reply-err_ "wrong_key"
      return
    wipe-bytes supplied

    // Flip state first so any in-flight voting step aborts, then wait for drain.
    vault.set-state STATE-CLOSED
    while voting-active_:
      sleep --ms=10

    ui.show "VOTING CLOSED" "" "Thank you"
    emit-reply_ "OK closed"

  do-result_ -> none:
    if vault.is-corrupt:
      reply-err_ "vault_corrupt"
      return
    if vault.state != STATE-CLOSED:
      reply-err_ "not_closed"
      return
    skey := vault.station-key
    if not skey:
      reply-err_ "no_key"
      return

    tally-parts := List vault.candidate-count: "$(vault.tally-at it)"
    voted-refs := []
    vault.voter-count.repeat: |i|
      if vault.is-voted i:
        voted-refs.add (vault.ref-at i)

    body := "station=$(vault.station-id);cycle=$(vault.cycle-no);t=$(tally-parts.join ",");voted=$(vault.voted-count);refs=$(voted-refs.join ",")"
    mac-hex := hmac-sha256-hex skey body.to-byte-array
    emit-reply_ "RESULT $body $mac-hex"

  do-wipe_ args/string -> none:
    if args != "YES":
      reply-err_ "type_WIPE_YES"
      return
    vault.wipe-station
    emit-reply_ "OK wiped"

  // ---------------- Stand-Alone Voting Loop ----------------

  elapsed-ms-since_ start-us/int -> int:
    return (Time.monotonic-us - start-us) / Duration.MICROSECONDS-PER-MILLISECOND

  identify_ --abort-unless-voting/bool=true -> IdentifyResult:
    start-us := Time.monotonic-us
    best-score := 0
    best-idx/int? := null
    errs := 0

    vault.voter-count.repeat: |i|
      if abort-unless-voting and vault.state != STATE-VOTING:
        return IdentifyResult IDENTIFY-ABORTED null 0 (elapsed-ms-since_ start-us)
      r := sensor.download 2 (vault.template-at i)
      if r != FPM-OK:
        errs++
        if errs >= MAX-IDENTIFY-ERRORS_:
          return IdentifyResult IDENTIFY-SENSOR-ERROR null 0 (elapsed-ms-since_ start-us)
        continue.repeat
      m := sensor.match
      if m.code == FPM-OK and m.score >= MATCH-MIN-SCORE and m.score > best-score:
        best-score = m.score
        best-idx = i

    if best-idx:
      return IdentifyResult IDENTIFY-MATCH best-idx best-score (elapsed-ms-since_ start-us)
    return IdentifyResult IDENTIFY-NO-MATCH null 0 (elapsed-ms-since_ start-us)

  choose-candidate_ -> int?:
    nc := vault.candidate-count
    lines := List MAX-CANDIDATES: |b|
      b < nc
          ? "B$(b + 1): $(vault.candidate-name b)"
          : "B$(b + 1): unused"
    ui.show "Choose candidate:" lines[0] lines[1] lines[2]

    sel/int? := null
    timeout-us := CONFIRM-TIMEOUT-MS * Duration.MICROSECONDS-PER-MILLISECOND
    deadline-us := Time.monotonic-us + timeout-us
    while Time.monotonic-us < deadline-us:
      if vault.state != STATE-VOTING:
        return null
      b := ui.poll-button
      if not b:
        sleep --ms=10
        continue
      if b >= nc: continue
      if sel == b: return b
      sel = b
      ui.show
          "You chose:"
          vault.candidate-name b
          ""
          "Press B$(b + 1) again"
          "to CONFIRM"
          "Other: change"
      deadline-us = Time.monotonic-us + timeout-us
    return null

  voting-step_ -> none:
    voting-active_ = true
    try:
      if not idle-drawn_:
        ui.show "VOTING OPEN" "" "Place finger" "to vote"
        idle-drawn_ = true
      code := sensor.capture 1 IDLE-POLL-MS
      if code == FPM-NO-FINGER or vault.state != STATE-VOTING:
        return
      idle-drawn_ = false

      if code != FPM-OK:
        ui.show "Scan unclear" "Try again"
        sensor.wait-removal
        sleep --ms=MSG-MS
        return

      ui.show "Checking..." "Keep finger still"
      res := identify_ --abort-unless-voting
      if res.status == IDENTIFY-ABORTED or vault.state != STATE-VOTING:
        return
      sensor.wait-removal

      if res.status == IDENTIFY-SENSOR-ERROR:
        ui.show "Sensor error" "Call official"
        sleep --ms=MSG-MS
        return
      idx := res.index
      if res.status != IDENTIFY-MATCH or not idx:
        ui.show "Not recognised" "Try again"
        sleep --ms=MSG-MS
        return
      if vault.is-voted idx:
        ui.show "ALREADY VOTED" "" "Access denied"
        sleep --ms=MSG-MS
        return

      cand := choose-candidate_
      if vault.state != STATE-VOTING:
        return
      if not cand:
        ui.show "Cancelled" "No vote recorded"
        sleep --ms=MSG-MS
        return

      if vault.record-vote idx cand:
        ui.show "VOTE RECORDED" "" "Thank you"
      else:
        ui.show "Could not save" "Call official"
      sleep --ms=MSG-MS
    finally:
      voting-active_ = false

  // ---------------- Validation ----------------

  valid-id_ s/string -> bool:
    if s.is-empty or s.size > MAX-ID-LEN_: return false
    s.size.repeat: |i|
      c := s.at --raw i
      ok := (c >= '0' and c <= '9')
          or (c >= 'a' and c <= 'z')
          or (c >= 'A' and c <= 'Z')
          or c == '_'
          or c == '-'
      if not ok: return false
    return true

  valid-cand_ s/string -> bool:
    if s.is-empty or s.size > MAX-CAND-LEN_: return false
    s.size.repeat: |i|
      c := s.at --raw i
      if c < 32 or c > 126 or c == '|': return false
    return true
