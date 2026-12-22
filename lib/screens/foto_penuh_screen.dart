import 'package:flutter/material.dart';
import '../widgets/back_circle.dart';

// Menampilkan foto layar penuh. Bisa dicubit untuk zoom.
class FotoPenuhScreen extends StatelessWidget {
  final String foto;
  const FotoPenuhScreen({super.key, required this.foto});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 5,
              child: Center(
                child: Image.network(
                  foto,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  },
                  errorBuilder: (context, error, stack) => const Icon(
                    Icons.broken_image_outlined,
                    size: 64,
                    color: Colors.white54,
                  ),
                ),
              ),
            ),
          ),
          const SafeArea(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: BackCircle(),
            ),
          ),
        ],
      ),
    );
  }
}