# Bio-Vote Architecture

Bio-Vote is a fingerprint-based electronic voting system combining a local
Dart HTTP/WebSocket administration server, an offline-capable web console, and
an ESP32-S3 Toit firmware device connected over encrypted USB serial.

## Repository Layout

| Path | Responsibility |
| --- | --- |
| `bin/bio_vote.dart` | CLI entrypoint for the HTTP/WebSocket server |
| `lib/` | Relic server, Drift/SQLite persistence, RBAC, and device manager |
| `packages/bio_vote_protocol/` | Shared crypto, E2EE framing, R307 limits, and result verifier |
| `packages/bio_vote_serial/` | Native serial transport (Win32/POSIX FFI), client, and simulator |
| `web/` | Static election administration console served at `/` |
| `firmware/src/` | ESP32-S3 Toit firmware (R307 driver, OLED UI, flash vault, E2EE) |
| `firmware/test/` | Component and full lifecycle tests executed via `toit run` |
| `test/` | Root server unit/API tests |
| `integration_test/` | Multi-role end-to-end integration tests |
| `benchmark/` | Micro-benchmarks for hot-path cryptographic primitives |
| `tool/` | Cross-platform verification runner (`tool/verify.dart`) |

## Security Model

- **Staff authentication:** Argon2id password hashes (`hashlib`), opaque
  server-side session tokens stored as SHA-256 hashes, and sliding-window
  per-account rate limiting with temporary lockout.
- **First-time bootstrap:** Loopback requests (`127.0.0.0/8`, `::1`, or
  IPv4-mapped `::ffff:127.0.0.0/104` without proxy forwarding headers) can
  create the initial `super_admin` without a setup token. Remote/proxied
  requests must present `X-Admin-Token` matching `BIO_VOTE_ADMIN_TOKEN` or
  `.data/admin_token.txt`. The token file and in-memory token are deleted once
  setup completes (and on restart if a user already exists).
- **Server vault (`.data/`):** Domain-separated AES-256-GCM keys derived via
  HKDF-SHA256 from `.data/master.key` seal fingerprint templates, station
  signing keys, device master keys, and the HMAC-chained audit log.
- **Device serial channel (E2EE):** Mutual nonce challenge-response derives
  directional AES-256-CBC + HMAC-SHA256 keys (`EVM_S2D_*` / `EVM_D2S_*`) with
  strict monotonic sequence numbers rejecting replays and out-of-order frames.
- **Device flash vault:** Uses Toit flash bucket `"bio-vote/v1"` with
  AES-256-CBC + HMAC-SHA256 sealed blobs and a write-ahead journal
  (`pend_blob`) to prevent lost or double-counted votes on power loss.
- **Signed results:** Device replies with
  `RESULT station=<id>;cycle=<n>;t=<tallies>;voted=<count>;refs=<refs> <hmac>`
  authenticated with the station key; `ResultVerifier` verifies both the MAC
  and arithmetic/roster invariants before accepting results.

## Configuration

| Option / Env Var | Default | Description |
| --- | --- | --- |
| `--host` | `127.0.0.1` | Bind address for HTTP/WebSocket server |
| `--port`, `-p` | `8000` | Listening HTTP port |
| `--data-dir` / `BIO_VOTE_DATA_DIR` | `.data` | Vault & SQLite directory |
| `--web-dir` | `web` | Static web console directory |
| `BIO_VOTE_ADMIN_TOKEN` | generated | Optional bootstrap token override |

## Hardware & Firmware

Target hardware: ESP32-S3-DevKit (WROOM-1-N16R8), R307/R307S optical
fingerprint reader (UART 57600 baud), SSD1306 128×64 I2C OLED (`0x3C`), and
3 momentary push buttons.

Core wire replies start with `OK BIOVOTE ...` on `PING`, emit `EVT ...`
progress lines, and use `SEC <seq16> <iv_hex> <ct_b64> <mac_hex>` for all
post-authentication commands (`INFO`, `ENROLL`, `DUP_*`, `STATION_*`,
`VOTER_ADD`, `CANDS`, `BENCH`, `START`, `CLOSE`, `RESULT`, `WIPE YES`).

## Running & Testing

```powershell
# Start server
dart run bin/bio_vote.dart

# Run Dart checks, tests, and (when toit is installed) firmware tests
dart run tool/verify.dart

# Run benchmark
dart run benchmark/crypto_benchmark.dart

# Run firmware tests directly
toit run --project-root firmware firmware/test/all_tests.toit
```
