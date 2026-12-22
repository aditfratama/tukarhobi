import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// Tombol kembali berbentuk lingkaran.
class BackCircle extends StatelessWidget {
  const BackCircle({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).maybePop(),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.cream,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.ink, width: AppTheme.garis),
          boxShadow: const [
            BoxShadow(color: AppColors.ink, offset: Offset(2, 2)),
          ],
        ),
        child: const Icon(Icons.arrow_back_rounded, color: AppColors.ink),
      ),
    );
  }
}