# MyMovieList

Aplikasi Flutter sederhana untuk mencatat film yang telah atau akan ditonton.

## Identitas

- Nama: Putra Erlang Duawa
- NIM: 103082400023
- Kelas: SE-07-02
- Mata kuliah: Pemrograman Perangkat Bergerak
- GitHub: [Eruran-awooo](https://github.com/Eruran-awooo)

## Fitur utama

- Beranda: total film, rata-rata rating, genre terbanyak, tiga film yang terakhir ditambahkan.
- Daftar film: tambah lewat FAB dan Snackbar action, filter genre, detail dengan tap, edit dengan long press, hapus dengan double tap.
- Form: judul, catatan, genre, rating, tanggal tonton; validasi judul minimal dua karakter.
- Profil: formulir nama, NIM, kelas, email; disimpan sementara selama sesi aplikasi.
- Kamera: preview, switch depan/belakang, capture, thumbnail, bottom sheet, gunakan foto sebagai poster.
- Statistik Dart dan tujuh unit test.

Data film dan profil masih in-memory; akan hilang setelah aplikasi ditutup penuh. SQLite adalah fitur bonus dan tidak diimplementasikan. Tidak ada API berbayar atau backend.

## Tech stack

- Flutter 3.47.4 dan Dart 3.13.3
- GetX 4.7.2
- Camera 0.10.6
- flutter_test
- Android Emulator Pixel 6 (Android 14, API 34)

## Menjalankan (Windows)

1. Pastikan Flutter dan Android SDK sudah terinstal. Jalankan `flutter doctor`.
2. Buka folder ini di VS Code; pilih Terminal > New Terminal (PowerShell).
3. Jalankan:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

Script menghasilkan folder Android dari Flutter SDK yang terpasang dan menambahkan permission kamera. Tidak menimpa file Dart yang disediakan. Jika folder Android sudah ada, script hanya memastikan permission dan menjalankan pub get.

4. Jalankan perintah berikut secara berurutan:

```powershell
dart format lib test
flutter analyze
flutter test
flutter devices
flutter run
```

Pilih emulator Android atau perangkat Android fisik. Untuk kamera emulator, pastikan Front Camera dan Back Camera di konfigurasi AVD tidak dinonaktifkan. Izinkan permission kamera saat diminta. Kamera nyata lebih disarankan untuk menguji switch kamera.

### Minimum Android SDK

Soal meminta minSdk 21. Kamera versi 0.10.6 mendokumentasikan API 21+. Flutter modern (mulai 3.35) menetapkan minimum API 24. Karena itu setup memakai `flutter.minSdkVersion` agar tidak memaksa konfigurasi yang tidak didukung. Untuk memenuhi angka 21 secara tepat, gunakan Flutter SDK yang mendukung API 21, misalnya Flutter 3.29.x, dan pastikan dependency Android yang ter-resolve juga mendukung 21. Pada `android/app/build.gradle.kts`, setting yang setara adalah `minSdk = 21` (Groovy: `minSdkVersion 21`), hanya jika SDK/dependency kompatibel. Jangan turunkan minimum di Flutter modern. Catat versi aktual pada laporan.

## Struktur

```text
lib/
  main.dart
  models/film.dart
  controllers/film_controller.dart
  pages/
    home_page.dart
    beranda_page.dart
    film_list_page.dart
    profil_page.dart
    film_detail_page.dart
    film_edit_page.dart
    kamera_page.dart
  utils/statistik.dart
  utils/tanggal.dart
  utils/navigasi.dart
  widgets/kartu_film.dart
  widgets/chip_filter.dart
  widgets/form_film.dart
test/statistik_test.dart
```

## Screenshot

Bukti tampilan aplikasi pada emulator Android. File gambar disimpan di `docs/screenshots/`.

| Beranda | Daftar Film |
| --- | --- |
| <img src="docs/screenshots/01_beranda.png" width="240" alt="Beranda"> | <img src="docs/screenshots/02_daftar_film.png" width="240" alt="Daftar Film"> |

| Tambah Film | Detail Film |
| --- | --- |
| <img src="docs/screenshots/03_tambah_film.png" width="240" alt="Tambah Film"> | <img src="docs/screenshots/04_detail_film.png" width="240" alt="Detail Film"> |

| Edit Film | Profil |
| --- | --- |
| <img src="docs/screenshots/05_edit_film.png" width="240" alt="Edit Film"> | <img src="docs/screenshots/06_profil.png" width="240" alt="Profil"> |

| Kamera | Poster Film |
| --- | --- |
| <img src="docs/screenshots/07_kamera.png" width="240" alt="Kamera"> | <img src="docs/screenshots/08_poster_film.png" width="240" alt="Poster Film"> |

## Referensi / credit

- Flutter: https://docs.flutter.dev/
- Dart: https://dart.dev/guides
- GetX: https://pub.dev/packages/get/versions/4.7.2
- Camera: https://pub.dev/packages/camera/versions/0.10.6
- Flutter minimum SDK: https://flutter.dev/blog/whats-new-in-flutter-3-35
- Draf source code dibantu ChatGPT. Pahami, uji, dan konfirmasi izin penggunaan sesuai aturan tugas sebelum submit.

## Status verifikasi

- Setup project dan instalasi dependency berhasil.
- Formatting dan analisis kode telah dijalankan.
- Unit test: 7 dari 7 lulus (`flutter test`).
- Aplikasi berhasil dijalankan pada emulator Pixel 6 dengan Android 14 (API 34).
- Hasil pengujian manual per fitur perlu dikonfirmasi berdasarkan pengujian aktual.
