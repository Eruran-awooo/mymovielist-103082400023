# Panduan uji manual & pengerjaan

## Uji aplikasi

- Beranda kosong: total 0, rating 0.00, genre Belum ada.
- Buka Daftar Film > FAB > TAMBAH. Coba judul kosong dan satu karakter.
- Tambahkan tiga atau empat film dari genre berbeda. Pastikan statistik berubah.
- Uji pilihan genre, lalu kembali ke Semua.
- Tap film untuk melihat detail, tahan untuk edit, double tap untuk konfirmasi hapus.
- Uji BATAL pada form dan konfirmasi hapus.
- Isi Profil dan pindah tab. Isi seharusnya tidak hilang selama sesi.
- Buka detail > kamera, izinkan permission, switch kamera, capture, tap thumbnail, Close, capture lagi, Gunakan Foto Ini.
- Pastikan poster muncul di detail dan daftar, serta tidak hilang saat edit.
- Coba layar 360 x 640, termasuk saat keyboard terbuka.

## Git

Gunakan nama repository `mymovielist-[NIM]`. Jangan memalsukan tanggal atau membuat commit kosong untuk mengejar angka. Commit perubahan yang benar-benar kamu buat atau integrasikan, misalnya setup Android, model, statistik, test, controller, UI, form, CRUD, kamera, dan dokumentasi. Jika semua source sudah dimasukkan sekaligus, commit sebagai satu pekerjaan awal, lalu commit perubahan asli berikutnya (perbaikan, pengujian, dokumentasi). Rubrik meminta 10 commit bermakna tersebar 14 hari; jika waktu tidak cukup, bagian itu mungkin tidak dapat terpenuhi.

## Kerangka laporan 10–15 halaman (isi berdasarkan hasil aktual)

1. Cover dan identitas.
2. Deskripsi aplikasi dan tujuan.
3. Arsitektur: UI -> GetX FilmController -> model Film; diagram folder.
4. Model dan fungsi statistik, snippet dan hasil unit test.
5. UI multi-page, IndexedStack, screenshot tab.
6. Form, validasi, dan interaksi; screenshot.
7. CRUD dan navigasi; screenshot.
8. GetX, reaktivitas dan filter, snippet.
9. Kamera, konfigurasi Android, screenshot dan hasil uji.
10. Refleksi pribadi, kesimpulan, referensi.

Jangan mengisi hasil test, bukti screenshot, pengalaman pribadi, atau versi SDK dengan data yang tidak benar.
