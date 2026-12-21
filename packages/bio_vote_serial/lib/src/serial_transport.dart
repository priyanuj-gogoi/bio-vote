import 'dart:async';

/// Line-oriented bidirectional transport abstraction for an EVM serial link.
///
/// Implemented by `NativeSerialTransport` for physical USB-serial hardware
/// and by `SimulatedEvmDevice` for deterministic integration/E2E testing.
abstract interface class SerialLineTransport {
  /// OS serial port identifier or simulator name.
  String get portName;

  /// Whether the transport is currently open.
  bool get isOpen;

  /// Broadcast stream of newline-delimited lines received from the device.
  Stream<String> get lines;

  /// Opens the serial transport.
  Future<void> open();

  /// Pulses the hardware reset line if supported by the transport.
  Future<void> pulseReset();

  /// Writes a single command [line] terminated by a newline.
  Future<void> writeLine(String line);

  /// Closes the serial transport and releases OS handles.
  Future<void> close();
}
