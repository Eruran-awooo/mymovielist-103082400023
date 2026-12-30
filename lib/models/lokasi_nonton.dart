class LokasiNonton {
  final int? id;
  final String filmId;
  final String address;
  final double latitude;
  final double longitude;

  LokasiNonton({
    this.id,
    required this.filmId,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  // Mengubah objek lokasi menjadi Map untuk SQLite.
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'filmId': filmId,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  // Mengubah data SQLite menjadi objek lokasi.
  factory LokasiNonton.fromMap(Map<String, Object?> map) {
    return LokasiNonton(
      id: map['id'] as int?,
      filmId: map['filmId'] as String,
      address: map['address'] as String,
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
    );
  }
}
