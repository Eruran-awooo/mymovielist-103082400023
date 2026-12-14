import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/film_controller.dart';
import '../models/film.dart';

// Pilihan genre mengikuti filter reaktif pada controller.
class ChipFilter extends StatelessWidget {
  const ChipFilter({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FilmController>();
    return Obx(() => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
              children: ['', ...daftarGenre].map((genre) {
            final aktif = c.filterGenre.value == genre;
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text(genre.isEmpty ? 'Semua' : genre),
                selected: aktif,
                selectedColor: Colors.indigo.shade100,
                onSelected: (_) => c.gantiFilter(genre),
              ),
            );
          }).toList()),
        ));
  }
}
