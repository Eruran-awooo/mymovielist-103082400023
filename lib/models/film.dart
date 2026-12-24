// Model untuk menyimpan satu film.
class Film {
  String id;
  String judul;
  String genre;
  double rating;
  DateTime tglTonton;
  String catatan;
  String? posterPath;

  Film({
    required this.id,
    required this.judul,
    required this.genre,
    required this.rating,
    required this.tglTonton,
    required this.catatan,
    this.posterPath,
  });

  // Mengubah objek Film menjadi Map untuk SQLite.
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'judul': judul,
      'genre': genre,
      'rating': rating,
      'tglTonton': tglTonton.toIso8601String(),
      'catatan': catatan,
      'posterPath': posterPath,
    };
  }

  // Mengubah data dari SQLite menjadi objek Film.
  factory Film.fromMap(Map<String, Object?> map) {
    return Film(
      id: map['id'] as String,
      judul: map['judul'] as String,
      genre: map['genre'] as String,
      rating: (map['rating'] as num).toDouble(),
      tglTonton: DateTime.parse(map['tglTonton'] as String),
      catatan: map['catatan'] as String,
      posterPath: map['posterPath'] as String?,
    );
  }
}

const daftarGenre = ['Action', 'Drama', 'Comedy', 'Horror', 'Sci-Fi'];
