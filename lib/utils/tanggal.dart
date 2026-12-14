// Format tanggal tanpa dependency tambahan.
String formatTanggal(DateTime tanggal) {
  final hari = tanggal.day.toString().padLeft(2, '0');
  final bulan = tanggal.month.toString().padLeft(2, '0');
  return '$hari/$bulan/${tanggal.year}';
}
