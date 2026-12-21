import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:bio_vote_serial/src/serial_port_info.dart';
import 'package:bio_vote_serial/src/serial_transport.dart';
import 'package:ffi/ffi.dart';

// ---------------- Win32 FFI Types & Bindings ----------------

final class _Dcb extends Struct {
  @Uint32()
  external int dcbLength;
  @Uint32()
  external int baudRate;
  @Uint32()
  external int flags;
  @Uint16()
  external int wReserved;
  @Uint16()
  external int xonLim;
  @Uint16()
  external int xoffLim;
  @Uint8()
  external int byteSize;
  @Uint8()
  external int parity;
  @Uint8()
  external int stopBits;
  @Int8()
  external int xonChar;
  @Int8()
  external int xoffChar;
  @Int8()
  external int errorChar;
  @Int8()
  external int eofChar;
  @Int8()
  external int evtChar;
  @Uint16()
  external int wReserved1;
}

final class _CommTimeouts extends Struct {
  @Uint32()
  external int readIntervalTimeout;
  @Uint32()
  external int readTotalTimeoutMultiplier;
  @Uint32()
  external int readTotalTimeoutConstant;
  @Uint32()
  external int writeTotalTimeoutMultiplier;
  @Uint32()
  external int writeTotalTimeoutConstant;
}

// ---------------- Native Serial Enumeration & Transport ----------------

/// Pure-Dart FFI serial port discovery and line-framed reader/writer.
///
/// Uses Windows `kernel32.dll` + `advapi32.dll` on Windows, and POSIX
/// `termios` (`libc`) on Linux/macOS without requiring external DLLs.
final class NativeSerialTransport implements SerialLineTransport {
  /// Creates a [NativeSerialTransport] bound to OS [portName] at [baudRate].
  NativeSerialTransport(this.portName, {this.baudRate = 115200});

  @override
  final String portName;

  /// Serial baud rate (defaults to `115200`).
  final int baudRate;

  final _linesController = StreamController<String>.broadcast();

  var _isOpen = false;
  Isolate? _readerIsolate;
  ReceivePort? _rxPort;
  ReceivePort? _exitPort;
  Completer<void>? _exitCompleter;
  SendPort? _txControlPort;

  @override
  bool get isOpen => _isOpen;

  @override
  Stream<String> get lines => _linesController.stream;

  /// Enumerates physical serial ports currently attached to the host OS.
  static List<SerialPortInfo> listAvailablePorts() {
    if (Platform.isWindows) {
      return _listWindowsPorts();
    }
    return _listPosixPorts();
  }

  @override
  Future<void> open() async {
    if (_isOpen) return;
    if (!Platform.isWindows) {
      throw UnsupportedError(
        'Native POSIX serial reader is only supported on Linux/macOS or '
        'via virtual port in tests.',
      );
    }

    final rxPort = ReceivePort();
    final exitPort = ReceivePort();
    final readyCompleter = Completer<SendPort>();
    final exitCompleter = Completer<void>();

    _rxPort = rxPort;
    _exitPort = exitPort;
    _exitCompleter = exitCompleter;

    rxPort.listen((message) {
      if (message is SendPort) {
        if (!readyCompleter.isCompleted) readyCompleter.complete(message);
      } else if (message is String) {
        if (message.startsWith('ERR:')) {
          final err = StateError(message.substring(4));
          if (!readyCompleter.isCompleted) {
            readyCompleter.completeError(err);
          } else if (!_linesController.isClosed) {
            _linesController.addError(err);
          }
        } else if (message.startsWith('LINE:')) {
          if (!_linesController.isClosed) {
            _linesController.add(message.substring(5));
          }
        }
      }
    });

    exitPort.listen((_) {
      _isOpen = false;
      if (!exitCompleter.isCompleted) exitCompleter.complete();
    });

    _readerIsolate = await Isolate.spawn(_windowsSerialIsolateMain, (
      portName: portName,
      baudRate: baudRate,
      replyTo: rxPort.sendPort,
    ), onExit: exitPort.sendPort);

    _txControlPort = await readyCompleter.future.timeout(
      const Duration(seconds: 5),
      onTimeout: () => throw TimeoutException('Timed out opening $portName'),
    );
    _isOpen = true;
  }

  @override
  Future<void> writeLine(String line) => _sendControlCommand(
    (ackTo) => (line: '$line\n', ackTo: ackTo),
    'Serial write timed out on $portName',
    const Duration(seconds: 5),
  );

  @override
  Future<void> pulseReset() => _sendControlCommand(
    (ackTo) => (cmd: 'RESET', ackTo: ackTo),
    'Serial reset timed out on $portName',
    const Duration(seconds: 3),
  );

  Future<void> _sendControlCommand(
    Object Function(SendPort ackTo) buildMessage,
    String timeoutMessage,
    Duration timeout,
  ) async {
    final control = _txControlPort;
    if (!_isOpen || control == null) {
      throw StateError('Serial port $portName is not open');
    }
    final ack = ReceivePort();
    control.send(buildMessage(ack.sendPort));
    final result = await ack.first.timeout(
      timeout,
      onTimeout: () {
        ack.close();
        throw TimeoutException(timeoutMessage);
      },
    );
    ack.close();
    if (result is String && result.startsWith('ERR:')) {
      throw StateError(result.substring(4));
    }
  }

  @override
  Future<void> close() async {
    _isOpen = false;
    final control = _txControlPort;
    final exitCompleter = _exitCompleter;
    _txControlPort = null;
    _exitCompleter = null;
    if (control != null) {
      control.send('CLOSE');
      if (exitCompleter != null) {
        await exitCompleter.future.timeout(
          const Duration(milliseconds: 300),
          onTimeout: () {},
        );
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 80));
      }
    }
    _readerIsolate?.kill(priority: Isolate.immediate);
    _readerIsolate = null;
    _rxPort?.close();
    _rxPort = null;
    _exitPort?.close();
    _exitPort = null;
  }
}

// ---------------- Windows Registry Port Enumeration ----------------

List<SerialPortInfo> _listWindowsPorts() {
  final advapi32 = DynamicLibrary.open('advapi32.dll');
  final regOpenKeyExW = advapi32
      .lookupFunction<
        Int32 Function(
          IntPtr hKey,
          Pointer<Utf16> lpSubKey,
          Uint32 ulOptions,
          Uint32 samDesired,
          Pointer<IntPtr> phkResult,
        ),
        int Function(
          int hKey,
          Pointer<Utf16> lpSubKey,
          int ulOptions,
          int samDesired,
          Pointer<IntPtr> phkResult,
        )
      >('RegOpenKeyExW');

  final regEnumValueW = advapi32
      .lookupFunction<
        Int32 Function(
          IntPtr hKey,
          Uint32 dwIndex,
          Pointer<Utf16> lpValueName,
          Pointer<Uint32> lpcchValueName,
          Pointer<Uint32> lpReserved,
          Pointer<Uint32> lpType,
          Pointer<Uint8> lpData,
          Pointer<Uint32> lpcbData,
        ),
        int Function(
          int hKey,
          int dwIndex,
          Pointer<Utf16> lpValueName,
          Pointer<Uint32> lpcchValueName,
          Pointer<Uint32> lpReserved,
          Pointer<Uint32> lpType,
          Pointer<Uint8> lpData,
          Pointer<Uint32> lpcbData,
        )
      >('RegEnumValueW');

  final regCloseKey = advapi32
      .lookupFunction<Int32 Function(IntPtr hKey), int Function(int hKey)>(
        'RegCloseKey',
      );

  const hkeyLocalMachine = 0x80000002;
  const keyRead = 0x20019;
  const errorSuccess = 0;
  const errorNoMoreItems = 259;

  final subKey = r'HARDWARE\DEVICEMAP\SERIALCOMM'.toNativeUtf16();
  final phkResult = calloc<IntPtr>();
  final ports = <SerialPortInfo>[];

  try {
    final status = regOpenKeyExW(
      hkeyLocalMachine,
      subKey,
      0,
      keyRead,
      phkResult,
    );
    if (status != errorSuccess) return ports;
    final hKey = phkResult.value;

    final nameBuf = calloc<Uint16>(256).cast<Utf16>();
    final nameLen = calloc<Uint32>();
    final dataType = calloc<Uint32>();
    final dataBuf = calloc<Uint8>(512);
    final dataLen = calloc<Uint32>();

    try {
      var index = 0;
      while (true) {
        nameLen.value = 256;
        dataLen.value = 512;
        final res = regEnumValueW(
          hKey,
          index,
          nameBuf,
          nameLen,
          nullptr,
          dataType,
          dataBuf,
          dataLen,
        );
        if (res == errorNoMoreItems) break;
        if (res == errorSuccess && dataLen.value >= 2) {
          final regName = nameBuf.toDartString(length: nameLen.value);
          final portName = dataBuf.cast<Utf16>().toDartString();
          ports.add(
            SerialPortInfo(
              portName: portName,
              description: _describeWindowsPort(regName, portName),
              registryKey: regName,
            ),
          );
        }
        index++;
      }
    } finally {
      regCloseKey(hKey);
      calloc
        ..free(nameBuf)
        ..free(nameLen)
        ..free(dataType)
        ..free(dataBuf)
        ..free(dataLen);
    }
  } finally {
    calloc
      ..free(subKey)
      ..free(phkResult);
  }

  ports.sort((a, b) {
    final pa = _portPriority(a.registryKey ?? '');
    final pb = _portPriority(b.registryKey ?? '');
    if (pa != pb) return pa.compareTo(pb);
    return a.portName.compareTo(b.portName);
  });
  return ports;
}

String _describeWindowsPort(String regName, String portName) {
  if (regName.contains('USBSER') || regName.contains('VCP')) {
    return 'USB Serial Device ($portName)';
  }
  if (regName.contains('BthModem')) {
    return 'Bluetooth Serial ($portName)';
  }
  if (regName.contains('Serial')) {
    return 'USB-UART Bridge ($portName)';
  }
  return 'Serial Port ($portName)';
}

int _portPriority(String regName) {
  if (regName.contains('BthModem')) return 2;
  if (regName.contains('USBSER') || regName.contains('Serial')) return 0;
  return 1;
}

List<SerialPortInfo> _listPosixPorts() {
  final devDir = Directory('/dev');
  if (!devDir.existsSync()) return const [];
  final out = <SerialPortInfo>[];
  for (final entity in devDir.listSync(followLinks: false)) {
    final name = entity.path.split('/').last;
    if (name.startsWith('ttyUSB') ||
        name.startsWith('ttyACM') ||
        name.startsWith('cu.usb') ||
        name.startsWith('tty.usb')) {
      out.add(SerialPortInfo(portName: entity.path, description: name));
    }
  }
  out.sort((a, b) => a.portName.compareTo(b.portName));
  return out;
}

// ---------------- Windows Serial I/O Isolate ----------------

void _windowsSerialIsolateMain(
  ({String portName, int baudRate, SendPort replyTo}) args,
) {
  final kernel32 = DynamicLibrary.open('kernel32.dll');

  final createFileW = kernel32
      .lookupFunction<
        IntPtr Function(
          Pointer<Utf16> lpFileName,
          Uint32 dwDesiredAccess,
          Uint32 dwShareMode,
          Pointer<Void> lpSecurityAttributes,
          Uint32 dwCreationDisposition,
          Uint32 dwFlagsAndAttributes,
          IntPtr hTemplateFile,
        ),
        int Function(
          Pointer<Utf16> lpFileName,
          int dwDesiredAccess,
          int dwShareMode,
          Pointer<Void> lpSecurityAttributes,
          int dwCreationDisposition,
          int dwFlagsAndAttributes,
          int hTemplateFile,
        )
      >('CreateFileW');

  final closeHandle = kernel32
      .lookupFunction<
        Int32 Function(IntPtr hObject),
        int Function(int hObject)
      >('CloseHandle');

  final getCommState = kernel32
      .lookupFunction<
        Int32 Function(IntPtr hFile, Pointer<_Dcb> lpDCB),
        int Function(int hFile, Pointer<_Dcb> lpDCB)
      >('GetCommState');

  final setCommState = kernel32
      .lookupFunction<
        Int32 Function(IntPtr hFile, Pointer<_Dcb> lpDCB),
        int Function(int hFile, Pointer<_Dcb> lpDCB)
      >('SetCommState');

  final setCommTimeouts = kernel32
      .lookupFunction<
        Int32 Function(IntPtr hFile, Pointer<_CommTimeouts> lpCommTimeouts),
        int Function(int hFile, Pointer<_CommTimeouts> lpCommTimeouts)
      >('SetCommTimeouts');

  final purgeComm = kernel32
      .lookupFunction<
        Int32 Function(IntPtr hFile, Uint32 dwFlags),
        int Function(int hFile, int dwFlags)
      >('PurgeComm');

  final readFile = kernel32
      .lookupFunction<
        Int32 Function(
          IntPtr hFile,
          Pointer<Uint8> lpBuffer,
          Uint32 nNumberOfBytesToRead,
          Pointer<Uint32> lpNumberOfBytesRead,
          Pointer<Void> lpOverlapped,
        ),
        int Function(
          int hFile,
          Pointer<Uint8> lpBuffer,
          int nNumberOfBytesToRead,
          Pointer<Uint32> lpNumberOfBytesRead,
          Pointer<Void> lpOverlapped,
        )
      >('ReadFile');

  final writeFile = kernel32
      .lookupFunction<
        Int32 Function(
          IntPtr hFile,
          Pointer<Uint8> lpBuffer,
          Uint32 nNumberOfBytesToWrite,
          Pointer<Uint32> lpNumberOfBytesWritten,
          Pointer<Void> lpOverlapped,
        ),
        int Function(
          int hFile,
          Pointer<Uint8> lpBuffer,
          int nNumberOfBytesToWrite,
          Pointer<Uint32> lpNumberOfBytesWritten,
          Pointer<Void> lpOverlapped,
        )
      >('WriteFile');

  final getLastError = kernel32
      .lookupFunction<Uint32 Function(), int Function()>('GetLastError');

  final escapeCommFunction = kernel32
      .lookupFunction<
        Int32 Function(IntPtr hFile, Uint32 dwFunc),
        int Function(int hFile, int dwFunc)
      >('EscapeCommFunction');

  const genericRead = 0x80000000;
  const genericWrite = 0x40000000;
  const openExisting = 3;
  const invalidHandleValue = -1;
  const purgeAll = 0x000F;
  const setRts = 3;
  const setDtr = 5;
  const clrDtr = 6;

  final winPath = args.portName.startsWith(r'\\.\')
      ? args.portName
      : '\\\\.\\${args.portName}';
  final pathPtr = winPath.toNativeUtf16();
  final handle = createFileW(
    pathPtr,
    genericRead | genericWrite,
    0,
    nullptr,
    openExisting,
    0,
    0,
  );
  calloc.free(pathPtr);

  if (handle == invalidHandleValue || handle == 0) {
    args.replyTo.send(
      'ERR:Failed to open ${args.portName} (Win32 error ${getLastError()})',
    );
    return;
  }

  final dcb = calloc<_Dcb>();
  final timeouts = calloc<_CommTimeouts>();
  final readBuf = calloc<Uint8>(4096);
  final bytesRead = calloc<Uint32>();
  final bytesWritten = calloc<Uint32>();

  try {
    dcb.ref.dcbLength = sizeOf<_Dcb>();
    if (getCommState(handle, dcb) == 0) {
      args.replyTo.send(
        'ERR:GetCommState failed on ${args.portName} (${getLastError()})',
      );
      return;
    }

    dcb.ref
      ..baudRate = args.baudRate
      ..byteSize = 8
      ..parity = 0
      ..stopBits = 0
      // Enable fBinary (bit 0) and assert DTR/RTS (0x1010 -> LOW/LOW on CH340)
      // so both auto-reset transistors remain off and ESP32-S3 runs normally.
      ..flags = (dcb.ref.flags & ~0x337C) | 0x1011;

    if (setCommState(handle, dcb) == 0) {
      args.replyTo.send(
        'ERR:SetCommState failed on ${args.portName} (${getLastError()})',
      );
      return;
    }

    escapeCommFunction(handle, setDtr);
    escapeCommFunction(handle, setRts);

    timeouts.ref
      ..readIntervalTimeout = 10
      ..readTotalTimeoutMultiplier = 0
      ..readTotalTimeoutConstant = 25
      ..writeTotalTimeoutMultiplier = 0
      ..writeTotalTimeoutConstant = 2000;

    setCommTimeouts(handle, timeouts);
    purgeComm(handle, purgeAll);

    final cmdPort = ReceivePort();
    args.replyTo.send(cmdPort.sendPort);

    var running = true;
    cmdPort.listen((msg) {
      if (msg == 'CLOSE') {
        running = false;
        cmdPort.close();
      } else if (msg is ({String cmd, SendPort ackTo}) && msg.cmd == 'RESET') {
        // Pull EN=LOW while holding GPIO0=HIGH so ESP32-S3 exits any glitched
        // ROM download state cleanly into SPI flash boot.
        escapeCommFunction(handle, clrDtr);
        escapeCommFunction(handle, setRts);
        unawaited(
          Future<void>.delayed(const Duration(milliseconds: 100), () {
            if (!running) {
              msg.ackTo.send('ERR:Serial port closed during reset');
              return;
            }
            escapeCommFunction(handle, setDtr);
            escapeCommFunction(handle, setRts);
            msg.ackTo.send('OK');
          }),
        );
      } else if (msg is ({String line, SendPort ackTo})) {
        final encoded = utf8.encode(msg.line);
        final writeBuf = calloc<Uint8>(encoded.length);
        try {
          writeBuf.asTypedList(encoded.length).setAll(0, encoded);
          final ok = writeFile(
            handle,
            writeBuf,
            encoded.length,
            bytesWritten,
            nullptr,
          );
          if (ok == 0 || bytesWritten.value != encoded.length) {
            msg.ackTo.send(
              'ERR:Write failed on ${args.portName} (${getLastError()})',
            );
          } else {
            msg.ackTo.send('OK');
          }
        } finally {
          calloc.free(writeBuf);
        }
      }
    });

    final lineBuffer = BytesBuilder(copy: false);

    Future<void> poll() async {
      while (running) {
        final ok = readFile(handle, readBuf, 4096, bytesRead, nullptr);
        if (ok == 0) {
          args.replyTo.send(
            'ERR:Serial read error on ${args.portName} (${getLastError()})',
          );
          running = false;
          break;
        }
        final count = bytesRead.value;
        if (count > 0) {
          final slice = readBuf.asTypedList(count);
          for (var i = 0; i < slice.length; i++) {
            final b = slice[i];
            if (b == 0x0D) continue; // ignore \r
            if (b == 0x0A) {
              final line = utf8.decode(
                lineBuffer.takeBytes(),
                allowMalformed: true,
              );
              if (line.isNotEmpty) {
                args.replyTo.send('LINE:$line');
              }
            } else {
              lineBuffer.addByte(b);
            }
          }
        }
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      cmdPort.close();
      closeHandle(handle);
      calloc
        ..free(dcb)
        ..free(timeouts)
        ..free(readBuf)
        ..free(bytesRead)
        ..free(bytesWritten);
    }

    unawaited(poll());
  } on Object catch (e) {
    closeHandle(handle);
    calloc
      ..free(dcb)
      ..free(timeouts)
      ..free(readBuf)
      ..free(bytesRead)
      ..free(bytesWritten);
    args.replyTo.send('ERR:$e');
  }
}
