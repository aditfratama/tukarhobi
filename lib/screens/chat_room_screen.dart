import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/chat.dart';
import '../models/message.dart';
import '../models/review.dart';
import '../services/chat_service.dart';
import '../services/review_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animasi_masuk.dart';
import '../widgets/avatar_user.dart';
import '../widgets/back_circle.dart';
import '../widgets/form_rating_sheet.dart';
import '../widgets/page_background.dart';
import '../widgets/rating_bintang.dart';
import 'public_profile_screen.dart';

class ChatRoomScreen extends StatefulWidget {
  final Chat chat;
  const ChatRoomScreen({super.key, required this.chat});

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen>
    with WidgetsBindingObserver {
  final _service = ChatService();
  final _c = TextEditingController();
  late final Stream<List<Message>> _stream = _service.pesan(widget.chat.id);
  late final Stream<Review?> _ratingSaya =
  ReviewService().ulasanSaya(widget.chat.id);
  String? _idTerakhirDitandai;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _service.tandaiDibaca(widget.chat.id);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _service.tandaiDibaca(widget.chat.id);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _c.dispose();
    super.dispose();
  }

  Future<void> _kirimPesan(String idLawan) async {
    final teks = _c.text.trim();
    if (teks.isEmpty) return;
    _c.clear();
    try {
      await _service.kirimPesan(
        chatId: widget.chat.id,
        idLawan: idLawan,
        isi: teks,
      );
    } catch (e) {
      if (!mounted) return;
      _c.text = teks;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengirim pesan: $e')),
      );
    }
  }

  String _jam(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  void _bukaProfil(String idLawan, String nama) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PublicProfileScreen(uid: idLawan, nama: nama),
      ),
    );
  }

  // Tombol beri rating, atau rating yang sudah diberikan.
  Widget _bannerRating(String idLawan, String nama) {
    return StreamBuilder<Review?>(
      stream: _ratingSaya,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const SizedBox(height: 6);
        }
        final r = snap.data;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
          child: Align(
            alignment: Alignment.centerLeft,
            child: r == null
                ? FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 42),
              ),
              onPressed: () => FormRatingSheet.tampilkan(
                context,
                idOffer: widget.chat.id,
                idDinilai: idLawan,
                namaDinilai: nama,
              ),
              icon: const Icon(Icons.star_rounded, color: warnaBintang),
              label: Text('Beri rating untuk $nama'),
            )
                : Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: AppColors.ink, width: 2),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RatingBintang(nilai: r.bintang.toDouble(), ukuran: 18),
                  const SizedBox(width: 8),
                  const Text(
                    'Ratingmu terkirim',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _gelembung(Message m, bool saya) {
    return Align(
      alignment: saya ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12, right: 3),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: saya ? AppColors.lime : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(saya ? 20 : 4),
            bottomRight: Radius.circular(saya ? 4 : 20),
          ),
          border: Border.all(color: AppColors.ink, width: 2),
          boxShadow: const [
            BoxShadow(color: AppColors.ink, offset: Offset(2, 2)),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment:
          saya ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              m.isi,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Text(
              _jam(m.waktu),
              style: const TextStyle(fontSize: 11, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final nama = widget.chat.namaLawan(uid);
    final idLawan = uid == widget.chat.idPemilik
        ? widget.chat.idPenawar
        : widget.chat.idPemilik;

    return Scaffold(
      body: PageBackground(
        color: AppColors.lilac,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    const BackCircle(),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _bukaProfil(idLawan, nama),
                        child: Row(
                          children: [
                            AvatarUser(uid: idLawan, nama: nama, ukuran: 46),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    nama,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    'Tukar: ${widget.chat.judulPost}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _bannerRating(idLawan, nama),
              Expanded(
                child: StreamBuilder<List<Message>>(
                  stream: _stream,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'Gagal memuat pesan:\n${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final pesan = snapshot.data!;
                    if (pesan.isEmpty) {
                      return const Center(
                        child: Text(
                          'Belum ada pesan. Sapa dulu!',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      );
                    }

                    // Pesan baru dari lawan saat ruang ini terbuka: tandai dibaca.
                    final terakhir = pesan.last;
                    final status = WidgetsBinding.instance.lifecycleState;
                    final tampil =
                        status == null || status == AppLifecycleState.resumed;
                    if (terakhir.idPengirim != uid &&
                        terakhir.id != _idTerakhirDitandai &&
                        tampil) {
                      _idTerakhirDitandai = terakhir.id;
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) _service.tandaiDibaca(widget.chat.id);
                      });
                    }

                    return ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      itemCount: pesan.length,
                      itemBuilder: (context, i) {
                        final m = pesan[pesan.length - 1 - i];
                        final saya = m.idPengirim == uid;
                        return AnimasiMasuk(
                          key: ValueKey(m.id),
                          dari: Offset(saya ? 0.2 : -0.2, 0),
                          child: _gelembung(m, saya),
                        );
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _c,
                        minLines: 1,
                        maxLines: 4,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'Tulis pesan...',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () => _kirimPesan(idLawan),
                      child: Container(
                        width: 54,
                        height: 54,
                        decoration: const BoxDecoration(
                          color: AppColors.ink,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.send_rounded, color: Colors.white),
                      ),
                    ),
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