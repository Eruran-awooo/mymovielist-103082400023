import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../utils/navigasi.dart';
import '../controllers/film_controller.dart';
import '../models/film.dart';
import '../widgets/form_film.dart';

class FilmEditPage extends StatefulWidget {
  const FilmEditPage({super.key, required this.film});

  final Film film;

  @override
  State<FilmEditPage> createState() => _FilmEditPageState();
}

class _FilmEditPageState extends State<FilmEditPage> {
  final c = Get.find<FilmController>();
  bool menyimpan = false;

  Future<void> simpanPerubahan(Film hasil) async {
    if (menyimpan) return;

    menyimpan = true;

    final berhasil = await c.updateFilm(hasil);

    menyimpan = false;

    if (!mounted) return;

    if (berhasil) {
      await kembali();

      Get.snackbar(
        'Diperbarui',
        'Film berhasil diperbarui.',
        backgroundColor: Colors.blue.shade100,
      );
    } else {
      Get.snackbar(
        'Gagal',
        'Film gagal diperbarui di database.',
        backgroundColor: Colors.red.shade100,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Film'),
      ),
      body: Obx(() {
        final data = c.cariFilm(widget.film.id);

        if (data == null) {
          return const Center(
            child: Text('Film tidak ditemukan.'),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: FormFilm(
            film: data,
            onSimpan: simpanPerubahan,
          ),
        );
      }),
    );
  }
}
