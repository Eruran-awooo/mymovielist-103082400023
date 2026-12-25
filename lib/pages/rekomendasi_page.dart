import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/http_controller.dart';
import '../models/rekomendasi.dart';

class RekomendasiPage extends StatefulWidget {
  const RekomendasiPage({super.key});

  @override
  State<RekomendasiPage> createState() => _RekomendasiPageState();
}

class _RekomendasiPageState extends State<RekomendasiPage> {
  late final HttpController c;

  @override
  void initState() {
    super.initState();

    // Mengambil data saat halaman dibuka.
    c = Get.put(HttpController());
  }

  // Menampilkan pesan kepada pengguna.
  void beriPesan(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  // Membuka formulir tambah atau edit.
  Future<void> bukaForm([Rekomendasi? item]) async {
    final berhasil = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _FormRekomendasi(c: c, item: item),
    );

    if (!mounted || berhasil != true) return;

    beriPesan(
      item == null ? 'Rekomendasi ditambahkan.' : 'Perubahan disimpan.',
    );
  }

  // Konfirmasi sebelum menghapus data.
  Future<void> konfirmasiHapus(Rekomendasi item) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: const Text('Hapus rekomendasi?'),
        content: Text(
          'Hapus "${item.judul}" dari daftar rekomendasi online?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (!mounted || setuju != true) return;

    final berhasil = await c.hapusRekomendasi(item.id);

    if (!mounted) return;

    beriPesan(
      berhasil ? 'Rekomendasi dihapus.' : c.pesanAksi.value,
    );
  }

  Widget isiHalaman() {
    // Kondisi loading.
    if (c.memuat.value || c.menyimpan.value) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    // Kondisi error.
    if (c.pesanError.value.isNotEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                c.pesanError.value,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: c.muatRekomendasi,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final daftar = c.daftarRekomendasi.toList();

    // Kondisi data kosong.
    if (daftar.isEmpty) {
      return const Center(
        child: Text('Belum ada rekomendasi film.'),
      );
    }

    // Menampilkan seluruh data rekomendasi.
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
      itemCount: daftar.length,
      itemBuilder: (context, index) {
        final item = daftar[index];

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.judul,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  item.genre,
                  style: const TextStyle(color: Colors.indigo),
                ),
                const SizedBox(height: 6),
                Text(item.alasan),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      tooltip: 'Edit',
                      icon: const Icon(
                        Icons.edit,
                        color: Colors.blue,
                      ),
                      onPressed: () => bukaForm(item),
                    ),
                    IconButton(
                      tooltip: 'Hapus',
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                      ),
                      onPressed: () => konfirmasiHapus(item),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final sibuk = c.memuat.value || c.menyimpan.value;

      return Scaffold(
        appBar: AppBar(
          title: const Text('Rekomendasi Film'),
          actions: [
            IconButton(
              tooltip: 'Muat ulang',
              onPressed: sibuk ? null : c.muatRekomendasi,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: SafeArea(
          child: isiHalaman(),
        ),
        floatingActionButton: sibuk || c.pesanError.value.isNotEmpty
            ? null
            : FloatingActionButton.extended(
                onPressed: () => bukaForm(),
                icon: const Icon(Icons.add),
                label: const Text('Tambah'),
              ),
      );
    });
  }
}

// Formulir untuk menambah dan mengedit rekomendasi.
class _FormRekomendasi extends StatefulWidget {
  const _FormRekomendasi({
    required this.c,
    this.item,
  });

  final HttpController c;
  final Rekomendasi? item;

  @override
  State<_FormRekomendasi> createState() => _FormRekomendasiState();
}

class _FormRekomendasiState extends State<_FormRekomendasi> {
  late final judul = TextEditingController(text: widget.item?.judul);

  late final genre = TextEditingController(text: widget.item?.genre);

  late final alasan = TextEditingController(text: widget.item?.alasan);

  String pesan = '';

  @override
  void dispose() {
    judul.dispose();
    genre.dispose();
    alasan.dispose();
    super.dispose();
  }

  // Menyimpan data ke MockAPI.
  Future<void> simpan() async {
    final c = widget.c;

    if (c.menyimpan.value) return;

    final data = Rekomendasi(
      id: widget.item?.id,
      judul: judul.text.trim(),
      genre: genre.text.trim(),
      alasan: alasan.text.trim(),
    );

    // Validasi input.
    if (data.judul.isEmpty || data.genre.isEmpty || data.alasan.isEmpty) {
      setState(() {
        pesan = 'Judul, genre, dan alasan wajib diisi.';
      });
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() => pesan = '');

    final berhasil = widget.item == null
        ? await c.tambahRekomendasi(data)
        : await c.updateRekomendasi(data);

    if (!mounted) return;

    if (berhasil) {
      Navigator.pop(context, true);
    } else {
      setState(() => pesan = c.pesanAksi.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final sibuk = widget.c.menyimpan.value;

      return PopScope(
        canPop: !sibuk,
        child: AlertDialog(
          scrollable: true,
          title: Text(
            widget.item == null ? 'Tambah rekomendasi' : 'Edit rekomendasi',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: judul,
                enabled: !sibuk,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Judul film',
                ),
              ),
              TextField(
                controller: genre,
                enabled: !sibuk,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Genre',
                ),
              ),
              TextField(
                controller: alasan,
                enabled: !sibuk,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Alasan',
                ),
              ),
              if (pesan.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    pesan,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              if (sibuk) const LinearProgressIndicator(),
            ],
          ),
          actions: [
            TextButton(
              onPressed: sibuk ? null : () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: sibuk ? null : simpan,
              child: const Text('Simpan'),
            ),
          ],
        ),
      );
    });
  }
}
