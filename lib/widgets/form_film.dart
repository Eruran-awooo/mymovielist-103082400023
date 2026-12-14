import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../utils/navigasi.dart';
import '../models/film.dart';
import '../utils/tanggal.dart';

// Form yang sama digunakan untuk menambah dan mengedit film.
class FormFilm extends StatefulWidget {
  const FormFilm({super.key, this.film, required this.onSimpan});
  final Film? film;
  final void Function(Film) onSimpan;

  @override
  State<FormFilm> createState() => _FormFilmState();
}

class _FormFilmState extends State<FormFilm> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController judul;
  late final TextEditingController catatan;
  late final RxString genre;
  late final RxDouble rating;
  late final Rx<DateTime> tanggal;

  @override
  void initState() {
    super.initState();
    final film = widget.film;
    judul = TextEditingController(text: film?.judul ?? '');
    catatan = TextEditingController(text: film?.catatan ?? '');
    genre = (film?.genre ?? daftarGenre.first).obs;
    rating = (film?.rating ?? 0.0).obs;
    tanggal = (film?.tglTonton ?? DateTime.now()).obs;
  }

  @override
  void dispose() {
    judul.dispose();
    catatan.dispose();
    super.dispose();
  }

  void simpan() {
    if (!formKey.currentState!.validate()) {
      Get.snackbar('Validasi', 'Judul minimal 2 karakter.',
          backgroundColor: Colors.red.shade100,
          snackPosition: SnackPosition.TOP);
      return;
    }
    widget.onSimpan(Film(
      id: widget.film?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      judul: judul.text.trim(),
      genre: genre.value,
      rating: rating.value,
      tglTonton: tanggal.value,
      catatan: catatan.text.trim(),
      posterPath: widget.film?.posterPath,
    ));
  }

  Future<void> pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: tanggal.value,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (mounted && hasil != null) tanggal.value = hasil;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
                controller: judul,
                decoration: const InputDecoration(
                    labelText: 'Judul', border: OutlineInputBorder()),
                validator: (value) => (value ?? '').trim().length < 2
                    ? 'Judul minimal 2 karakter'
                    : null),
            const SizedBox(height: 12),
            TextField(
                controller: catatan,
                maxLines: 3,
                decoration: const InputDecoration(
                    labelText: 'Catatan', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            Obx(() => DropdownButton<String>(
                  value: genre.value,
                  isExpanded: true,
                  items: daftarGenre
                      .map((item) =>
                          DropdownMenuItem(value: item, child: Text(item)))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) genre.value = value;
                  },
                )),
            Obx(() =>
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Rating: ${rating.value.toStringAsFixed(1)}'),
                  Slider(
                      value: rating.value,
                      min: 0,
                      max: 10,
                      divisions: 20,
                      label: rating.value.toStringAsFixed(1),
                      onChanged: (value) => rating.value = value),
                ])),
            Obx(() => OutlinedButton.icon(
                onPressed: pilihTanggal,
                icon: const Icon(Icons.calendar_today),
                label: Text(formatTanggal(tanggal.value)))),
            const SizedBox(height: 12),
            Wrap(alignment: WrapAlignment.end, spacing: 8, children: [
              TextButton(
                  onPressed: () => kembali(), child: const Text('BATAL')),
              FilledButton(
                  onPressed: simpan,
                  child: Text(widget.film == null ? 'SIMPAN' : 'PERBARUI')),
            ]),
          ],
        ));
  }
}
