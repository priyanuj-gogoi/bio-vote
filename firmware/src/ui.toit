import font show Font
import font-x11-adobe.sans-08
import gpio
import i2c
import monitor
import pixel-display show ALIGN-CENTER ALIGN-LEFT Label PixelDisplay Style
import pixel-display.two-color show BLACK WHITE
import ssd1306 show Ssd1306
import .constants show
    BTN-PINS
    OLED-I2C-ADDR
    OLED-I2C-FREQ
    PAIR-TIMEOUT-MS
    PIN-OLED-SCL
    PIN-OLED-SDA

/**
Controller for the SSD1306 OLED display and push buttons.

Call $begin before drawing or reading buttons, and call $close when the
  hardware resources are no longer needed. Display updates are serialized with
  an internal mutex so concurrent tasks can safely call $show.
*/
class DeviceUi:
  static LINE-COUNT ::= 6
  static LINE-HEIGHT ::= 10
  static DISPLAY-CENTER-X ::= 64
  static DEBOUNCE-MS ::= 30
  static DEBOUNCE-US ::= DEBOUNCE-MS * Duration.MICROSECONDS-PER-MILLISECOND

  font_/Font ::= Font [sans-08.ASCII]
  display-mutex_/monitor.Mutex ::= monitor.Mutex

  bus_/i2c.Bus? := null
  device_/i2c.Device? := null
  display_/PixelDisplay? := null
  labels_/List := []
  buttons_/List := []
  last-state_/List := []
  last-change-us_/List := []

  /**
  Whether the OLED display is initialized and ready for drawing.
  */
  has-display -> bool:
    return display_ != null

  /**
  Initializes the push-button GPIO pins and the SSD1306 OLED display.

  Returns true if the OLED display was detected at $OLED-I2C-ADDR and
    initialized, or false if the display could not be started. The push buttons
    remain active even when this method returns false.
  */
  begin -> bool:
    display-mutex_.do:
      close-locked_

      buttons_ = BTN-PINS.map: gpio.Pin it --input --pull-up
      last-state_ = List BTN-PINS.size: false
      last-change-us_ = List BTN-PINS.size: -DEBOUNCE-US

      succeeded := false
      bus/i2c.Bus? := null
      device/i2c.Device? := null

      catch --trace:
        try:
          bus = i2c.Bus
              --sda=PIN-OLED-SDA
              --scl=PIN-OLED-SCL
              --frequency=OLED-I2C-FREQ

          if not (bus.scan).contains OLED-I2C-ADDR:
            return false

          device = bus.device OLED-I2C-ADDR
          driver := Ssd1306.i2c device
          display := PixelDisplay.two-color driver
          display.background = BLACK
          display.set-styles [
            Style --type-map={"label": Style --font=font_ --color=WHITE},
          ]

          labels := List LINE-COUNT: |i|
            label := Label --x=0 --y=((i + 1) * LINE-HEIGHT) --text=""
            display.add label
            label
          display.draw

          bus_ = bus
          device_ = device
          labels_ = labels
          display_ = display
          succeeded = true
          return true
        finally:
          if not succeeded:
            if device: device.close
            if bus: bus.close
    return false

  /**
  Releases all GPIO and I2C resources owned by this controller.
  */
  close -> none:
    display-mutex_.do:
      close-locked_

  close-locked_ -> none:
    display_ = null
    labels_ = []
    if device_:
      device_.close
      device_ = null
    if bus_:
      bus_.close
      bus_ = null
    buttons_.do: |pin/gpio.Pin| pin.close
    buttons_ = []
    last-state_ = []
    last-change-us_ = []

  /**
  Displays up to six text lines ($l1 through $l6) on the OLED screen.

  Any 1-based line number listed in $center is horizontally centered; all other
    lines are left-aligned. Does nothing if the display is not initialized.
  */
  show -> none
      l1/string=""
      l2/string=""
      l3/string=""
      l4/string=""
      l5/string=""
      l6/string=""
      --center/List=[]:
    show-lines [l1, l2, l3, l4, l5, l6] --center=center

  /**
  Displays the strings in $lines on the OLED screen.

  Up to $LINE-COUNT lines are shown; missing entries are cleared. Any 1-based
    line number listed in $center is horizontally centered; all other lines are
    left-aligned. Does nothing if the display is not initialized.
  */
  show-lines lines/List --center/List=[] -> none:
    display-mutex_.do:
      display := display_
      if not display: return
      labels_.size.repeat: |i|
        label := labels_[i] as Label
        if center.contains (i + 1):
          label.x = DISPLAY-CENTER-X
          label.alignment = ALIGN-CENTER
        else:
          label.x = 0
          label.alignment = ALIGN-LEFT
        label.text = i < lines.size ? lines[i] : ""
      display.draw

  /**
  Clears all text lines on the OLED screen.
  */
  clear -> none:
    show-lines []

  /**
  Polls all push buttons for a new debounced press.

  Returns the 0-based index of the first newly pressed button, or null if no
    new press occurred.
  */
  poll-button -> int?:
    now-us := Time.monotonic-us
    buttons_.size.repeat: |i|
      pin := buttons_[i] as gpio.Pin
      pressed := pin.get == 0
      if pressed != last-state_[i] and (now-us - last-change-us_[i]) > DEBOUNCE-US:
        last-state_[i] = pressed
        last-change-us_[i] = now-us
        if pressed: return i
    return null

  /**
  Waits up to $timeout-ms milliseconds for a debounced press on the 0-based
    button at $target-idx.

  Returns true if the button was pressed before the timeout elapsed, or false
    if the wait timed out.

  # Errors
  It is an error if $target-idx is out of range for the initialized buttons.
  */
  wait-button-confirm target-idx/int --timeout-ms/int=PAIR-TIMEOUT-MS -> bool:
    if target-idx < 0 or target-idx >= buttons_.size:
      throw "INVALID_ARGUMENT"

    pin := buttons_[target-idx] as gpio.Pin
    catch --unwind=(: it != DEADLINE-EXCEEDED-ERROR):
      with-timeout --ms=timeout-ms:
        // Wait for release first so a held button does not trigger immediately.
        if pin.get == 0:
          pin.wait-for 1
          sleep --ms=DEBOUNCE-MS
        while true:
          pin.wait-for 0
          sleep --ms=DEBOUNCE-MS
          if pin.get == 0:
            last-state_[target-idx] = true
            last-change-us_[target-idx] = Time.monotonic-us
            return true
    return false
