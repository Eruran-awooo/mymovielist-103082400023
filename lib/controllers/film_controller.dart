import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../helpers/database_helper.dart';
import '../models/film.dart';

class FilmController extends GetxController {
  final DatabaseHelper _db = DatabaseHelper();

  final daftarFilm = <Film>[].obs;
  final filterGenre = ''.obs;
  final memuat = false.obs;
  final gagalMuat = false.obs;

  // Mengambil data ketika controller pertama kali dijalankan.
  @override
  void onInit() {
    super.onInit();
    muatFilm();
  }

  // Membaca seluruh data dari SQLite.
  Future<void> muatFilm() async {
    if (memuat.value) return;

    try {
      memuat.value = true;
      gagalMuat.value = false;

      final data = await _db.readItem();
      daftarFilm.assignAll(data);
    } catch (e) {
      gagalMuat.value = true;
      debugPrint('Gagal memuat film: $e');
    } finally {
      memuat.value = false;
    }
  }

  // Filter berdasarkan genre.
  List<Film> get filmTerfilter => filterGenre.value.isEmpty
      ? daftarFilm.toList()
      : daftarFilm.where((film) => film.genre == filterGenre.value).toList();

  // Mencari film berdasarkan ID.
  Film? cariFilm(String id) {
    final index = daftarFilm.indexWhere((film) => film.id == id);
    return index == -1 ? null : daftarFilm[index];
  }

  // Menambahkan film.
  Future<bool> tambahFilm(Film film) async {
    try {
      await _db.addItem(film);
      daftarFilm.add(film);
      return true;
    } catch (e) {
      debugPrint('Gagal menambahkan film: $e');
      return false;
    }
  }

  // Memperbarui film.
  Future<bool> updateFilm(Film film) async {
    try {
      await _db.updateItem(film);

      final index = daftarFilm.indexWhere(
        (item) => item.id == film.id,
      );

      if (index != -1) {
        daftarFilm[index] = film;
      }

      return true;
    } catch (e) {
      debugPrint('Gagal memperbarui film: $e');
      return false;
    }
  }

  // Menghapus film.
  Future<bool> hapusFilm(String id) async {
    try {
      await _db.deleteItem(id);
      daftarFilm.removeWhere((film) => film.id == id);
      return true;
    } catch (e) {
      debugPrint('Gagal menghapus film: $e');
      return false;
    }
  }

  // Memperbarui lokasi file poster.
  Future<bool> setPosterPath(String id, String path) async {
    final film = cariFilm(id);

    if (film == null) return false;

    final data = Film.fromMap(film.toMap());
    data.posterPath = path;

    return updateFilm(data);
  }

  // Mengganti filter genre.
  void gantiFilter(String genre) {
    filterGenre.value = genre;
  }
}
