class DeviceRecord {
  final String name;
  final String address;

  const DeviceRecord({
    required this.name,
    required this.address,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'address': address,
      };

  factory DeviceRecord.fromMap(Map<String, dynamic> map) {
    return DeviceRecord(
      name: map['name'] ?? 'Unknown Device',
      address: map['address'] ?? '',
    );
  }
}