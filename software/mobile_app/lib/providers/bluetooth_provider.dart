import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';

import '../models/device_record.dart';
import '../services/bluetooth_service.dart';
import '../services/local_storage_service.dart';

class BluetoothProvider extends ChangeNotifier {
  BluetoothProvider(this._storage);

  final LocalStorageService _storage;
  final BluetoothService _service = BluetoothService();

  List<BluetoothDevice> _pairedDevices = [];
  bool _isConnecting = false;
  bool _isLoadingPaired = false;
  String? _connectedDeviceName;

  List<BluetoothDevice> get pairedDevices => _pairedDevices;
  bool get isConnecting => _isConnecting;
  bool get isLoadingPaired => _isLoadingPaired;
  bool get isConnected => _service.isConnected;
  String? get connectedDeviceName => _connectedDeviceName;
  Stream<String> get incomingMessages => _service.incomingMessages;

  Future<void> initialize() async {
    await _service.enableBluetooth();
  }

  Future<void> openBluetoothSettings() async {
    await _service.openBluetoothSettings();
  }

  Future<void> loadPairedDevices() async {
    _isLoadingPaired = true;
    notifyListeners();

    try {
      _pairedDevices = await _service.getPairedDevices();
    } finally {
      _isLoadingPaired = false;
      notifyListeners();
    }
  }

  Future<bool> connectToDevice(BluetoothDevice device) async {
    _isConnecting = true;
    notifyListeners();

    final success = await _service.connect(device.address);

    if (success) {
      _connectedDeviceName =
          (device.name != null && device.name!.trim().isNotEmpty)
              ? device.name!
              : device.address;

      await _storage.saveMap(
        'last_device',
        DeviceRecord(
          name: _connectedDeviceName!,
          address: device.address,
        ).toMap(),
      );
    }

    _isConnecting = false;
    notifyListeners();
    return success;
  }

  Future<void> send(String message) => _service.send(message);

  void disconnect() {
    _service.disconnect();
    _connectedDeviceName = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }
}