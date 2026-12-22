import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

const Color warnaBintang = Color(0xFFFFB300);

// Menampilkan bintang rating (hanya untuk dilihat), mendukung setengah bintang.
class RatingBintang extends StatelessWidget {
  final double nilai;
  final double ukuran;
  const RatingBintang({super.key, required this.nilai, this.ukuran = 18});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            nilai >= i
                ? Icons.star_rounded
                : (nilai >= i - 0.5
                ? Icons.star_half_rounded
                : Icons.star_outline_rounded),
            size: ukuran,
            color: nilai >= i - 0.5 ? warnaBintang : Colors.black38,
          ),
      ],
    );
  }
}

// Bintang yang bisa diketuk untuk memilih nilai 1 sampai 5.
class PilihBintang extends StatelessWidget {
  final int nilai;
  final ValueChanged<int> onChanged;
  final double ukuran;
  const PilihBintang({
    super.key,
    required this.nilai,
    required this.onChanged,
    this.ukuran = 44,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 1; i <= 5; i++)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(i),
            child: AnimatedScale(
              scale: i <= nilai ? 1.15 : 1.0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Icon(
                  i <= nilai ? Icons.star_rounded : Icons.star_outline_rounded,
                  size: ukuran,
                  color: i <= nilai ? warnaBintang : AppColors.ink,
                ),
              ),
            ),
          ),
      ],
    );
  }
}