import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../services/local_storage_service.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider(this._storage);

  final LocalStorageService _storage;
  UserProfile _profile = UserProfile.initial();

  UserProfile get profile => _profile;

  void loadProfile() {
    final map = _storage.getMap('user_profile');
    if (map != null) {
      _profile = UserProfile.fromMap(map);
      notifyListeners();
    }
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    required String deviceId,
    required String members,
  }) async {
    _profile = _profile.copyWith(
      name: name,
      primaryPhone: phone,
      deviceId: deviceId,
      members: members,
      lastUpdated: DateTime.now(),
    );

    await _storage.saveMap('user_profile', _profile.toMap());
    notifyListeners();
  }

  Future<void> updateLocation(String location) async {
    _profile = _profile.copyWith(
      lastKnownLocation: location,
      lastUpdated: DateTime.now(),
    );

    await _storage.saveMap('user_profile', _profile.toMap());
    notifyListeners();
  }
}