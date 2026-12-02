import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/bluetooth_provider.dart';
import 'providers/message_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/sos_provider.dart';
import 'providers/theme_provider.dart';
import 'services/local_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = LocalStorageService();
  await storage.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(storage)..loadTheme(),
        ),
        ChangeNotifierProvider(
          create: (_) => ProfileProvider(storage)..loadProfile(),
        ),
        ChangeNotifierProvider(
          create: (_) => MessageProvider(storage)..loadMessages(),
        ),
        ChangeNotifierProvider(
          create: (_) => SosProvider(storage)..loadHistory(),
        ),
        ChangeNotifierProvider(
          create: (_) => BluetoothProvider(storage),
        ),
      ],
      child: const RescueMeshApp(),
    ),
  );
}