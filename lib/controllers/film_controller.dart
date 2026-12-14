import 'package:get/get.dart';
import '../models/film.dart';

// Sumber data film dan filter yang dapat diamati oleh Obx.
class FilmController extends GetxController {
  final daftarFilm = <Film>[].obs;
  final filterGenre = ''.obs;

  List<Film> get filmTerfilter => filterGenre.value.isEmpty
      ? daftarFilm.toList()
      : daftarFilm.where((film) => film.genre == filterGenre.value).toList();

  Film? cariFilm(String id) {
    final index = daftarFilm.indexWhere((film) => film.id == id);
    return index == -1 ? null : daftarFilm[index];
  }

  void tambahFilm(Film film) => daftarFilm.add(film);

  void updateFilm(Film film) {
    final index = daftarFilm.indexWhere((item) => item.id == film.id);
    if (index != -1) daftarFilm[index] = film;
  }

  void hapusFilm(String id) => daftarFilm.removeWhere((film) => film.id == id);

  void setPosterPath(String id, String path) {
    final film = cariFilm(id);
    if (film == null) return;
    film.posterPath = path;
    // Perubahan atribut objek tidak otomatis memicu RxList.
    daftarFilm.refresh();
  }

  void gantiFilter(String genre) => filterGenre.value = genre;
}
