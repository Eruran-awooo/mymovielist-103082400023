import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../utils/navigasi.dart';
import '../controllers/film_controller.dart';
import '../models/film.dart';
import '../widgets/chip_filter.dart';
import '../widgets/form_film.dart';
import '../widgets/kartu_film.dart';
import 'film_detail_page.dart';
import 'film_edit_page.dart';

// Daftar film dengan gestur detail, edit, dan hapus.
class FilmListPage extends StatelessWidget {
  const FilmListPage({super.key});

  void bukaForm() {
    final c = Get.find<FilmController>();
    bool menyimpan = false;

    Get.dialog<void>(
      AlertDialog(
        title: const Text('Tambah Film'),
        content: SingleChildScrollView(
          child: FormFilm(
            onSimpan: (film) async {
              if (menyimpan) return;

              menyimpan = true;
              final berhasil = await c.tambahFilm(film);
              menyimpan = false;

              if (berhasil) {
                if (Get.isDialogOpen == true) {
                  await kembali();
                }

                Get.snackbar(
                  'Berhasil',
                  'Film berhasil ditambahkan.',
                  backgroundColor: Colors.green.shade100,
                );
              } else {
                Get.snackbar(
                  'Gagal',
                  'Film gagal disimpan ke database.',
                  backgroundColor: Colors.red.shade100,
                );
              }
            },
          ),
        ),
      ),
    );
  }

  Future<void> bukaEditFilm(BuildContext context, Film film) async {
    final c = Get.find<FilmController>();
    bool menyimpan = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Edit Film',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FormFilm(
                    film: film,
                    onSimpan: (hasil) async {
                      if (menyimpan) return;

                      menyimpan = true;
                      final berhasil = await c.updateFilm(hasil);
                      menyimpan = false;

                      if (!sheetContext.mounted) return;

                      if (berhasil) {
                        Navigator.pop(sheetContext);

                        Get.snackbar(
                          'Diperbarui',
                          'Film berhasil diperbarui.',
                          backgroundColor: Colors.blue.shade100,
                        );
                      } else {
                        Get.snackbar(
                          'Gagal',
                          'Film gagal diperbarui.',
                          backgroundColor: Colors.red.shade100,
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> konfirmasiHapus(Film film) async {
    final c = Get.find<FilmController>();

    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: Text('Hapus film ${film.judul}?'),
        content: const Text(
          'Data film yang dihapus tidak dapat dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => kembali(hasil: false),
            child: const Text('BATAL'),
          ),
          FilledButton(
            onPressed: () => kembali(hasil: true),
            child: const Text('HAPUS'),
          ),
        ],
      ),
    );

    if (ok == true) {
      final berhasil = await c.hapusFilm(film.id);

      if (berhasil) {
        Get.snackbar(
          'Dihapus',
          'Film berhasil dihapus.',
          backgroundColor: Colors.orange.shade100,
        );
      } else {
        Get.snackbar(
          'Gagal',
          'Film gagal dihapus dari database.',
          backgroundColor: Colors.red.shade100,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FilmController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Film')),
      body: Column(children: [
        const ChipFilter(),
        const Padding(
            padding: EdgeInsets.all(8),
            child: Text('Tap: detail • tahan: edit • tap dua kali: hapus',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 12))),
        Expanded(child: Obx(() {
          final films = c.filmTerfilter;
          if (films.isEmpty)
            return const Center(child: Text('Tidak ada film.'));
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 80),
            itemCount: films.length,
            itemBuilder: (_, index) {
              final film = films[index];
              return KartuFilm(
                film: film,
                onTap: () => Get.to(
                  () => FilmDetailPage(id: film.id),
                ),
                onLongPress: () => Get.to(
                  () => FilmEditPage(film: film),
                ),
                onDoubleTap: () => konfirmasiHapus(film),
                onEdit: () => bukaEditFilm(context, film),
              );
            },
          );
        })),
      ]),
      floatingActionButton: Builder(
          builder: (context) => FloatingActionButton(
                heroTag: 'tambahFilm',
                onPressed: () {
                  final messenger = ScaffoldMessenger.of(context);
                  messenger.hideCurrentSnackBar();
                  messenger.showSnackBar(SnackBar(
                    content: const Text('Mau tambah film?'),
                    action:
                        SnackBarAction(label: 'TAMBAH', onPressed: bukaForm),
                  ));
                },
                child: const Icon(Icons.add),
              )),
    );
  }
}
