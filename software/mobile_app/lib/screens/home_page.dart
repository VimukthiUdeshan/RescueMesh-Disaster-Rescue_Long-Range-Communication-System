import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../models/sos_record.dart';
import '../providers/bluetooth_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/sos_provider.dart';
import '../services/location_service.dart';
import '../services/sos_service.dart';
import '../widgets/bluetooth_status_card.dart';
import '../widgets/sos_button.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final LocationService _locationService = LocationService();
  final SosService _sosService = SosService();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_initialized) {
      _initialized = true;
      Future.microtask(() async {
        await _initializeApp();
      });
    }
  }

Future<void> _initializeApp() async {
  final statuses = await [
    Permission.location,
    Permission.bluetooth,
    Permission.bluetoothScan,
    Permission.bluetoothConnect,
  ].request();

  final bluetoothConnectGranted =
      statuses[Permission.bluetoothConnect]?.isGranted ?? false;
  final bluetoothScanGranted =
      statuses[Permission.bluetoothScan]?.isGranted ?? false;
  final locationGranted =
      statuses[Permission.location]?.isGranted ?? false;

  if (!bluetoothConnectGranted || !bluetoothScanGranted) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Bluetooth permissions are required'),
      ),
    );
    return;
  }

  try {
    await context.read<BluetoothProvider>().initialize();

    if (locationGranted) {
      final position = await _locationService.getCurrentLocation();
      final location = '${position.latitude}, ${position.longitude}';

      await context.read<ProfileProvider>().updateLocation(location);
    }
  } catch (e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Initialization failed: $e'),
      ),
    );
  }
}

  Future<void> _openBluetoothSettings() async {
    try {
      await context.read<BluetoothProvider>().openBluetoothSettings();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to open Bluetooth settings: $e')),
      );
    }
  }

  Future<void> _loadPairedDevices() async {
    try {
      await context.read<BluetoothProvider>().loadPairedDevices();
      if (!mounted) return;
      _showPairedDevicesSheet();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load paired devices: $e')),
      );
    }
  }

  void _showPairedDevicesSheet() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        final devices = context.watch<BluetoothProvider>().pairedDevices;

        if (devices.isEmpty) {
          return const SizedBox(
            height: 280,
            child: Center(
              child: Text('No paired devices found'),
            ),
          );
        }

        return SizedBox(
          height: 320,
          child: ListView.builder(
            itemCount: devices.length,
            itemBuilder: (_, index) {
              final device = devices[index];
              final displayName =
                  (device.name != null && device.name!.trim().isNotEmpty)
                      ? device.name!
                      : device.address;

              return ListTile(
                leading: const Icon(Icons.bluetooth),
                title: Text(displayName),
                subtitle: Text(device.address),
                onTap: () async {
                  Navigator.pop(ctx);
                  final ok =
                      await context.read<BluetoothProvider>().connectToDevice(device);

                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ok ? 'Connected successfully' : 'Connection failed',
                      ),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _sendSosText(String messageLabel) async {
  final bluetoothProvider = context.read<BluetoothProvider>();
  final profileProvider = context.read<ProfileProvider>();
  final sosProvider = context.read<SosProvider>();

  if (sosProvider.isLocked) return;

  try {
    final position = await _locationService.getCurrentLocation();
    final location = '${position.latitude}, ${position.longitude}';

    await profileProvider.updateLocation(location);

    final packet = _sosService.buildSosPacket(
      message: messageLabel,
    );

    await bluetoothProvider.send(packet);

    await sosProvider.addRecord(
      SosRecord(
        deviceId: profileProvider.profile.deviceId,
        location: location,
        sentAt: DateTime.now(),
        status: 'Sent via Bluetooth: $messageLabel',
      ),
    );

    sosProvider.startCooldown();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$messageLabel sent successfully'),
      ),
    );
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Failed to send SOS: $e'),
      ),
    );
  }
}

void _showSosTypeDialog() {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Select SOS Type'),
      content: const Text(
        'Choose the type of alert to send from the app.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(ctx);
            _sendSosText('General safety issue reported');
          },
          child: const Text('General'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
          ),
          onPressed: () {
            Navigator.pop(ctx);
            _sendSosText('CRITICAL EMERGENCY SOS');
          },
          child: const Text('Critical'),
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    final bluetoothProvider = context.watch<BluetoothProvider>();
    final sosProvider = context.watch<SosProvider>();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          BluetoothStatusCard(
            connected: bluetoothProvider.isConnected,
            isConnecting: bluetoothProvider.isConnecting,
            deviceName: bluetoothProvider.connectedDeviceName,
            onDisconnect: bluetoothProvider.disconnect,
            onSelectDevice: _loadPairedDevices,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _openBluetoothSettings,
              icon: const Icon(Icons.settings_bluetooth),
              label: const Text('Open Bluetooth Settings'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: bluetoothProvider.isLoadingPaired
                  ? null
                  : _loadPairedDevices,
              icon: const Icon(Icons.devices),
              label: Text(
                bluetoothProvider.isLoadingPaired
                    ? 'Loading Paired Devices...'
                    : 'Load Paired Devices',
              ),
            ),
          ),
          const Spacer(),
          SOSButton(
            sosLocked: sosProvider.isLocked,
            onTap: _showSosTypeDialog,
          ),
          const SizedBox(height: 16),
          Text(
            sosProvider.isLocked ? 'Cooldown active' : 'Press in emergency',
          ),
          const Spacer(),
        ],
      ),
    );
  }
}