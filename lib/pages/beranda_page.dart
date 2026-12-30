import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/film_controller.dart';
import '../utils/statistik.dart';
import '../widgets/kartu_film.dart';
import 'film_detail_page.dart';
import 'rekomendasi_page.dart';
import 'lokasi_page.dart';

// Statistik dan tiga film terakhir mengikuti RxList.
class BerandaPage extends StatelessWidget {
  const BerandaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FilmController>();
    return Scaffold(
      appBar: AppBar(title: const Text('MyMovieList')),
      body: Obx(() {
        final films = c.daftarFilm.toList();
        final terbaru = films.reversed.take(3).toList();
        return ListView(children: [
          Stack(children: [
            Container(
              height: 130,
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                  gradient: LinearGradient(
                colors: [Colors.indigo, Colors.blue],
              )),
              child: const Text('Katalog Film Pribadi',
                  style: TextStyle(
                      fontSize: 21,
                      color: Colors.white,
                      fontWeight: FontWeight.bold)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 80, 12, 6),
              child: Card(
                  child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
                child: Row(children: [
                  metrik('Total Film', '${films.length}'),
                  metrik('Rata Rating',
                      hitungRataRating(films).toStringAsFixed(2)),
                  metrik('Genre Top', genreTerbanyak(films)),
                ]),
              )),
            ),
          ]),
          ListTile(
            leading: const Icon(Icons.thumb_up_outlined),
            title: const Text('Rekomendasi Film'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Get.to(() => const RekomendasiPage()),
          ),
          ListTile(
            leading: const Icon(Icons.map_outlined),
            title: const Text('Lokasi Menonton'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Get.to(() => const LokasiPage()),
          ),
          const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Film Terbaru',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
          if (terbaru.isEmpty)
            const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: Text('Belum ada film.')))
          else
            SizedBox(
                height: 192,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  scrollDirection: Axis.horizontal,
                  itemCount: terbaru.length,
                  itemBuilder: (_, index) => KartuFilm(
                    film: terbaru[index],
                    horizontal: true,
                    onTap: () =>
                        Get.to(() => FilmDetailPage(id: terbaru[index].id)),
                  ),
                )),
        ]);
      }),
    );
  }

  Widget metrik(String label, String nilai) => Expanded(
          child: Column(children: [
        Text(nilai,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        const SizedBox(height: 4),
        Text(label,
            textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
      ]));
}
