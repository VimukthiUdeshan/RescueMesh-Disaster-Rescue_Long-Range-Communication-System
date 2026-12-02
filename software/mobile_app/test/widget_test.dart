// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

//import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:rescue_mesh/app.dart';
import 'package:rescue_mesh/providers/bluetooth_provider.dart';
import 'package:rescue_mesh/providers/message_provider.dart';
import 'package:rescue_mesh/providers/profile_provider.dart';
import 'package:rescue_mesh/providers/sos_provider.dart';
import 'package:rescue_mesh/providers/theme_provider.dart';
import 'package:rescue_mesh/services/local_storage_service.dart';

void main() {
  testWidgets('App loads', (tester) async {
    final storage = LocalStorageService();
    await storage.init();

    await tester.pumpWidget(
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

    expect(find.text('Rescue Mesh'), findsOneWidget);
  });
}