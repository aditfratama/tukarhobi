import 'package:flutter/material.dart';

// Menampilkan foto dari alamat (URL). Kalau kosong atau gagal, tampil ikon gambar.
class FotoView extends StatelessWidget {
  final String foto;
  final double? width;
  final double? height;
  final double radius;
  final double ikonSize;
  final int? cacheWidth;

  const FotoView({
    super.key,
    required this.foto,
    this.width,
    this.height,
    this.radius = 0,
    this.ikonSize = 32,
    this.cacheWidth,
  });

  @override
  Widget build(BuildContext context) {
    final ikon = Center(
      child: Icon(Icons.image_outlined, size: ikonSize, color: Colors.black54),
    );
    final ada = foto.startsWith('http');
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: width,
        height: height,
        child: !ada
            ? ikon
            : Image.network(
          foto,
          fit: BoxFit.cover,
          cacheWidth: cacheWidth,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            );
          },
          errorBuilder: (context, error, stack) => ikon,
        ),
      ),
    );
  }
}