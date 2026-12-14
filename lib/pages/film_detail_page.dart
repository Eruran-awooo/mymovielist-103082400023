import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/film_controller.dart';
import '../utils/tanggal.dart';
import '../widgets/kartu_film.dart';
import 'kamera_page.dart';

// Detail membaca film dari controller berdasarkan ID, bukan salinan lama.
class FilmDetailPage extends StatelessWidget {
  const FilmDetailPage({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FilmController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Film')),
      body: Obx(() {
        final film = c.cariFilm(id);
        if (film == null)
          return const Center(child: Text('Film tidak ditemukan.'));
        return ListView(padding: const EdgeInsets.all(16), children: [
          SizedBox(
              height: 220,
              child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: PosterFilm(path: film.posterPath))),
          const SizedBox(height: 16),
          Text(film.judul,
              style:
                  const TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
          Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                  label: Text(film.genre),
                  backgroundColor: Colors.indigo.shade100)),
          Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
            ...List.generate(5, (i) {
              final nilai = film.rating / 2 - i;
              return Icon(
                  nilai >= 1
                      ? Icons.star
                      : (nilai >= 0.5 ? Icons.star_half : Icons.star_border),
                  color: Colors.amber.shade800);
            }),
            const SizedBox(width: 8),
            Text('${film.rating.toStringAsFixed(1)}/10'),
          ]),
          const SizedBox(height: 12),
          Text('Tanggal tonton: ${formatTanggal(film.tglTonton)}'),
          const SizedBox(height: 10),
          Card(
              child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Catatan',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text(film.catatan.isEmpty
                          ? 'Tidak ada catatan.'
                          : film.catatan),
                    ],
                  ))),
          const SizedBox(height: 70),
        ]);
      }),
      floatingActionButton: FloatingActionButton(
        heroTag: 'kameraFilm',
        onPressed: () => Get.to(() => KameraFilmPage(id: id)),
        child: const Icon(Icons.camera_alt),
      ),
    );
  }
}
