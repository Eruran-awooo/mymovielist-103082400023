# Arsitektur MyMovieList

Aplikasi menggunakan struktur modular dengan GetX
sebagai state management.

## Komponen Utama

- Models: menyimpan struktur data film.
- Controllers: mengelola data dan operasi CRUD.
- Pages: menampilkan halaman aplikasi.
- Widgets: menyediakan komponen UI reusable.
- Utils: menyediakan fungsi statistik dan fungsi pendukung.
- Test: menguji fungsi statistik aplikasi.

## Alur Data

User berinteraksi dengan halaman aplikasi.
Halaman memanggil FilmController untuk mengelola data.
Perubahan data diamati oleh Obx sehingga tampilan
diperbarui secara otomatis.

## Keterbatasan

Data film masih disimpan dalam memori aplikasi.
Aplikasi belum menggunakan database maupun REST API.
