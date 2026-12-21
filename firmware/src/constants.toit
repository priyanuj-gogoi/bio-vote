FW-VERSION ::= "1.0.0"
PROTO-VERSION ::= 1

// Host serial UART0 (ESP32-S3-DevKit USB-UART CH340 bridge).
PIN-HOST-TX ::= 43
PIN-HOST-RX ::= 44
HOST-BAUD ::= 115_200

// OLED I2C bus.
PIN-OLED-SDA ::= 8
PIN-OLED-SCL ::= 9
OLED-I2C-ADDR ::= 0x3C
OLED-I2C-FREQ ::= 400_000

// R307 optical fingerprint UART.
PIN-FP-TX ::= 17  // ESP32-S3 TX to R307 RXD.
PIN-FP-RX ::= 18  // ESP32-S3 RX from R307 TXD.
FP-BAUD ::= 57_600

// Three R13-507 push buttons (Candidates 1-3; Button 1 also confirms pairing).
BTN-PINS ::= [6, 5, 4]

// Limits and biometric matching thresholds.
MAX-VOTERS ::= 64
MIN-CANDIDATES ::= 2
MAX-CANDIDATES ::= 3
TEMPLATE-LEN ::= 768
KEY-LEN ::= 32
MATCH-MIN-SCORE ::= 50

// Operation timeouts and display delays in milliseconds.
FINGER-WAIT-MS ::= 15_000
IDLE-POLL-MS ::= 200
CONFIRM-TIMEOUT-MS ::= 10_000
PAIR-TIMEOUT-MS ::= 30_000
MSG-MS ::= 2_000

// Persistent device lifecycle states.
STATE-UNPAIRED ::= "UNPAIRED"
STATE-EMPTY ::= "EMPTY"
STATE-LOADING ::= "LOADING"
STATE-PROVISIONED ::= "PROVISIONED"
STATE-VOTING ::= "VOTING"
STATE-CLOSED ::= "CLOSED"
