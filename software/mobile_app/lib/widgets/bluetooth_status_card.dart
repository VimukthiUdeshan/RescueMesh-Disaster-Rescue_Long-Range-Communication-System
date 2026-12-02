import 'package:flutter/material.dart';

class BluetoothStatusCard extends StatelessWidget {
  final bool connected;
  final bool isConnecting;
  final String? deviceName;
  final VoidCallback onDisconnect;
  final VoidCallback onSelectDevice;

  const BluetoothStatusCard({
    super.key,
    required this.connected,
    required this.isConnecting,
    required this.deviceName,
    required this.onDisconnect,
    required this.onSelectDevice,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(
          connected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
          color: connected ? Colors.green : Colors.red,
        ),
        title: Text(
          connected ? 'Connected' : 'Device Disconnected',
        ),
        subtitle: isConnecting
            ? const Text('Connecting...')
            : deviceName != null
                ? Text(deviceName!)
                : null,
        trailing: connected
            ? ElevatedButton(
                onPressed: onDisconnect,
                child: const Text('Off'),
              )
            : ElevatedButton(
                onPressed: onSelectDevice,
                child: const Text('Paired Devices'),
              ),
      ),
    );
  }
}