import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geocoding/geocoding.dart' as geo;

import '../models/lokasi_nonton.dart';

class MapsPage extends StatefulWidget {
  const MapsPage({
    super.key,
    required this.filmId,
    required this.daftarLokasi,
  });

  final String filmId;
  final List<LokasiNonton> daftarLokasi;

  @override
  State<MapsPage> createState() => _MapsPageState();
}

class _MapsPageState extends State<MapsPage> {
  LatLng? titikPilihan;
  String alamat = '';
  String pesanError = '';
  bool memuat = false;

  // Mengambil alamat berdasarkan koordinat.
  Future<void> pilihLokasi(LatLng posisi) async {
    if (memuat) return;

    setState(() {
      titikPilihan = posisi;
      alamat = '';
      pesanError = '';
      memuat = true;
    });

    try {
      final hasil = await geo.Geocoding()
          .placemarkFromCoordinates(
            posisi.latitude,
            posisi.longitude,
          )
          .timeout(const Duration(seconds: 15));

      if (hasil.isEmpty) {
        throw Exception('Alamat tidak ditemukan');
      }

      final tempat = hasil.first;

      final bagianAlamat = [
        tempat.street,
        tempat.subLocality,
        tempat.locality,
        tempat.subAdministrativeArea,
        tempat.administrativeArea,
        tempat.country,
      ];

      final alamatLengkap = bagianAlamat
          .whereType<String>()
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toSet()
          .join(', ');

      if (alamatLengkap.isEmpty) {
        throw Exception('Alamat tidak tersedia');
      }

      if (!mounted) return;

      setState(() {
        alamat = alamatLengkap;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        pesanError = 'Gagal mengambil alamat. Pilih titik kembali.';
      });

      debugPrint('Gagal mengambil alamat: $e');
    } finally {
      if (mounted) {
        setState(() {
          memuat = false;
        });
      }
    }
  }

  // Mengembalikan lokasi ke halaman sebelumnya.
  void simpanLokasi() {
    final posisi = titikPilihan;

    if (posisi == null || alamat.isEmpty || memuat) {
      return;
    }

    final lokasi = LokasiNonton(
      filmId: widget.filmId,
      address: alamat,
      latitude: posisi.latitude,
      longitude: posisi.longitude,
    );

    Navigator.pop(context, lokasi);
  }

  @override
  Widget build(BuildContext context) {
    final titikLama = widget.daftarLokasi
        .map((lokasi) => LatLng(
              lokasi.latitude,
              lokasi.longitude,
            ))
        .toSet()
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Lokasi Menonton'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Menampilkan OpenStreetMap.
            Expanded(
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: titikLama.isEmpty
                      ? const LatLng(-7.2575, 112.7521)
                      : titikLama.first,
                  initialZoom: 13,
                  maxZoom: 19,
                  initialCameraFit: titikLama.length > 1
                      ? CameraFit.coordinates(
                          coordinates: titikLama,
                          padding: const EdgeInsets.all(40),
                          maxZoom: 16,
                        )
                      : null,
                  onTap: (tapPosition, posisi) {
                    pilihLokasi(posisi);
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.mymovielist',
                  ),

                  // Menampilkan marker lokasi.
                  MarkerLayer(
                    markers: [
                      // Marker biru untuk lokasi tersimpan.
                      ...widget.daftarLokasi.map(
                        (lokasi) => Marker(
                          point: LatLng(
                            lokasi.latitude,
                            lokasi.longitude,
                          ),
                          width: 40,
                          height: 40,
                          alignment: Alignment.topCenter,
                          child: Tooltip(
                            message: lokasi.address,
                            child: const Icon(
                              Icons.location_on,
                              color: Colors.blue,
                              size: 40,
                            ),
                          ),
                        ),
                      ),

                      // Marker merah untuk lokasi pilihan.
                      if (titikPilihan != null)
                        Marker(
                          point: titikPilihan!,
                          width: 45,
                          height: 45,
                          alignment: Alignment.topCenter,
                          child: const Icon(
                            Icons.location_on,
                            color: Colors.red,
                            size: 45,
                          ),
                        ),
                    ],
                  ),

                  // Atribusi OpenStreetMap.
                  SimpleAttributionLayer.singleLink(
                    text: '© OpenStreetMap contributors',
                  ),
                ],
              ),
            ),

            // Informasi lokasi yang dipilih.
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Lokasi Menonton',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (memuat)
                    const LinearProgressIndicator()
                  else if (pesanError.isNotEmpty)
                    Text(
                      pesanError,
                      style: const TextStyle(
                        color: Colors.red,
                      ),
                    )
                  else
                    Text(
                      alamat.isEmpty
                          ? 'Ketuk peta untuk memilih lokasi.'
                          : alamat,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 8),
                  if (titikPilihan != null) ...[
                    Text(
                      'Latitude: ${titikPilihan!.latitude.toStringAsFixed(6)}',
                    ),
                    Text(
                      'Longitude: ${titikPilihan!.longitude.toStringAsFixed(6)}',
                    ),
                  ],
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: alamat.isEmpty || memuat ? null : simpanLokasi,
                      icon: const Icon(Icons.check),
                      label: const Text('Pilih Lokasi Ini'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
