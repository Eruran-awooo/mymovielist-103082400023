import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../utils/navigasi.dart';
import '../controllers/film_controller.dart';
import '../models/film.dart';
import '../widgets/form_film.dart';

// Form edit menerima data lama agar input terisi otomatis.
class FilmEditPage extends StatelessWidget {
  const FilmEditPage({super.key, required this.film});
  final Film film;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FilmController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Film')),
      body: Obx(() {
        final data = c.cariFilm(film.id);
        if (data == null)
          return const Center(child: Text('Film tidak ditemukan.'));
        return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: FormFilm(
                film: data,
                onSimpan: (hasil) async {
                  c.updateFilm(hasil);
                  await kembali();
                  Get.snackbar('Diperbarui', 'Film berhasil diperbarui.',
                      backgroundColor: Colors.blue.shade100);
                }));
      }),
    );
  }
}
