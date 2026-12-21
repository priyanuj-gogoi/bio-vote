import .application show Application

/**
Entry point for the Bio-Vote ESP32-S3 firmware.

Hardware target:
- ESP32-S3-DevKit (WROOM-1-N16R8, 16 MB Flash, 8 MB OPI PSRAM).
- R307 / R307S optical fingerprint reader (UART 57600 baud, 5 V).
- 0.96-inch I2C SSD1306 128x64 OLED display (0x3C, 3.3 V).
- 3x R13-507 16 mm momentary push buttons (NO, internal pull-up, active LOW).
*/

main:
  app := Application
  try:
    app.run
  finally:
    app.close
