import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/sos_provider.dart';
import '../widgets/empty_state.dart';

class SosHistoryPage extends StatelessWidget {
  const SosHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final history = context.watch<SosProvider>().history;

    if (history.isEmpty) {
      return const EmptyState(message: 'No SOS history yet');
    }

    return ListView.builder(
      itemCount: history.length,
      itemBuilder: (_, index) {
        final item = history[index];

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            leading: const Icon(Icons.sos, color: Colors.red),
            title: Text(item.location),
            subtitle: Text(
              '${item.status}\n${item.sentAt.toString().split('.').first}',
            ),
            isThreeLine: true,
            trailing: Text(item.deviceId),
          ),
        );
      },
    );
  }
}