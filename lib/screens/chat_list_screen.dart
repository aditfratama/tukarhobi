import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/chat.dart';
import '../services/chat_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animasi_masuk.dart';
import '../widgets/avatar_user.dart';
import '../widgets/neo_box.dart';
import '../widgets/page_header.dart';
import 'chat_room_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  late final Stream<List<Chat>> _stream = ChatService().daftarChat();

  Widget _kartu(Chat c, int i, String uid) {
    final nama = c.namaLawan(uid);
    final idLawan = uid == c.idPemilik ? c.idPenawar : c.idPemilik;
    final warna = AppColors.kartu[i % AppColors.kartu.length];

    return Padding(
      padding: const EdgeInsets.only(bottom: 18, right: 4),
      child: NeoBox(
        color: warna,
        radius: 28,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => ChatRoomScreen(chat: c)),
        ),
        child: Row(
          children: [
            AvatarUser(uid: idLawan, nama: nama, ukuran: 58),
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
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tukar: ${c.judulPost}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    c.pesanTerakhir.isEmpty
                        ? 'Belum ada pesan. Sapa duluan!'
                        : c.pesanTerakhir,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.6),
              ),
              child: const Icon(Icons.chevron_right_rounded, size: 26),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const PageHeader(
              title: 'Chat',
              subtitle: 'Ngobrol dengan teman tukarmu.',
              icon: Icons.chat_bubble_outline_rounded,
            ),
            Expanded(
              child: StreamBuilder<List<Chat>>(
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
                  final list = snapshot.data!;
                  if (list.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Belum ada chat.\nChat terbuka setelah penawaran diterima.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: list.length,
                    itemBuilder: (context, i) => AnimasiMasuk(
                      key: ValueKey(list[i].id),
                      delay: Duration(milliseconds: 60 * (i < 6 ? i : 0)),
                      child: _kartu(list[i], i, uid),
                    ),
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