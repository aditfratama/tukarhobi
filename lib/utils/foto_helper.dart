import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/cloudinary_service.dart';
import '../theme/app_theme.dart';

// Memilih foto (kamera/galeri) lalu mengunggahnya ke Cloudinary.
// Hasil: alamat foto baru, '' kalau foto dihapus, atau null kalau dibatalkan/gagal.
class FotoHelper {
  static Future<String?> pilihDanUnggah(
      BuildContext context, {
        bool bisaHapus = false,
        double maxSisi = 1000,
      }) async {
    final pilihan = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        side: BorderSide(color: AppColors.ink, width: AppTheme.garis),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text(
                'Ambil foto',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              onTap: () => Navigator.pop(ctx, 'kamera'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text(
                'Pilih dari galeri',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              onTap: () => Navigator.pop(ctx, 'galeri'),
            ),
            if (bisaHapus)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text(
                  'Hapus foto',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                onTap: () => Navigator.pop(ctx, 'hapus'),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (pilihan == null) return null;
    if (pilihan == 'hapus') return '';
    if (!context.mounted) return null;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context, rootNavigator: true);
    try {
      final file = await ImagePicker().pickImage(
        source: pilihan == 'kamera' ? ImageSource.camera : ImageSource.gallery,
        maxWidth: maxSisi,
        maxHeight: maxSisi,
        imageQuality: 85,
      );
      if (file == null) return null;
      if (!context.mounted) return null;

      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const PopScope(
          canPop: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
      try {
        return await CloudinaryService().unggahFoto(file);
      } finally {
        navigator.pop();
      }
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal mengunggah foto: $e')),
      );
      return null;
    }
  }
}