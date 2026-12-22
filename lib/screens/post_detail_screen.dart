import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/post.dart';
import '../theme/app_theme.dart';
import '../utils/waktu.dart';
import '../widgets/avatar_user.dart';
import '../widgets/back_circle.dart';
import '../widgets/foto_view.dart';
import '../widgets/neo_box.dart';
import '../widgets/page_background.dart';
import '../widgets/rating_ringkas.dart';
import 'offer_form_screen.dart';
import 'public_profile_screen.dart';

class PostDetailScreen extends StatelessWidget {
  final Post post;
  const PostDetailScreen({super.key, required this.post});

  Widget _baris(IconData ikon, String judul, String isi) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.ink, width: 2),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: AppColors.peach,
                shape: BoxShape.circle,
              ),
              child: Icon(ikon, color: AppColors.ink),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isi.isEmpty ? '-' : isi,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kartuPemilik(BuildContext context) {
    return NeoBox(
      color: AppColors.sky,
      radius: 24,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PublicProfileScreen(
            uid: post.idUser,
            nama: post.namaPemilik,
          ),
        ),
      ),
      child: Row(
        children: [
          AvatarUser(uid: post.idUser, nama: post.namaPemilik, ukuran: 54),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pemilik barang',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                Text(
                  post.namaPemilik,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                RatingRingkas(uid: post.idUser, pill: false),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, size: 28),
        ],
      ),
    );
  }

  Widget _catatan(String teks) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: AppColors.ink, width: 2),
      ),
      child: Text(
        teks,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final milikSendiri = post.idUser == uid;
    final aktif = post.status == 'aktif';

    Widget aksi;
    if (milikSendiri) {
      aksi = _catatan('Ini postingan Anda.');
    } else if (!aktif) {
      aksi = _catatan('Postingan ini sudah selesai.');
    } else {
      aksi = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          boxShadow: const [
            BoxShadow(color: AppColors.peach, offset: Offset(0, 6)),
          ],
        ),
        child: FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(60)),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => OfferFormScreen(post: post)),
          ),
          icon: const Icon(Icons.swap_horiz_rounded),
          label: const Text('Tawar'),
        ),
      );
    }

    return Scaffold(
      body: PageBackground(
        color: AppColors.cream,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    const BackCircle(),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Text(
                        'Detail Postingan',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 24, 24),
                  children: [
                    NeoBox(
                      color: const Color(0xFFE0E0E0),
                      radius: 28,
                      padding: EdgeInsets.zero,
                      child: FotoView(
                        foto: post.foto,
                        height: 240,
                        width: double.infinity,
                        radius: 25,
                        ikonSize: 72,
                      ),
                    ),
                    const SizedBox(height: 18),
                    NeoBox(
                      color: Colors.white,
                      radius: 24,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            post.judul,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${post.namaPemilik} • ${waktuLalu(post.tanggalPosting)}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    _kartuPemilik(context),
                    const SizedBox(height: 18),
                    _baris(
                      Icons.description_outlined,
                      'Deskripsi',
                      post.deskripsi,
                    ),
                    _baris(
                      Icons.inventory_2_outlined,
                      'Barang yang dicari',
                      post.barangDicari,
                    ),
                    _baris(Icons.insights_outlined, 'Status', post.status),
                    const SizedBox(height: 8),
                    aksi,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}