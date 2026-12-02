import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/bluetooth_provider.dart';
import '../providers/theme_provider.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final bluetoothProvider = context.watch<BluetoothProvider>();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SwitchListTile(
          title: const Text('Dark Mode'),
          value: themeProvider.isDark,
          onChanged: (_) => themeProvider.toggleTheme(),
        ),
        ListTile(
          leading: const Icon(Icons.bluetooth),
          title: const Text('Bluetooth Status'),
          subtitle: Text(
            bluetoothProvider.isConnected ? 'Connected' : 'Disconnected',
          ),
        ),
      ],
    );
  }
}