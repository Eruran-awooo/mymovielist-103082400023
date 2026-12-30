import 'package:flutter/material.dart';
import '../helpers/database_helper.dart';
import '../models/film.dart';
import '../models/lokasi_nonton.dart';
import 'maps_page.dart';

class LokasiPage extends StatefulWidget {
  const LokasiPage({super.key});

  @override
  State<LokasiPage> createState() => _LokasiPageState();
}

class _LokasiPageState extends State<LokasiPage> {
  final DatabaseHelper db = DatabaseHelper();

  List<Film> daftarFilm = [];
  List<LokasiNonton> daftarLokasi = [];

  String? filmId;
  bool memuat = true;
  bool gagalMuat = false;

  @override
  void initState() {
    super.initState();
    muatData();
  }

  // Mengambil data film dan lokasi dari SQLite.
  Future<void> muatData() async {
    setState(() {
      memuat = true;
      gagalMuat = false;
    });

    try {
      final film = await db.readItem();
      final lokasi = await db.bacaLokasi();

      if (!mounted) return;

      setState(() {
        daftarFilm = film;
        daftarLokasi = lokasi;

        if (!film.any((item) => item.id == filmId)) {
          filmId = null;
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        gagalMuat = true;
      });

      debugPrint('Gagal memuat lokasi: $e');
    } finally {
      if (mounted) {
        setState(() {
          memuat = false;
        });
      }
    }
  }

  // Mencari judul film berdasarkan ID.
  String cariJudul(String id) {
    for (final film in daftarFilm) {
      if (film.id == id) {
        return film.judul;
      }
    }

    return 'Film tidak ditemukan';
  }

  // Membuka halaman peta.
  Future<void> bukaPeta() async {
    if (filmId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih film terlebih dahulu.'),
        ),
      );
      return;
    }

    final hasil = await Navigator.push<LokasiNonton>(
      context,
      MaterialPageRoute(
        builder: (context) => MapsPage(
          filmId: filmId!,
          daftarLokasi: daftarLokasi,
        ),
      ),
    );

    if (hasil == null || !mounted) return;

    try {
      // Menyimpan hasil pilihan peta ke SQLite.
      await db.tambahLokasi(hasil);

      if (!mounted) return;

      await muatData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lokasi berhasil disimpan.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan lokasi.'),
        ),
      );

      debugPrint('Gagal menyimpan lokasi: $e');
    }
  }

  Widget isiHalaman() {
    // Kondisi loading.
    if (memuat) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    // Kondisi gagal mengambil data.
    if (gagalMuat) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Gagal memuat data lokasi.'),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: muatData,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }

    // Kondisi belum memiliki film.
    if (daftarFilm.isEmpty) {
      return const Center(
        child: Text('Tambahkan film terlebih dahulu.'),
      );
    }

    return Column(
      children: [
        // Dropdown untuk memilih film.
        Padding(
          padding: const EdgeInsets.all(16),
          child: DropdownButton<String>(
            value: filmId,
            isExpanded: true,
            hint: const Text('Pilih Film'),
            items: daftarFilm.map((film) {
              return DropdownMenuItem<String>(
                value: film.id,
                child: Text(
                  film.judul,
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                filmId = value;
              });
            },
          ),
        ),

        const Divider(),

        // Menampilkan daftar lokasi.
        Expanded(
          child: daftarLokasi.isEmpty
              ? const Center(
                  child: Text('Belum ada lokasi menonton.'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    12,
                    8,
                    12,
                    100,
                  ),
                  itemCount: daftarLokasi.length,
                  itemBuilder: (context, index) {
                    final lokasi = daftarLokasi[index];

                    return Card(
                      child: ListTile(
                        leading: const Icon(
                          Icons.location_on,
                          color: Colors.red,
                        ),
                        title: Text(
                          cariJudul(lokasi.filmId),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 6),
                            Text(lokasi.address),
                            const SizedBox(height: 6),
                            Text(
                              'Latitude: ${lokasi.latitude.toStringAsFixed(6)}',
                            ),
                            Text(
                              'Longitude: ${lokasi.longitude.toStringAsFixed(6)}',
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lokasi Menonton'),
      ),
      body: SafeArea(
        child: isiHalaman(),
      ),
      floatingActionButton: memuat || gagalMuat || daftarFilm.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: bukaPeta,
              icon: const Icon(Icons.add_location_alt),
              label: const Text('Tambah Lokasi'),
            ),
    );
  }
}
