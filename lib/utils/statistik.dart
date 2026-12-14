import '../models/film.dart';

// Fungsi murni untuk menghitung statistik dari daftar film.
double hitungRataRating(List<Film> films) {
  if (films.isEmpty) return 0.0;
  final total = films.fold<double>(0, (sum, film) => sum + film.rating);
  return double.parse((total / films.length).toStringAsFixed(2));
}

String genreTerbanyak(List<Film> films) {
  if (films.isEmpty) return 'Belum ada';
  final jumlah = <String, int>{};
  for (final film in films) {
    jumlah[film.genre] = (jumlah[film.genre] ?? 0) + 1;
  }
  return jumlah.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
}

List<Film> filterFavorit(List<Film> films, double minRating) {
  return films.where((film) => film.rating >= minRating).toList()
    ..sort((a, b) => b.rating.compareTo(a.rating));
}
