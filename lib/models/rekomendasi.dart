class Rekomendasi {
  final String? id;
  final String judul;
  final String genre;
  final String alasan;

  Rekomendasi({
    this.id,
    required this.judul,
    required this.genre,
    required this.alasan,
  });

  // Mengubah data JSON dari API menjadi objek Rekomendasi.
  factory Rekomendasi.fromJson(Map<String, dynamic> json) {
    return Rekomendasi(
      id: json['id'] as String,
      judul: json['judul'] as String,
      genre: json['genre'] as String,
      alasan: json['alasan'] as String,
    );
  }

  // Mengubah objek Rekomendasi menjadi data untuk dikirim ke API.
  Map<String, dynamic> toJson() {
    return {
      'judul': judul,
      'genre': genre,
      'alasan': alasan,
    };
  }
}
