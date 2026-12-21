/// Native host device serial transport (Win32 kernel32/advapi32 & POSIX termios
/// via dart:ffi), E2EE session client, and virtual ESP32-S3 device simulator.
library;

export 'src/device_client.dart';
export 'src/native_serial_transport.dart';
export 'src/serial_port_info.dart';
export 'src/serial_transport.dart';
export 'src/simulated_device.dart';
