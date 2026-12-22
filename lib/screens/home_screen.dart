import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/post_service.dart';
import '../widgets/animasi_masuk.dart';
import '../widgets/neo_search_field.dart';
import '../widgets/page_header.dart';
import '../widgets/post_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Stream<List<Post>> _stream = PostService().postinganBeranda();
  final _cariC = TextEditingController();
  String _kata = '';

  @override
  void dispose() {
    _cariC.dispose();
    super.dispose();
  }

  // Semua kata yang diketik harus ada di judul, deskripsi,
  // barang yang dicari, atau nama pemilik.
  List<Post> _saring(List<Post> semua) {
    final kata = _kata
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((k) => k.isNotEmpty)
        .toList();
    if (kata.isEmpty) return semua;
    return semua.where((p) {
      final gudang =
      '${p.judul} ${p.deskripsi} ${p.barangDicari} ${p.namaPemilik}'
          .toLowerCase();
      return kata.every((k) => gudang.contains(k));
    }).toList();
  }

  Widget _kosong(IconData ikon, String teks) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 56),
            const SizedBox(height: 12),
            Text(
              teks,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mencari = _kata.trim().isNotEmpty;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const PageHeader(
              title: 'TukarHobi',
              subtitle: 'Temukan hobimu, mulai sekarang!',
              icon: Icons.star_outline_rounded,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 24, 12),
              child: NeoSearchField(
                controller: _cariC,
                hint: 'Cari hotwheels, kaset, kartu...',
                onChanged: (v) => setState(() => _kata = v),
                onClear: () {
                  _cariC.clear();
                  setState(() => _kata = '');
                },
              ),
            ),
            Expanded(
              child: StreamBuilder<List<Post>>(
                stream: _stream,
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
                  final semua = snapshot.data!;
                  if (semua.isEmpty) {
                    return _kosong(
                      Icons.inbox_outlined,
                      'Belum ada postingan dari pengguna lain.',
                    );
                  }
                  final hasil = _saring(semua);
                  if (hasil.isEmpty) {
                    return _kosong(
                      Icons.search_off_rounded,
                      'Tidak ada hasil untuk "${_kata.trim()}".\nCoba kata lain ya.',
                    );
                  }
                  return Column(
                    children: [
                      if (mencari)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '${hasil.length} hasil untuk "${_kata.trim()}"',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      Expanded(
                        child: ListView.builder(
                          keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                          itemCount: hasil.length,
                          itemBuilder: (context, i) => AnimasiMasuk(
                            key: ValueKey(hasil[i].id),
                            delay: Duration(
                              milliseconds: 60 * (i < 6 ? i : 0),
                            ),
                            child: PostCard(post: hasil[i]),
                          ),
                        ),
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