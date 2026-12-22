import 'package:flutter/material.dart';
import '../services/profile_service.dart';
import '../theme/app_theme.dart';
import 'foto_view.dart';

// Foto profil bulat milik satu pengguna. Kalau belum punya foto,
// tampil huruf depan namanya.
class AvatarUser extends StatefulWidget {
  final String uid;
  final String nama;
  final double ukuran;

  const AvatarUser({
    super.key,
    required this.uid,
    required this.nama,
    this.ukuran = 56,
  });

  @override
  State<AvatarUser> createState() => _AvatarUserState();
}

class _AvatarUserState extends State<AvatarUser> {
  late Stream<String> _stream = ProfileService().fotoPengguna(widget.uid);

  @override
  void didUpdateWidget(covariant AvatarUser oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.uid != widget.uid) {
      _stream = ProfileService().fotoPengguna(widget.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nama = widget.nama.trim();
    final huruf = nama.isEmpty ? '?' : nama.characters.first.toUpperCase();
    return Container(
      width: widget.ukuran,
      height: widget.ukuran,
      decoration: BoxDecoration(
        color: AppColors.cream,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.ink, width: AppTheme.garis),
      ),
      child: ClipOval(
        child: StreamBuilder<String>(
          stream: _stream,
          builder: (context, snap) {
            final foto = snap.hasError ? '' : (snap.data ?? '');
            if (foto.startsWith('http')) {
              return FotoView(foto: foto, cacheWidth: 200);
            }
            return Center(
              child: Text(
                huruf,
                style: TextStyle(
                  fontSize: widget.ukuran * 0.42,
                  fontWeight: FontWeight.w800,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}