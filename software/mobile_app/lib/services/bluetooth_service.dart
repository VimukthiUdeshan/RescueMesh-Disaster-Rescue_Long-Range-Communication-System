import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';

class BluetoothService {
  BluetoothConnection? _connection;
  StreamSubscription<BluetoothDiscoveryResult>? _subscription;

  final StreamController<String> _incomingController =
      StreamController<String>.broadcast();

  String _receiveBuffer = '';

  bool get isConnected => _connection?.isConnected ?? false;
  Stream<String> get incomingMessages => _incomingController.stream;

  Future<void> enableBluetooth() async {
    final enabled = await FlutterBluetoothSerial.instance.isEnabled;
    if (enabled != true) {
      await FlutterBluetoothSerial.instance.requestEnable();
    }
  }

  Future<void> openBluetoothSettings() async {
    await FlutterBluetoothSerial.instance.openSettings();
  }

  Future<List<BluetoothDevice>> getPairedDevices() async {
    return FlutterBluetoothSerial.instance.getBondedDevices();
  }

  Future<List<BluetoothDevice>> discoverDevices() async {
    final devices = <BluetoothDevice>[];
    final completer = Completer<List<BluetoothDevice>>();

    _subscription?.cancel();
    _subscription = FlutterBluetoothSerial.instance.startDiscovery().listen(
      (result) {
        final alreadyExists =
            devices.any((d) => d.address == result.device.address);
        if (!alreadyExists) {
          devices.add(result.device);
        }
      },
      onDone: () {
        completer.complete(devices);
      },
      onError: (e) {
        completer.completeError(e);
      },
    );

    return completer.future;
  }

  Future<bool> connect(String address) async {
    try {
      _connection = await BluetoothConnection.toAddress(address);

      _connection?.input?.listen((data) {
        final chunk = String.fromCharCodes(data);
        debugPrint('[ESP32 -> APP RAW] $chunk');

        _receiveBuffer += chunk;

        while (_receiveBuffer.contains('\n')) {
          final index = _receiveBuffer.indexOf('\n');
          final line = _receiveBuffer.substring(0, index).trim();
          _receiveBuffer = _receiveBuffer.substring(index + 1);

          if (line.isNotEmpty) {
            debugPrint('[ESP32 -> APP LINE] $line');
            _incomingController.add(line);
          }
        }
      }).onDone(() {
        disconnect();
      });

      return true;
    } catch (_) {
      disconnect();
      return false;
    }
  }

  Future<void> send(String message) async {
    if (!isConnected) {
      throw Exception('Bluetooth not connected');
    }

    _connection!.output.add(Uint8List.fromList(message.codeUnits));
    await _connection!.output.allSent;
  }

  void disconnect() {
    try {
      _connection?.dispose();
    } catch (_) {}
    _connection = null;
    _receiveBuffer = '';
  }

  void dispose() {
    _subscription?.cancel();
    _incomingController.close();
    disconnect();
  }
}