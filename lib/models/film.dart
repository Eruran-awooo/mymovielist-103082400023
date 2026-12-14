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
}

const daftarGenre = ['Action', 'Drama', 'Comedy', 'Horror', 'Sci-Fi'];
