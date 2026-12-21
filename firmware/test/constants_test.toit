import ..src.constants
import .test_util

run-constants-tests -> none:
  runner := TestRunner "constants"

  runner.test "version and protocol constants" ::
    assert-eq FW-VERSION "1.0.0"
    assert-eq PROTO-VERSION 1

  runner.test "hardware and biometric limits" ::
    assert-eq MAX-VOTERS 64
    assert-eq MIN-CANDIDATES 2
    assert-eq MAX-CANDIDATES 3
    assert-true MIN-CANDIDATES <= MAX-CANDIDATES
    assert-eq TEMPLATE-LEN 768
    assert-eq KEY-LEN 32
    assert-eq MATCH-MIN-SCORE 50
    assert-eq BTN-PINS.size MAX-CANDIDATES

  runner.test "baud rates and timeouts are positive" ::
    assert-true HOST-BAUD > 0
    assert-true FP-BAUD > 0
    assert-true OLED-I2C-FREQ > 0
    assert-true FINGER-WAIT-MS > 0
    assert-true IDLE-POLL-MS > 0
    assert-true CONFIRM-TIMEOUT-MS > 0
    assert-true PAIR-TIMEOUT-MS > 0
    assert-true MSG-MS > 0

  runner.test "lifecycle states are distinct" ::
    states := [
      STATE-UNPAIRED,
      STATE-EMPTY,
      STATE-LOADING,
      STATE-PROVISIONED,
      STATE-VOTING,
      STATE-CLOSED,
    ]
    assert-eq states.size 6
    seen := {}
    states.do:
      assert-false (seen.contains it) "duplicate state $it"
      seen.add it

  runner.finish

main:
  run-constants-tests
