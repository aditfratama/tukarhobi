import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/post.dart';
import '../models/review.dart';
import '../services/post_service.dart';
import '../services/profile_service.dart';
import '../services/review_service.dart';
import '../theme/app_theme.dart';
import '../utils/waktu.dart';
import '../widgets/animasi_masuk.dart';
import '../widgets/avatar_user.dart';
import '../widgets/back_circle.dart';
import '../widgets/neo_box.dart';
import '../widgets/page_background.dart';
import '../widgets/post_card.dart';
import '../widgets/rating_bintang.dart';

const _bulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

// Profil seseorang yang bisa dilihat pengguna lain.
class PublicProfileScreen extends StatefulWidget {
  final String uid;
  final String nama;
  const PublicProfileScreen({super.key, required this.uid, required this.nama});

  @override
  State<PublicProfileScreen> createState() => _PublicProfileScreenState();
}

class _PublicProfileScreenState extends State<PublicProfileScreen> {
  late final Stream<Map<String, dynamic>> _data =
  ProfileService().dataPengguna(widget.uid);
  late final Stream<List<Post>> _posts =
  PostService().postinganUser(widget.uid);
  late final Stream<List<Review>> _ulasan =
  ReviewService().ulasanUntuk(widget.uid);

  Widget _pil(String teks, Color warna) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.ink, width: 2),
      ),
      child: Text(
        teks,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
      ),
    );
  }

  Widget _judul(String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            teks,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Container(
            width: 90,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kosong(String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, right: 4),
      child: NeoBox(
        color: Colors.white,
        radius: 24,
        child: Text(
          teks,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _kartuProfil(RingkasanRating r, int aktif, int selesai) {
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: NeoBox(
        color: Colors.white,
        radius: 28,
        padding: const EdgeInsets.fromLTRB(16, 22, 16, 18),
        child: Column(
          children: [
            AvatarUser(uid: widget.uid, nama: widget.nama, ukuran: 104),
            const SizedBox(height: 12),
            StreamBuilder<Map<String, dynamic>>(
              stream: _data,
              builder: (context, snap) {
                final d = snap.data ?? <String, dynamic>{};
                final nama = '${d['nama'] ?? widget.nama}';
                final ts = d['tanggal_daftar'];
                final gabung = ts is Timestamp ? ts.toDate() : null;
                return Column(
                  children: [
                    Text(
                      nama.isEmpty ? 'Pengguna' : nama,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (gabung != null)
                      Text(
                        'Bergabung ${_bulan[gabung.month - 1]} ${gabung.year}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black54,
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 14),
            if (r.jumlah == 0)
              const Text(
                'Belum ada rating',
                style: TextStyle(fontWeight: FontWeight.w700),
              )
            else
              Column(
                children: [
                  RatingBintang(nilai: r.rata, ukuran: 30),
                  const SizedBox(height: 4),
                  Text(
                    '${r.rata.toStringAsFixed(1)} dari 5 • ${r.jumlah} ulasan',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _pil('$aktif aktif', AppColors.lime),
                _pil('$selesai selesai', AppColors.peach),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _kartuUlasan(Review r) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, right: 4),
      child: NeoBox(
        color: Colors.white,
        radius: 24,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AvatarUser(uid: r.idPenilai, nama: r.namaPenilai, ukuran: 44),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.namaPenilai,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Row(
                        children: [
                          RatingBintang(
                            nilai: r.bintang.toDouble(),
                            ukuran: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            waktuLalu(r.tanggal),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (r.komentar.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3DAFF),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  r.komentar,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _isi(List<Post> posts, List<Review> ulasan) {
    final aktif = posts.where((p) => p.status == 'aktif').toList();
    final selesai = posts.where((p) => p.status == 'selesai').length;
    final ringkas = ReviewService.hitung(ulasan);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 24, 24),
      children: [
        AnimasiMasuk(child: _kartuProfil(ringkas, aktif.length, selesai)),
        const SizedBox(height: 24),
        _judul('Postingan Aktif'),
        if (aktif.isEmpty)
          _kosong('Belum ada postingan aktif.')
        else
          ...aktif.map((p) => PostCard(post: p)),
        const SizedBox(height: 12),
        _judul('Ulasan (${ulasan.length})'),
        if (ulasan.isEmpty)
          _kosong('Belum ada ulasan.')
        else
          ...ulasan.map(_kartuUlasan),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageBackground(
        color: AppColors.sky,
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
                        'Profil',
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
                child: StreamBuilder<List<Post>>(
                  stream: _posts,
                  builder: (context, snapPost) {
                    return StreamBuilder<List<Review>>(
                      stream: _ulasan,
                      builder: (context, snapUlasan) {
                        if (snapPost.hasError || snapUlasan.hasError) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                'Gagal memuat data:\n'
                                    '${snapPost.error ?? snapUlasan.error}',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          );
                        }
                        if (!snapPost.hasData || !snapUlasan.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        return _isi(snapPost.data!, snapUlasan.data!);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}