import ..src.ui
import .test_util

/**
Test subclass of DeviceUi that lets unit tests feed scripted button presses.
*/
class ScriptedUi extends DeviceUi:
  scripted-buttons_/List
  cursor_/int := 0
  shown-screens/List := []

  constructor .scripted-buttons_=[]:

  has-display -> bool:
    return false

  begin -> bool:
    return false

  show-lines lines/List --center/List=[] -> none:
    shown-screens.add lines

  poll-button -> int?:
    if cursor_ >= scripted-buttons_.size: return null
    val := scripted-buttons_[cursor_]
    cursor_++
    return val == null ? null : (val as int)

run-ui-tests -> none:
  runner := TestRunner "ui"

  runner.test "display geometry constants" ::
    assert-eq DeviceUi.LINE-COUNT 6
    assert-eq DeviceUi.LINE-HEIGHT 10
    assert-eq DeviceUi.DISPLAY-CENTER-X 64
    assert-eq DeviceUi.DEBOUNCE-MS 30

  runner.test "DeviceUi safe no-ops without hardware display" ::
    ui := DeviceUi
    assert-false ui.has-display
    ui.show "Line 1" "Line 2" --center=[1]
    ui.show-lines ["A", "B", "C"]
    ui.clear
    assert-null ui.poll-button
    ui.close

  runner.test "wait-button-confirm rejects out-of-range target index" ::
    ui := DeviceUi
    assert-throws :: ui.wait-button-confirm -1 --timeout-ms=50
    assert-throws :: ui.wait-button-confirm 0 --timeout-ms=50

  runner.test "ScriptedUi records shown screens and returns scripted buttons" ::
    ui := ScriptedUi [1, 2, null, 0]
    ui.show "Title" "Body" --center=[1]
    assert-eq ui.shown-screens.size 1
    assert-eq (ui.shown-screens[0] as List)[0] "Title"
    assert-eq ui.poll-button 1
    assert-eq ui.poll-button 2
    assert-null ui.poll-button
    assert-eq ui.poll-button 0
    assert-null ui.poll-button

  runner.finish

main:
  run-ui-tests
