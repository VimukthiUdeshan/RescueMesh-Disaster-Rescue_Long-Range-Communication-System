class SosRecord {
  final String deviceId;
  final String location;
  final DateTime sentAt;
  final String status;

  const SosRecord({
    required this.deviceId,
    required this.location,
    required this.sentAt,
    required this.status,
  });

  Map<String, dynamic> toMap() => {
        'deviceId': deviceId,
        'location': location,
        'sentAt': sentAt.toIso8601String(),
        'status': status,
      };

  factory SosRecord.fromMap(Map<String, dynamic> map) {
    return SosRecord(
      deviceId: map['deviceId'] ?? '',
      location: map['location'] ?? 'Unknown',
      sentAt: DateTime.tryParse(map['sentAt'] ?? '') ?? DateTime.now(),
      status: map['status'] ?? 'Unknown',
    );
  }
}