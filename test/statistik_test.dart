import 'package:flutter_test/flutter_test.dart';
import 'package:mymovielist/models/film.dart';
import 'package:mymovielist/utils/statistik.dart';

// Uji kondisi kosong, pembulatan, genre, dan urutan favorit.
Film contoh(String id, String genre, double rating) => Film(
      id: id,
      judul: 'Film $id',
      genre: genre,
      rating: rating,
      tglTonton: DateTime(2026, 1, 1),
      catatan: '',
    );

void main() {
  final films = [
    contoh('1', 'Action', 8),
    contoh('2', 'Drama', 9),
    contoh('3', 'Action', 7.5)
  ];

  test('Rata-rata list kosong adalah 0.0', () {
    expect(hitungRataRating([]), 0.0);
  });
  test('Rata-rata dibulatkan dua desimal', () {
    expect(hitungRataRating(films), 8.17);
  });
  test('Genre list kosong adalah Belum ada', () {
    expect(genreTerbanyak([]), 'Belum ada');
  });
  test('Genre terbanyak adalah Action', () {
    expect(genreTerbanyak(films), 'Action');
  });
  test('Favorit memenuhi ambang dan diurutkan descending', () {
    expect(filterFavorit(films, 8).map((f) => f.rating).toList(), [9.0, 8.0]);
  });
  test('Filter favorit tidak mengubah list asli', () {
    filterFavorit(films, 0);
    expect(films.map((f) => f.id).toList(), ['1', '2', '3']);
  });
  test('Favorit kosong jika tidak ada yang memenuhi ambang', () {
    expect(filterFavorit(films, 10), isEmpty);
  });
}
