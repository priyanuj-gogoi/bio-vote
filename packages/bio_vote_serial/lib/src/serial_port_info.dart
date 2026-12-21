/// Metadata describing an available host serial port.
final class SerialPortInfo {
  /// Creates a [SerialPortInfo] entry for [portName] and [description].
  const SerialPortInfo({
    required this.portName,
    required this.description,
    this.registryKey,
  });

  /// OS serial port identifier (e.g. `COM3` or `/dev/ttyUSB0`).
  final String portName;

  /// Human-readable device or driver description.
  final String description;

  /// Optional Windows registry value name where the port was discovered.
  final String? registryKey;

  /// Serializes this port descriptor to a JSON map.
  Map<String, Object?> toJson() => {
    'port_name': portName,
    'description': description,
    if (registryKey != null) 'registry_key': registryKey,
  };
}
