import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/utils/date_time_formatter.dart';
import '../providers/profile_provider.dart';
import '../services/location_service.dart';
import '../widgets/profile_info_tile.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _refreshLocation(BuildContext context) async {
    final locationService = LocationService();

    try {
      final position = await locationService.getCurrentLocation();
      final location = '${position.latitude}, ${position.longitude}';

      await context.read<ProfileProvider>().updateLocation(location);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location updated successfully'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update location: $e'),
          ),
        );
      }
    }
  }

  void _showEditDialog(BuildContext context) {
    final profile = context.read<ProfileProvider>().profile;

    final nameController = TextEditingController(text: profile.name);
    final phoneController = TextEditingController(text: profile.primaryPhone);
    final deviceController = TextEditingController(text: profile.deviceId);
    final membersController = TextEditingController(text: profile.members);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profile'),
        content: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone'),
                ),
                TextField(
                  controller: deviceController,
                  decoration: const InputDecoration(labelText: 'Device ID'),
                ),
                TextField(
                  controller: membersController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Number of Members',
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await context.read<ProfileProvider>().updateProfile(
                    name: nameController.text.trim(),
                    phone: phoneController.text.trim(),
                    deviceId: deviceController.text.trim(),
                    members: membersController.text.trim().isEmpty
                        ? '1'
                        : membersController.text.trim(),
                  );

              if (context.mounted) {
                Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>().profile;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 50,
              child: Icon(Icons.person, size: 50),
            ),
            const SizedBox(height: 16),
            Text(
              profile.name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _showEditDialog(context),
              icon: const Icon(Icons.edit),
              label: const Text('Edit Profile'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _refreshLocation(context),
              icon: const Icon(Icons.my_location),
              label: const Text('Refresh Location'),
            ),
            const Divider(height: 32),
            ProfileInfoTile(
              icon: Icons.phone,
              label: 'Primary Phone',
              value: profile.primaryPhone,
            ),
            ProfileInfoTile(
              icon: Icons.developer_board,
              label: 'Device ID',
              value: profile.deviceId,
            ),
            ProfileInfoTile(
              icon: Icons.groups,
              label: 'Number of Members',
              value: profile.members,
            ),
            ProfileInfoTile(
              icon: Icons.location_on,
              label: 'Last GPS Point',
              value: profile.lastKnownLocation,
            ),
            ProfileInfoTile(
              icon: Icons.access_time,
              label: 'Last Sync',
              value: DateTimeFormatter.format(profile.lastUpdated),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}