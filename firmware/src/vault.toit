import io
import system.storage
import .constants show
    KEY-LEN
    MAX-CANDIDATES
    MAX-VOTERS
    MIN-CANDIDATES
    STATE-EMPTY
    STATE-LOADING
    STATE-UNPAIRED
    STATE-VOTING
import .crypto show
    concat-bytes
    decrypt-cbc-hmac
    encrypt-cbc-hmac
    hkdf-sha256
    wipe-bytes

/**
Persistent encrypted storage for pairing credentials, voters, tallies, and
  voted bitmaps.

Call $begin after instantiation to recover any pending journal entry and load
  the station cache into RAM. Call $close to wipe sensitive RAM state and close
  the underlying flash bucket.
*/
class FlashVault:
  static BITMAP-BYTES_ ::= (MAX-VOTERS + 7) / 8
  static BLOB-HEADER-BYTES_ ::= 48  // 16-byte IV plus 32-byte HMAC-SHA256.
  static JOURNAL-BYTES_ ::= 12      // Three big-endian uint32 values.

  bucket_/storage.Bucket
  flash-enc_/ByteArray? := null
  flash-mac_/ByteArray? := null

  constructor --bucket-name/string="bio-vote/v1":
    bucket_ = storage.Bucket.open --flash bucket-name

  // In-RAM decrypted cache for fast 1:N matching during voting.
  refs_/List := []
  templates_/List := []
  candidates_/List := []
  tallies_/List := []
  voted-bitmap_/ByteArray := ByteArray BITMAP-BYTES_
  station-id_/string := ""
  cycle-no_/int := 1
  station-key_/ByteArray? := null
  state_/string := STATE-UNPAIRED
  corrupt_/bool := false

  /**
  Loads pairing keys, replays any interrupted vote journal, and populates the
    in-RAM station cache.
  */
  begin -> none:
    corrupt_ = false
    dmk := bucket_.get "dmk"
    if dmk is ByteArray and dmk.size == KEY-LEN:
      derive-flash-keys_ dmk
      st := bucket_.get "state"
      state_ = st is string ? st : STATE-EMPTY
      sid := bucket_.get "station"
      station-id_ = sid is string ? sid : ""
      cyc := bucket_.get "cycle"
      cycle-no_ = cyc is int ? cyc : 1

      err := catch --trace:
        recover-pending-vote_
        load-station_
      if err:
        corrupt_ = true
        clear-ram_
    else:
      state_ = STATE-UNPAIRED

  /**
  Wipes sensitive material from RAM and closes the underlying flash bucket.
  */
  close -> none:
    clear-ram_
    wipe-bytes flash-enc_
    wipe-bytes flash-mac_
    flash-enc_ = null
    flash-mac_ = null
    bucket_.close

  derive-flash-keys_ dmk/ByteArray -> none:
    wipe-bytes flash-enc_
    wipe-bytes flash-mac_
    flash-enc_ = hkdf-sha256 dmk --info="EVM_FLASH_ENC".to-byte-array
    flash-mac_ = hkdf-sha256 dmk --info="EVM_FLASH_MAC".to-byte-array

  /**
  Whether the device has been paired with a server master key.
  */
  is-paired -> bool:
    return flash-enc_ != null

  /**
  Whether integrity verification failed while loading the flash vault.
  */
  is-corrupt -> bool:
    return corrupt_

  /**
  The paired device identifier, or `"UNPAIRED"` if unpaired.
  */
  device-id -> string:
    v := bucket_.get "device_id"
    return v is string ? v : "UNPAIRED"

  /**
  The stored device master key, or null if unpaired.
  */
  device-master-key -> ByteArray?:
    v := bucket_.get "dmk"
    return v is ByteArray ? v : null

  /**
  Persists pairing credentials $dev-id and $dmk, derives flash keys, and resets
    any prior station data.
  */
  set-pairing dev-id/string dmk/ByteArray -> none:
    bucket_["device_id"] = dev-id
    bucket_["dmk"] = dmk
    derive-flash-keys_ dmk
    wipe-station
    set-state STATE-EMPTY

  /**
  The current lifecycle state string.
  */
  state -> string: return state_

  /**
  The active station identifier, or an empty string if none is loaded.
  */
  station-id -> string: return station-id_

  /**
  The election cycle number for the active station.
  */
  cycle-no -> int: return cycle-no_

  /**
  The number of voters currently loaded.
  */
  voter-count -> int: return refs_.size

  /**
  The number of candidates currently loaded.
  */
  candidate-count -> int: return candidates_.size

  /**
  Whether a station signing key has been provisioned.
  */
  has-key -> bool: return station-key_ != null

  /**
  The provisioned station signing key, or null if none is stored.
  */
  station-key -> ByteArray?: return station-key_

  /**
  Returns the voter reference string at 0-based index $idx.
  */
  ref-at idx/int -> string: return refs_[idx] as string

  /**
  Returns the decrypted fingerprint template at 0-based index $idx.
  */
  template-at idx/int -> ByteArray: return templates_[idx] as ByteArray

  /**
  Returns the candidate display name at 0-based index $idx.
  */
  candidate-name idx/int -> string: return candidates_[idx] as string

  /**
  Returns the vote tally for the candidate at 0-based index $idx.
  */
  tally-at idx/int -> int: return tallies_[idx] as int

  /**
  Updates the persisted device lifecycle state to $s.
  */
  set-state s/string -> none:
    state_ = s
    bucket_["state"] = s

  encode-u32_ v/int -> ByteArray:
    out := ByteArray 4
    io.BIG-ENDIAN.put-uint32 out 0 v
    return out

  seal-blob_ label/string plain/ByteArray -> ByteArray:
    enc := flash-enc_
    mac := flash-mac_
    if not enc or not mac: throw "Vault not paired"
    box := encrypt-cbc-hmac
        --enc-key=enc
        --mac-key=mac
        --plaintext=plain
        --aad=label.to-byte-array
    return concat-bytes [box.iv, box.mac, box.ciphertext]

  open-blob_ label/string blob/ByteArray -> ByteArray:
    enc := flash-enc_
    mac-k := flash-mac_
    if not enc or not mac-k: throw "Vault not paired"
    if blob.size < BLOB-HEADER-BYTES_: throw "Corrupt flash blob"
    iv := blob[0 .. 16]
    mac := blob[16 .. 48]
    ct := blob[48 ..]
    return decrypt-cbc-hmac
        --enc-key=enc
        --mac-key=mac-k
        --iv=iv
        --ciphertext=ct
        --mac=mac
        --aad=label.to-byte-array

  clear-ram_ -> none:
    templates_.do: |tmpl/ByteArray| wipe-bytes tmpl
    refs_.clear
    templates_.clear
    candidates_.clear
    tallies_.clear
    voted-bitmap_ = ByteArray BITMAP-BYTES_
    wipe-bytes station-key_
    station-key_ = null

  /**
  Removes all station provisioning, voter, tally, and journal data from flash
    and RAM while keeping device pairing intact.
  */
  wipe-station -> none:
    MAX-VOTERS.repeat: |i|
      bucket_.remove "v_$i"
      bucket_.remove "r_$i"
    MAX-CANDIDATES.repeat: |i|
      bucket_.remove "c_$i"
      bucket_.remove "t_$i"
    [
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
    ].do: bucket_.remove it

    clear-ram_
    station-id_ = ""
    cycle-no_ = 1
    corrupt_ = false
    if is-paired:
      set-state STATE-EMPTY

  /**
  Wipes any previous station and initializes loading for station $id and cycle
    $cyc.
  */
  begin-station id/string cyc/int -> bool:
    wipe-station
    station-id_ = id
    cycle-no_ = cyc
    bucket_["station"] = id
    bucket_["cycle"] = cyc
    bucket_["nv"] = 0
    bucket_["nc"] = 0
    bucket_["voted"] = seal-blob_ "voted|$station-id_|$cycle-no_" voted-bitmap_
    set-state STATE-LOADING
    return true

  /**
  Encrypts and appends a voter with reference $ref and template $tmpl.

  Returns false if the vault is at capacity or $ref is already registered.
  */
  add-voter ref/string tmpl/ByteArray -> bool:
    n := refs_.size
    if n >= MAX-VOTERS or (refs_.contains ref): return false
    bucket_["r_$n"] = ref
    bucket_["v_$n"] = seal-blob_ "voter|$n|$ref" tmpl
    bucket_["nv"] = n + 1
    refs_.add ref
    templates_.add tmpl
    return true

  /**
  Stores the candidate $names and initializes their encrypted tallies to zero.

  Returns false if the count of $names is outside [$MIN-CANDIDATES,
    $MAX-CANDIDATES].
  */
  set-candidates names/List -> bool:
    if names.size < MIN-CANDIDATES or names.size > MAX-CANDIDATES: return false
    candidates_.clear
    tallies_.clear
    names.size.repeat: |i|
      name := names[i] as string
      bucket_["c_$i"] = name
      bucket_["t_$i"] = seal-blob_ "tally|$station-id_|$cycle-no_|$i" (encode-u32_ 0)
      candidates_.add name
      tallies_.add 0
    bucket_["nc"] = names.size
    return true

  /**
  Encrypts and persists the station signing $key ($KEY-LEN bytes).
  */
  set-station-key key/ByteArray -> bool:
    if key.size != KEY-LEN: return false
    bucket_["key"] = seal-blob_ "station_key|$station-id_|$cycle-no_" key
    wipe-bytes station-key_
    station-key_ = key.copy
    return true

  /**
  Returns whether the voter at 0-based index $idx has already voted.
  */
  is-voted idx/int -> bool:
    if idx < 0 or idx >= MAX-VOTERS: return false
    return ((voted-bitmap_[idx >> 3] >> (idx & 7)) & 1) == 1

  /**
  Counts how many loaded voters have cast a vote.
  */
  voted-count -> int:
    count := 0
    refs_.size.repeat: |i|
      if is-voted i: count++
    return count

  /**
  Records a vote for candidate $cand by voter $idx using a sealed write-ahead
    journal so power loss cannot double-count or lose a committed vote.

  Returns true if the vote was durably stored, or false if the vote was
    rejected or could not be persisted.
  */
  record-vote idx/int cand/int -> bool:
    if corrupt_ or state_ != STATE-VOTING:
      return false
    if idx < 0 or idx >= refs_.size or cand < 0 or cand >= candidates_.size:
      return false
    if is-voted idx: return false

    new-tally := (tallies_[cand] as int) + 1
    journal := ByteArray JOURNAL-BYTES_
    io.BIG-ENDIAN.put-uint32 journal 0 idx
    io.BIG-ENDIAN.put-uint32 journal 4 cand
    io.BIG-ENDIAN.put-uint32 journal 8 new-tally

    next-bitmap := voted-bitmap_.copy
    next-bitmap[idx >> 3] |= 1 << (idx & 7)

    err := catch --trace:
      bucket_["pend_blob"] = seal-blob_ "pending|$station-id_|$cycle-no_" journal
      bucket_["t_$cand"] = seal-blob_ "tally|$station-id_|$cycle-no_|$cand" (encode-u32_ new-tally)
      bucket_["voted"] = seal-blob_ "voted|$station-id_|$cycle-no_" next-bitmap
      bucket_.remove "pend_blob"
    if err: return false

    tallies_[cand] = new-tally
    voted-bitmap_ = next-bitmap
    return true

  recover-pending-vote_ -> none:
    p-enc := bucket_.get "pend_blob"
    if not p-enc: return
    if p-enc is not ByteArray: throw "Corrupt pending journal"
    plain := open-blob_ "pending|$station-id_|$cycle-no_" p-enc
    if plain.size != JOURNAL-BYTES_: throw "Invalid pending journal length"

    idx := io.BIG-ENDIAN.uint32 plain 0
    cand := io.BIG-ENDIAN.uint32 plain 4
    new-tally := io.BIG-ENDIAN.uint32 plain 8

    if idx < MAX-VOTERS and cand < MAX-CANDIDATES:
      bucket_["t_$cand"] = seal-blob_ "tally|$station-id_|$cycle-no_|$cand" (encode-u32_ new-tally)
      bm-enc := bucket_.get "voted"
      bm := ByteArray BITMAP-BYTES_
      if bm-enc is ByteArray:
        bm = open-blob_ "voted|$station-id_|$cycle-no_" bm-enc
        if bm.size != BITMAP-BYTES_: throw "Corrupt voted bitmap"
      bm[idx >> 3] |= 1 << (idx & 7)
      bucket_["voted"] = seal-blob_ "voted|$station-id_|$cycle-no_" bm
    bucket_.remove "pend_blob"

  load-station_ -> none:
    clear-ram_
    if state_ == STATE-EMPTY or state_ == STATE-UNPAIRED:
      return

    bm-enc := bucket_.get "voted"
    if bm-enc is ByteArray:
      bm := open-blob_ "voted|$station-id_|$cycle-no_" bm-enc
      if bm.size != BITMAP-BYTES_: throw "Invalid voted bitmap length"
      voted-bitmap_ = bm

    raw-nv := bucket_.get "nv"
    nv := raw-nv is int ? (min raw-nv MAX-VOTERS) : 0
    nv.repeat: |i|
      ref := bucket_.get "r_$i"
      enc := bucket_.get "v_$i"
      if ref is not string or enc is not ByteArray:
        throw "Missing voter record $i"
      plain := open-blob_ "voter|$i|$ref" enc
      refs_.add ref
      templates_.add plain

    raw-nc := bucket_.get "nc"
    nc := raw-nc is int ? (min raw-nc MAX-CANDIDATES) : 0
    nc.repeat: |i|
      cname := bucket_.get "c_$i"
      t-enc := bucket_.get "t_$i"
      if cname is not string or t-enc is not ByteArray:
        throw "Missing candidate/tally record $i"
      t-bytes := open-blob_ "tally|$station-id_|$cycle-no_|$i" t-enc
      if t-bytes.size != 4: throw "Invalid tally length"
      candidates_.add cname
      tallies_.add (io.BIG-ENDIAN.uint32 t-bytes 0)

    k-enc := bucket_.get "key"
    if k-enc is ByteArray:
      station-key_ = open-blob_ "station_key|$station-id_|$cycle-no_" k-enc
