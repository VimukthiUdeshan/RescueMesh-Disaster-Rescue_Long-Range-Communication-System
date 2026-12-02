import 'dart:async';

import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../models/sos_record.dart';
import '../services/local_storage_service.dart';

class SosProvider extends ChangeNotifier {
  SosProvider(this._storage);

  final LocalStorageService _storage;
  final List<SosRecord> _history = [];
  bool _isLocked = false;
  Timer? _timer;

  List<SosRecord> get history => List.unmodifiable(_history.reversed);
  bool get isLocked => _isLocked;

  void loadHistory() {
    final items = _storage.getList('sos_history');

    _history
      ..clear()
      ..addAll(items.map(SosRecord.fromMap));

    notifyListeners();
  }

  Future<void> addRecord(SosRecord record) async {
    _history.add(record);
    await _storage.saveList(
      'sos_history',
      _history.map((e) => e.toMap()).toList(),
    );
    notifyListeners();
  }

  void startCooldown() {
    _isLocked = true;
    notifyListeners();

    _timer?.cancel();
    _timer = Timer(
      const Duration(seconds: AppConstants.sosCooldownSeconds),
      () {
        _isLocked = false;
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}