import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../utils/navigasi.dart';
import '../controllers/film_controller.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

// Mengelola preview, pergantian kamera, dan pengambilan foto poster.
class KameraFilmPage extends StatefulWidget {
  const KameraFilmPage({super.key, required this.id});
  final String id;

  @override
  State<KameraFilmPage> createState() => _KameraFilmPageState();
}

class _KameraFilmPageState extends State<KameraFilmPage>
    with WidgetsBindingObserver {
  final c = Get.find<FilmController>();
  final kamera = Rxn<CameraController>();
  final foto = RxnString();
  final sibuk = false.obs;
  final pesan = ''.obs;
  List<CameraDescription> daftarKamera = [];
  int indexKamera = 0;
  int sesi = 0;
  bool aktif = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    muatKamera();
  }

  Future<void> muatKamera() async {
    sibuk.value = true;
    try {
      daftarKamera = await availableCameras();
      if (!mounted || !aktif) return;
      if (daftarKamera.isEmpty) {
        pesan.value = 'Kamera tidak tersedia.';
        return;
      }
      final belakang = daftarKamera
          .indexWhere((item) => item.lensDirection == CameraLensDirection.back);
      indexKamera = belakang < 0 ? 0 : belakang;
      await bukaKamera();
    } catch (e) {
      if (mounted) pesan.value = 'Gagal mengakses kamera: $e';
    } finally {
      if (mounted) sibuk.value = false;
    }
  }

  Future<void> bukaKamera() async {
    if (!mounted || !aktif || daftarKamera.isEmpty) return;
    final token = ++sesi;
    sibuk.value = true;
    pesan.value = '';
    final lama = kamera.value;
    kamera.value = null;
    CameraController? baru;
    try {
      await lama?.dispose();
      if (!mounted || !aktif || token != sesi) return;
      baru = CameraController(
          daftarKamera[indexKamera], ResolutionPreset.medium,
          enableAudio: false);
      await baru.initialize();
      if (!mounted || !aktif || token != sesi) {
        await baru.dispose();
        return;
      }
      kamera.value = baru;
    } catch (e) {
      await baru?.dispose();
      if (mounted && token == sesi) pesan.value = 'Gagal membuka kamera: $e';
    } finally {
      if (mounted && token == sesi) sibuk.value = false;
    }
  }

  Future<void> gantiKamera() async {
    if (sibuk.value || daftarKamera.length < 2) return;
    final arah = daftarKamera[indexKamera].lensDirection;
    final tujuan = arah == CameraLensDirection.back
        ? CameraLensDirection.front
        : CameraLensDirection.back;
    final berikutnya =
        daftarKamera.indexWhere((item) => item.lensDirection == tujuan);
    if (berikutnya == -1) {
      Get.snackbar('Kamera', 'Kamera depan atau belakang tidak tersedia.');
      return;
    }
    indexKamera = berikutnya;
    await bukaKamera();
  }

  Future<void> ambilFoto() async {
    final controller = kamera.value;
    if (controller == null || sibuk.value) return;
    sibuk.value = true;
    try {
      final hasil = await controller.takePicture();
      if (mounted) foto.value = hasil.path;
    } catch (e) {
      if (mounted && aktif) Get.snackbar('Kamera', 'Gagal mengambil foto: $e');
    } finally {
      if (mounted) sibuk.value = false;
    }
  }

  Future<void> lihatFoto(String path) async {
    final gunakan = await Get.bottomSheet<bool>(
      SafeArea(
          child: SizedBox(
              height: Get.height * 0.75,
              child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Preview Foto',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Flexible(
                          child: Image.file(File(path), fit: BoxFit.contain)),
                      const SizedBox(height: 12),
                      Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          children: [
                            TextButton(
                                onPressed: () => kembali(hasil: false),
                                child: const Text('Close')),
                            FilledButton(
                                onPressed: () => kembali(hasil: true),
                                child: const Text('Gunakan Foto Ini')),
                          ]),
                    ],
                  )))),
      backgroundColor: Colors.white,
      isScrollControlled: true,
    );
    if (gunakan == true && mounted) {
      sibuk.value = true;

      try {
        final direktori = await getApplicationDocumentsDirectory();

        final folderPoster = Directory(
          p.join(direktori.path, 'poster_film'),
        );

        await folderPoster.create(recursive: true);

        final namaFile = 'poster_${DateTime.now().microsecondsSinceEpoch}.jpg';

        final lokasiBaru = p.join(
          folderPoster.path,
          namaFile,
        );

        final filePoster = await File(path).copy(lokasiBaru);

        final berhasil = await c.setPosterPath(
          widget.id,
          filePoster.path,
        );

        if (!berhasil) {
          await filePoster.delete();
          throw StateError('Gagal menyimpan poster ke database.');
        }

        if (mounted) {
          await kembali();

          Get.snackbar(
            'Berhasil',
            'Poster film berhasil disimpan.',
            backgroundColor: Colors.green.shade100,
          );
        }
      } catch (e) {
        debugPrint('Gagal menyimpan poster: $e');

        if (mounted) {
          Get.snackbar(
            'Gagal',
            'Poster film gagal disimpan.',
            backgroundColor: Colors.red.shade100,
          );
        }
      } finally {
        if (mounted) sibuk.value = false;
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      aktif = true;
      if (daftarKamera.isEmpty) {
        muatKamera();
      } else if (kamera.value == null) {
        bukaKamera();
      }
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      aktif = false;
      // Jangan pakai kembali controller yang sudah dilepas.
      sesi++;
      final lama = kamera.value;
      kamera.value = null;
      lama?.dispose();
    }
  }

  @override
  void dispose() {
    aktif = false;
    sesi++;
    WidgetsBinding.instance.removeObserver(this);
    kamera.value?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kamera Film')),
      body: Obx(() {
        final controller = kamera.value;
        final path = foto.value;
        final loading = sibuk.value;
        final error = pesan.value;
        return Column(children: [
          Expanded(
              child: Stack(fit: StackFit.expand, children: [
            const ColoredBox(color: Colors.black),
            if (controller != null && controller.value.isInitialized)
              Center(child: CameraPreview(controller))
            else if (error.isNotEmpty)
              Center(
                  child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(error,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white)),
                          TextButton(
                              onPressed: loading ? null : muatKamera,
                              child: const Text('Coba lagi')),
                        ],
                      )))
            else
              const Center(child: CircularProgressIndicator()),
            if (path != null)
              Positioned(
                  top: 12,
                  right: 12,
                  child: GestureDetector(
                    onTap: loading ? null : () => lihatFoto(path),
                    child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                            border: Border.all(color: Colors.white, width: 2)),
                        child: Image.file(File(path), fit: BoxFit.cover)),
                  )),
          ])),
          SafeArea(
              top: false,
              child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                          tooltip: 'Switch Camera',
                          onPressed: loading ||
                                  controller == null ||
                                  daftarKamera.length < 2
                              ? null
                              : gantiKamera,
                          icon: const Icon(Icons.cameraswitch, size: 32)),
                      FilledButton.icon(
                          onPressed:
                              loading || controller == null ? null : ambilFoto,
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('Capture')),
                    ],
                  ))),
        ]);
      }),
    );
  }
}
