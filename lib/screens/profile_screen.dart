import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/auth_service.dart';
import '../services/post_service.dart';
import '../services/profile_service.dart';
import '../theme/app_theme.dart';
import '../utils/foto_helper.dart';
import '../widgets/foto_view.dart';
import '../widgets/animasi_masuk.dart';
import '../widgets/neo_box.dart';
import '../widgets/page_header.dart';
import 'edit_post_screen.dart';
import 'post_detail_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _postService = PostService();
  final _profileService = ProfileService();
  late final Stream<List<Post>> _posts = _postService.postinganSaya();
  late final Stream<String> _foto = _profileService.fotoProfil();

  void _info(String teks) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _gantiFotoProfil(bool adaFoto) async {
    final url = await FotoHelper.pilihDanUnggah(context, bisaHapus: adaFoto);
    if (url == null) return;
    try {
      await _profileService.ubahFotoProfil(url);
      _info(url.isEmpty ? 'Foto profil dihapus.' : 'Foto profil diperbarui.');
    } catch (e) {
      _info('Gagal menyimpan foto profil: $e');
    }
  }

  Future<void> _ubah(Post p) async {
    final hasil = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EditPostScreen(post: p)),
    );
    if (hasil == true) _info('Postingan diperbarui.');
  }

  Future<void> _hapus(Post p) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus postingan?'),
        content: Text(
          '"${p.judul}" akan dihapus permanen. Penawaran yang masih menunggu '
              'untuk postingan ini otomatis ditolak.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ya != true) return;
    try {
      await _postService.hapusPostingan(p);
      _info('Postingan dihapus.');
    } catch (e) {
      _info(PostException.teks(e));
    }
  }

  Future<void> _keluar() async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (ya == true) await AuthService().logout();
  }

  Widget _avatar(String foto) {
    final ada = foto.startsWith('http');
    return GestureDetector(
      onTap: () => _gantiFotoProfil(ada),
      child: SizedBox(
        width: 112,
        height: 112,
        child: Stack(
          children: [
            Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.lilac,
                border: Border.all(color: AppColors.ink, width: AppTheme.garis),
                boxShadow: const [
                  BoxShadow(color: AppColors.ink, offset: Offset(3, 3)),
                ],
              ),
              child: ClipOval(
                child: ada
                    ? FotoView(foto: foto, cacheWidth: 300)
                    : const Icon(
                  Icons.person_rounded,
                  size: 56,
                  color: AppColors.ink,
                ),
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.ink,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.photo_camera_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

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

  Widget _kartuProfil(List<Post> posts) {
    final user = FirebaseAuth.instance.currentUser;
    final aktif = posts.where((p) => p.status == 'aktif').length;
    final selesai = posts.where((p) => p.status == 'selesai').length;
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: NeoBox(
        color: Colors.white,
        radius: 28,
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
        child: Column(
          children: [
            StreamBuilder<String>(
              stream: _foto,
              builder: (context, snap) => _avatar(snap.data ?? ''),
            ),
            const SizedBox(height: 12),
            Text(
              user?.displayName ?? 'Pengguna',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            Text(
              user?.email ?? '',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _pil('${posts.length} postingan', AppColors.sky),
                _pil('$aktif aktif', AppColors.lime),
                _pil('$selesai selesai', AppColors.peach),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chipStatus(String status) {
    final selesai = status == 'selesai';
    return _pil(status, selesai ? AppColors.peach : AppColors.lime);
  }

  Widget _itemPost(Post p) {
    final selesai = p.status == 'selesai';
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, right: 4),
      child: NeoBox(
        color: Colors.white,
        radius: 24,
        padding: const EdgeInsets.all(10),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => PostDetailScreen(post: p)),
        ),
        child: Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.ink, width: AppTheme.garis),
              ),
              child: FotoView(foto: p.foto, radius: 15, cacheWidth: 200),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.judul,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Dicari: ${p.barangDicari}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _chipStatus(p.status),
                ],
              ),
            ),
            if (selesai)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.lock_outline_rounded),
              )
            else
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (v) {
                  if (v == 'ubah') {
                    _ubah(p);
                  } else {
                    _hapus(p);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'ubah',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined),
                        SizedBox(width: 10),
                        Text('Ubah'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'hapus',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline),
                        SizedBox(width: 10),
                        Text('Hapus'),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const PageHeader(
              title: 'Profil',
              subtitle: 'Atur akunmu dan kelola postinganmu.',
              icon: Icons.person_outline_rounded,
            ),
            Expanded(
              child: StreamBuilder<List<Post>>(
                stream: _posts,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Gagal memuat data:\n${snapshot.error}',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final posts = snapshot.data!;
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    children: [
                      AnimasiMasuk(child: _kartuProfil(posts)),
                      const SizedBox(height: 24),
                      const Text(
                        'Postingan Saya',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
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
                      const SizedBox(height: 14),
                      if (posts.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(right: 4),
                          child: NeoBox(
                            color: Colors.white,
                            radius: 24,
                            child: Text(
                              'Belum ada postingan.\nKetuk menu Posting untuk memulai.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        )
                      else
                        ...posts.indexed.map(
                              (e) => AnimasiMasuk(
                            key: ValueKey(e.$2.id),
                            delay: Duration(
                              milliseconds: 60 * (e.$1 < 6 ? e.$1 : 0),
                            ),
                            child: _itemPost(e.$2),
                          ),
                        ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _keluar,
                        icon: const Icon(Icons.logout_rounded),
                        label: const Text('Keluar'),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}