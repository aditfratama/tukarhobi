import 'package:flutter/material.dart';
import '../models/offer.dart';
import '../services/offer_service.dart';
import '../theme/app_theme.dart';
import '../utils/waktu.dart';
import '../widgets/animasi_masuk.dart';
import '../widgets/avatar_user.dart';
import '../widgets/foto_view.dart';
import '../widgets/neo_box.dart';
import '../widgets/neo_segment.dart';
import '../widgets/page_header.dart';
import '../widgets/rating_ringkas.dart';
import 'foto_penuh_screen.dart';
import 'public_profile_screen.dart';

class OffersScreen extends StatefulWidget {
  const OffersScreen({super.key});

  @override
  State<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends State<OffersScreen> {
  final _service = OfferService();
  late final Stream<List<Offer>> _masuk = _service.penawaranMasuk();
  late final Stream<List<Offer>> _terkirim = _service.penawaranTerkirim();
  int _tab = 0;

  void _info(String teks) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _terima(Offer o) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Terima penawaran?'),
        content: Text(
          'Postingan "${o.judulPost}" akan ditandai selesai dan penawaran '
              'lain untuk postingan ini otomatis ditolak.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Terima'),
          ),
        ],
      ),
    );
    if (ya != true) return;
    try {
      await _service.terima(o);
      _info('Penawaran diterima. Ruang chat sudah disiapkan.');
    } catch (e) {
      _info(PenawaranException.teks(e));
    }
  }

  Future<void> _tolak(Offer o) async {
    try {
      await _service.tolak(o);
      _info('Penawaran ditolak.');
    } catch (e) {
      _info(PenawaranException.teks(e));
    }
  }

  Widget _daftar(Stream<List<Offer>> stream, {required bool masuk}) {
    return StreamBuilder<List<Offer>>(
      stream: stream,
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
        final list = snapshot.data!;
        if (list.isEmpty) {
          return Center(
            child: Text(
              masuk
                  ? 'Belum ada penawaran masuk.'
                  : 'Anda belum mengirim penawaran.',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          itemCount: list.length,
          itemBuilder: (context, i) => AnimasiMasuk(
            key: ValueKey('${masuk}_${list[i].id}'),
            delay: Duration(milliseconds: 60 * (i < 6 ? i : 0)),
            child: masuk ? _kartuMasuk(list[i]) : _kartuTerkirim(list[i]),
          ),
        );
      },
    );
  }

  // Foto barang yang ditawarkan. Ketuk untuk melihat layar penuh.
  Widget _fotoBarang(String foto) {
    final ada = foto.startsWith('http');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Barang yang ditawarkan',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: ada
              ? () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => FotoPenuhScreen(foto: foto),
            ),
          )
              : null,
          child: Container(
            height: ada ? 180 : 64,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.ink, width: AppTheme.garis),
            ),
            child: ada
                ? Stack(
              children: [
                Positioned.fill(
                  child: FotoView(foto: foto, radius: 15.5),
                ),
                Positioned(
                  right: 8,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.ink, width: 2),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.zoom_in_rounded, size: 16),
                        SizedBox(width: 4),
                        Text(
                          'Lihat',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
                : const Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.image_not_supported_outlined),
                  SizedBox(width: 8),
                  Text(
                    'Tanpa foto',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoWaktu(String teks) {
    return Row(
      children: [
        const Icon(Icons.access_time, size: 15),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            teks,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _kotakDeskripsi(String teks) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFE3DAFF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(teks, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }

  // Baris penawar: foto, nama, waktu, dan rating. Ketuk untuk membuka profilnya.
  Widget _barisPenawar(Offer o) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PublicProfileScreen(
            uid: o.idPenawar,
            nama: o.namaPenawar,
          ),
        ),
      ),
      child: Row(
        children: [
          AvatarUser(uid: o.idPenawar, nama: o.namaPenawar, ukuran: 40),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${o.namaPenawar} • ${waktuLalu(o.tanggalKirim)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                RatingRingkas(uid: o.idPenawar, pill: false),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }

  Widget _kartuMasuk(Offer o) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18, right: 4),
      child: NeoBox(
        color: Colors.white,
        radius: 24,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    o.judul,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _StatusChip(o.status),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Untuk postingan: ${o.judulPost}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            _barisPenawar(o),
            const SizedBox(height: 12),
            _fotoBarang(o.foto),
            const SizedBox(height: 12),
            _kotakDeskripsi(o.deskripsi),
            if (o.status == 'pending') ...[
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => _tolak(o),
                    child: const Text('Tolak'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => _terima(o),
                    child: const Text('Terima'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _kartuTerkirim(Offer o) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18, right: 4),
      child: NeoBox(
        color: Colors.white,
        radius: 24,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    o.judulPost,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _StatusChip(o.status),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Penawaran saya: ${o.judul}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            _infoWaktu(waktuLalu(o.tanggalKirim)),
            const SizedBox(height: 12),
            _fotoBarang(o.foto),
            const SizedBox(height: 12),
            _kotakDeskripsi(o.deskripsi),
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
              title: 'Penawaran',
              subtitle: 'Kelola penawaran tukar barang hobimu.',
              icon: Icons.local_offer_outlined,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: NeoSegment(
                labels: const ['Masuk', 'Terkirim'],
                index: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: [
                  _daftar(_masuk, masuk: true),
                  _daftar(_terkirim, masuk: false),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip(this.status);

  @override
  Widget build(BuildContext context) {
    Color warna;
    switch (status) {
      case 'diterima':
        warna = AppColors.lime;
        break;
      case 'ditolak':
        warna = AppColors.coral;
        break;
      default:
        warna = AppColors.peach;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.ink, width: 2),
      ),
      child: Text(
        status,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
      ),
    );
  }
}