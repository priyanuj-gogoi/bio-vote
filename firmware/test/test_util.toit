/**
Minimal assertion and suite runner helpers for Bio-Vote firmware tests.
*/
class TestRunner:
  name/string
  passed/int := 0
  failed/int := 0

  constructor .name:

  test label/string block/Lambda -> none:
    err := catch --trace=false:
      block.call
    if err:
      failed++
      print "  FAIL [$name] $label: $err"
    else:
      passed++
      print "  PASS [$name] $label"

  finish -> none:
    total := passed + failed
    print "[$name] $passed/$total passed"
    if failed > 0:
      throw "$name failed: $failed of $total test(s) failed"

assert-true value/bool msg/string="expected true":
  if not value: throw msg

assert-false value/bool msg/string="expected false":
  if value: throw msg

assert-eq actual expected msg/string="":
  if actual != expected:
    prefix := msg.is-empty ? "" : "$msg: "
    throw "$(prefix)expected <$expected> but got <$actual>"

assert-neq actual unexpected msg/string="":
  if actual == unexpected:
    prefix := msg.is-empty ? "" : "$msg: "
    throw "$(prefix)expected value to differ from <$unexpected>"

assert-null value msg/string="expected null":
  if value != null: throw "$msg (got <$value>)"

assert-not-null value msg/string="expected non-null":
  if value == null: throw msg

assert-bytes-eq actual/ByteArray expected/ByteArray msg/string="byte arrays differ":
  if actual.size != expected.size:
    throw "$msg: expected length $(expected.size) but got $(actual.size)"
  actual.size.repeat: |i|
    if actual[i] != expected[i]:
      throw "$msg: mismatch at index $i (expected $(expected[i]), got $(actual[i]))"

assert-contains str/string sub/string msg/string="":
  if not (str.contains sub):
    prefix := msg.is-empty ? "" : "$msg: "
    throw "$(prefix)expected <$str> to contain <$sub>"

assert-throws block/Lambda msg/string="expected exception":
  threw := false
  catch:
    block.call
    return
  threw = true
  if not threw: throw msg
