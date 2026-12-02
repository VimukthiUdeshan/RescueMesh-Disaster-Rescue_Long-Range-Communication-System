import '../core/constants/app_constants.dart';

class UserProfile {
  final String name;
  final String primaryPhone;
  final String deviceId;
  final String members;
  final String lastKnownLocation;
  final DateTime lastUpdated;

  const UserProfile({
    required this.name,
    required this.primaryPhone,
    required this.deviceId,
    required this.members,
    required this.lastKnownLocation,
    required this.lastUpdated,
  });

  factory UserProfile.initial() {
    return UserProfile(
      name: AppConstants.defaultUserName,
      primaryPhone: AppConstants.defaultPhone,
      deviceId: AppConstants.defaultDeviceId,
      members: '1',
      lastKnownLocation: 'Unknown',
      lastUpdated: DateTime.now(),
    );
  }

  UserProfile copyWith({
    String? name,
    String? primaryPhone,
    String? deviceId,
    String? members,
    String? lastKnownLocation,
    DateTime? lastUpdated,
  }) {
    return UserProfile(
      name: name ?? this.name,
      primaryPhone: primaryPhone ?? this.primaryPhone,
      deviceId: deviceId ?? this.deviceId,
      members: members ?? this.members,
      lastKnownLocation: lastKnownLocation ?? this.lastKnownLocation,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'primaryPhone': primaryPhone,
        'deviceId': deviceId,
        'members': members,
        'lastKnownLocation': lastKnownLocation,
        'lastUpdated': lastUpdated.toIso8601String(),
      };

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      name: map['name'] ?? AppConstants.defaultUserName,
      primaryPhone: map['primaryPhone'] ?? AppConstants.defaultPhone,
      deviceId: map['deviceId'] ?? AppConstants.defaultDeviceId,
      members: map['members'] ?? '1',
      lastKnownLocation: map['lastKnownLocation'] ?? 'Unknown',
      lastUpdated: DateTime.tryParse(map['lastUpdated'] ?? '') ?? DateTime.now(),
    );
  }
}