import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../models/rekomendasi.dart';

class HttpController extends GetxController {
  static const _url = 'https://6b2e1779e8db50601fe1e72e.mockapi.io/rekomendasi';
  static const _headers = {'Content-Type': 'application/json; charset=utf-8'};
  static const _batasWaktu = Duration(seconds: 15);

  final daftarRekomendasi = <Rekomendasi>[].obs;
  final memuat = false.obs;
  final menyimpan = false.obs;
  final pesanError = ''.obs;
  final pesanAksi = ''.obs;

  @override
  void onInit() {
    super.onInit();
    muatRekomendasi();
  }

  bool _berhasil(int status) => status >= 200 && status < 300;

  // GET: ambil daftar saat halaman dibuka atau pengguna mencoba lagi.
  Future<void> muatRekomendasi() async {
    if (memuat.value || menyimpan.value) return;
    await _bacaDaftar();
  }

  Future<void> _bacaDaftar() async {
    memuat.value = true;
    pesanError.value = '';

    try {
      final respons = await http.get(Uri.parse(_url)).timeout(_batasWaktu);
      if (!_berhasil(respons.statusCode)) {
        pesanError.value =
            'Gagal memuat rekomendasi (HTTP ${respons.statusCode}).';
        return;
      }

      if (respons.statusCode == 204) {
        daftarRekomendasi.clear();
        return;
      }

      final data = jsonDecode(utf8.decode(respons.bodyBytes)) as List<dynamic>;
      final hasil = data.map((item) {
        return Rekomendasi.fromJson(item as Map<String, dynamic>);
      }).toList();

      daftarRekomendasi.assignAll(hasil);
    } on TimeoutException {
      pesanError.value = 'Waktu tunggu habis. Coba muat ulang.';
    } on http.ClientException {
      pesanError.value = 'Gagal terhubung ke server. Periksa koneksi internet.';
    } catch (_) {
      pesanError.value = 'Data rekomendasi dari server tidak bisa dibaca.';
    } finally {
      memuat.value = false;
    }
  }

  // POST: ID dibuat oleh MockAPI.
  Future<bool> tambahRekomendasi(Rekomendasi item) {
    return _kirimPerubahan(() => http.post(
          Uri.parse(_url),
          headers: _headers,
          body: jsonEncode(item.toJson()),
        ));
  }

  // PUT: perbarui satu rekomendasi berdasarkan ID.
  Future<bool> updateRekomendasi(Rekomendasi item) async {
    final id = item.id;
    if (id == null || id.trim().isEmpty) {
      pesanAksi.value = 'ID rekomendasi tidak ditemukan.';
      return false;
    }

    return _kirimPerubahan(() => http.put(
          Uri.parse('$_url/${Uri.encodeComponent(id)}'),
          headers: _headers,
          body: jsonEncode(item.toJson()),
        ));
  }

  // DELETE: hapus satu rekomendasi berdasarkan ID.
  Future<bool> hapusRekomendasi(String? id) async {
    if (id == null || id.trim().isEmpty) {
      pesanAksi.value = 'ID rekomendasi tidak ditemukan.';
      return false;
    }

    return _kirimPerubahan(() => http.delete(
          Uri.parse('$_url/${Uri.encodeComponent(id)}'),
        ));
  }

  // Pesan aksi dipakai oleh formulir dan dialog hapus.
  Future<bool> _kirimPerubahan(Future<http.Response> Function() kirim) async {
    if (memuat.value || menyimpan.value) {
      pesanAksi.value = 'Tunggu proses sebelumnya selesai.';
      return false;
    }

    menyimpan.value = true;
    pesanAksi.value = '';

    try {
      final respons = await kirim().timeout(_batasWaktu);
      if (!_berhasil(respons.statusCode)) {
        pesanAksi.value = 'Permintaan gagal (HTTP ${respons.statusCode}).';
        return false;
      }

      // Jika perubahan berhasil, cukup ulangi GET bila daftar gagal dimuat.
      await _bacaDaftar();
      if (pesanError.value.isNotEmpty) {
        pesanError.value = 'Perubahan tersimpan. ${pesanError.value}';
      }
      return true;
    } on TimeoutException {
      pesanAksi.value = 'Waktu tunggu habis. Muat ulang sebelum mencoba lagi.';
      return false;
    } catch (_) {
      pesanAksi.value =
          'Periksa koneksi dan muat ulang daftar sebelum mencoba lagi.';
      return false;
    } finally {
      menyimpan.value = false;
    }
  }
}
