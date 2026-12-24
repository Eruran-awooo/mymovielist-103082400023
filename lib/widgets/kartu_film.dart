import 'dart:io';
import 'package:flutter/material.dart';
import '../models/film.dart';

// Widget poster dipakai pada kartu daftar, beranda, dan detail.
class PosterFilm extends StatelessWidget {
  const PosterFilm({super.key, required this.path});
  final String? path;

  Widget placeholder() => const ColoredBox(
        color: Color(0xFFE3E7F2),
        child: Center(child: Icon(Icons.movie, size: 38, color: Colors.indigo)),
      );

  @override
  Widget build(BuildContext context) {
    if (path == null || path!.isEmpty) return placeholder();
    return Image.file(File(path!),
        fit: BoxFit.cover, errorBuilder: (_, __, ___) => placeholder());
  }
}

class KartuFilm extends StatelessWidget {
  const KartuFilm({
    super.key,
    required this.film,
    required this.onTap,
    this.onLongPress,
    this.onDoubleTap,
    this.onEdit,
    this.horizontal = false,
  });
  final Film film;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onDoubleTap;
  final VoidCallback? onEdit;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(film.judul,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(film.genre, maxLines: 1, overflow: TextOverflow.ellipsis),
        Text('★ ${film.rating.toStringAsFixed(1)}/10'),
      ],
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        onDoubleTap: onDoubleTap,
        child: horizontal
            ? SizedBox(
                width: 136,
                child: Column(children: [
                  Expanded(
                      child: SizedBox(
                          width: double.infinity,
                          child: PosterFilm(path: film.posterPath))),
                  Padding(
                      padding: const EdgeInsets.all(8),
                      child: SizedBox(width: double.infinity, child: info)),
                ]))
            : Padding(
                padding: const EdgeInsets.all(10),
                child: Row(children: [
                  SizedBox(
                      width: 58,
                      height: 76,
                      child: PosterFilm(path: film.posterPath)),
                  const SizedBox(width: 12),
                  Expanded(child: info),
                  IconButton(
                    tooltip: 'Edit',
                    icon: const Icon(
                      Icons.edit,
                      color: Colors.blue,
                    ),
                    onPressed: onEdit ?? onLongPress,
                  ),
                  IconButton(
                    tooltip: 'Hapus',
                    icon: const Icon(
                      Icons.delete,
                      color: Colors.red,
                    ),
                    onPressed: onDoubleTap,
                  ),
                ])),
      ),
    );
  }
}
