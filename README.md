# Bio-Vote

A fingerprint-based electronic voting system with secure result verification,
combining a local Dart HTTP/WebSocket administration server, a static web
console, and ESP32-S3 Toit firmware communicating over an encrypted USB serial
channel.

## Features

- **End-to-end encrypted serial link:** Mutual nonce challenge-response derives
  directional AES-256-CBC + HMAC-SHA256 session keys with strict monotonic
  sequence tracking (`SEC` framing) to reject replays and tampering.
- **Role-based access control (RBAC):** Argon2id password hashing, SHA-256
  hashed session tokens, per-account brute-force lockout, and six roles
  (`super_admin`, `station_admin`, `voter_officer`, `candidate_officer`,
  `election_officer`, `auditor`).
- **Loopback-aware bootstrap:** Creating the first `super_admin` from a local
  loopback address requires no setup token. Remote or proxied requests must
  supply `X-Admin-Token` (`.data/admin_token.txt` or `BIO_VOTE_ADMIN_TOKEN`).
  The token file and in-memory token are deleted automatically once setup
  completes.
- **Encrypted persistence:** Server vault (`.data/master.key` +
  `.data/bio_vote.db`) uses domain-separated AES-256-GCM keys via HKDF-SHA256.
  The ESP32-S3 flash vault (`"bio-vote/v1"`) encrypts templates, tallies, and
  voted bitmaps with a write-ahead journal (`pend_blob`) for crash recovery.
- **Global duplicate rejection & verifiable results:** Cross-station biometric
  duplicate checks run through the R307 sensor, results are HMAC-SHA256 signed
  by the station key and checked by `ResultVerifier`, and server actions are
  recorded in a tamper-evident HMAC-chained audit log.

## Project Structure

| Path | Description |
| --- | --- |
| `bin/bio_vote.dart` | CLI entrypoint for the Bio-Vote server |
| `lib/` | Relic HTTP/WebSocket server, Drift/SQLite DB, RBAC, device manager |
| `packages/bio_vote_protocol/` | Shared crypto, E2EE framing, R307 limits, result verifier |
| `packages/bio_vote_serial/` | Win32/POSIX FFI serial transport, client, and simulator |
| `web/` | Static election administration console served at `/` |
| `firmware/src/` | ESP32-S3 Toit firmware (R307 driver, OLED UI, vault, E2EE) |
| `firmware/test/` | Component and full end-to-end Toit firmware tests |
| `test/` | Server API and security unit tests |
| `integration_test/` | Multi-role RBAC end-to-end integration tests |
| `benchmark/` | Cryptographic micro-benchmarks |
| `tool/verify.dart` | Cross-platform analysis and test runner |
| `doc/architecture.md` | Detailed architecture and wire protocol overview |

## Hardware Target

| Component | Connection / Spec |
| --- | --- |
| MCU | ESP32-S3-DevKit (WROOM-1-N16R8, 16 MB Flash, 8 MB PSRAM) |
| Host UART (`UART0`) | TX GPIO `43`, RX GPIO `44`, `115200` baud |
| R307 / R307S Fingerprint | TX GPIO `17`, RX GPIO `18`, `57600` baud, 5 V |
| SSD1306 128×64 OLED | I2C SDA GPIO `8`, SCL GPIO `9`, addr `0x3C`, `400 kHz`, 3.3 V |
| 3× Push Buttons (NO) | GPIO `6`, `5`, `4` (active LOW, internal pull-up; B1 confirms pairing) |

## Requirements

- **Dart SDK** `^3.10.0` (workspace includes `packages/bio_vote_protocol` and
  `packages/bio_vote_serial`)
- **Toit SDK / Jaguar** (optional, required for compiling/flashing firmware and
  running `firmware/test/`)

## Getting Started

1. Install dependencies:

   ```powershell
   dart pub get
   ```

2. Start the server (binds to `http://127.0.0.1:8000` by default):

   ```powershell
   dart run bin/bio_vote.dart
   ```

3. Open `http://127.0.0.1:8000` in your browser and create the initial
   administrator account.

> **Note:** On remote or proxied connections (for example when using
> `--host 0.0.0.0`), the console asks for the one-time setup token printed at
> startup and stored in `.data/admin_token.txt` (overridable via
> `BIO_VOTE_ADMIN_TOKEN`). Once the first administrator is created, the token
> file is removed automatically.

## CLI Options & Environment Variables

| Option / Env Var | Default | Description |
| --- | --- | --- |
| `--host` | `127.0.0.1` | Bind address |
| `--port`, `-p` | `8000` | HTTP/WebSocket port |
| `--data-dir` / `BIO_VOTE_DATA_DIR` | `.data` | Vault and SQLite directory |
| `--web-dir` | `web` | Static web console directory |
| `BIO_VOTE_ADMIN_TOKEN` | generated | Optional bootstrap token override |
| `--help`, `-h` | — | Print usage and exit |

## Testing & Verification

Run the full verification suite (analyzer, server/protocol/serial/integration
tests, plus Toit firmware analysis and tests when `toit` is installed):

```powershell
dart run tool/verify.dart
```

Run individual suites or benchmarks:

```powershell
# Dart static analysis and tests
dart analyze
dart test
dart test packages/bio_vote_protocol
dart test packages/bio_vote_serial
dart test integration_test

# Skip or require firmware checks in tool/verify.dart
dart run tool/verify.dart --skip-firmware
dart run tool/verify.dart --firmware

# Cryptographic micro-benchmark
dart run benchmark/crypto_benchmark.dart

# Toit firmware analysis and tests (component + full lifecycle)
toit analyze --project-root firmware firmware/src/main.toit firmware/test/all_tests.toit
toit run --project-root firmware firmware/test/all_tests.toit
```

Individual firmware component tests can also be run directly (e.g.,
`toit run --project-root firmware firmware/test/crypto_test.toit`).

## Documentation

See [doc/architecture.md](doc/architecture.md) for the security model, storage
layout, and serial wire protocol details.

## Authors & License

Originally developed by **Priyanuj Gogoi** and **Sahiba Khanam** as an MCA 3rd
Semester (Batch 2025-27) project at Assam Engineering College. See
[NOTICE](NOTICE) and [LICENSE](LICENSE) (Apache License 2.0).
