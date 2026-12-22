import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/cloudinary_service.dart';
import '../theme/app_theme.dart';
import 'foto_view.dart';
import 'neo_box.dart';

// Kotak untuk memilih foto dari kamera atau galeri, lalu mengunggahnya.
class FotoPicker extends StatefulWidget {
  final String foto;
  final ValueChanged<String> onChanged;
  final double tinggi;

  const FotoPicker({
    super.key,
    required this.foto,
    required this.onChanged,
    this.tinggi = 200,
  });

  @override
  State<FotoPicker> createState() => _FotoPickerState();
}

class _FotoPickerState extends State<FotoPicker> {
  // Tidak ada batas ukuran file. Resolusi dikecilkan agar unggahan cepat.
  // Untuk foto asli sepenuhnya, ubah keduanya menjadi null.
  static const double? _maxSisi = 2000;
  static const int? _kualitas = 90;

  final _picker = ImagePicker();
  bool _loading = false;

  void _info(String teks) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _pilih(ImageSource sumber) async {
    setState(() => _loading = true);
    try {
      final file = await _picker.pickImage(
        source: sumber,
        maxWidth: _maxSisi,
        maxHeight: _maxSisi,
        imageQuality: _kualitas,
      );
      if (file == null) return;
      final url = await CloudinaryService().unggahFoto(file);
      if (!mounted) return;
      widget.onChanged(url);
    } catch (e) {
      _info('Gagal mengunggah foto: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _menu() async {
    await showModalBottomSheet<void>(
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
              onTap: () {
                Navigator.pop(ctx);
                _pilih(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text(
                'Pilih dari galeri',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _pilih(ImageSource.gallery);
              },
            ),
            if (widget.foto.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text(
                  'Hapus foto',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  widget.onChanged('');
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ada = widget.foto.isNotEmpty;
    return GestureDetector(
      onTap: _loading ? null : _menu,
      child: Padding(
        padding: const EdgeInsets.only(right: 4, bottom: 4),
        child: NeoBox(
          color: Colors.white,
          radius: 24,
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(21.5),
            child: SizedBox(
              height: widget.tinggi,
              width: double.infinity,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ada
                        ? FotoView(foto: widget.foto)
                        : const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo_outlined, size: 44),
                        SizedBox(height: 8),
                        Text(
                          'Ketuk untuk menambahkan foto',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          '(opsional)',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  if (ada && !_loading)
                    Positioned(
                      right: 10,
                      bottom: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.ink, width: 2),
                        ),
                        child: const Text(
                          'Ganti foto',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  if (_loading)
                    Positioned.fill(
                      child: Container(
                        color: Colors.white70,
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 10),
                            Text(
                              'Mengunggah foto...',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}