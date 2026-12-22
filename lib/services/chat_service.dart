import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/chat.dart';
import '../models/message.dart';

class ChatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Semua chat yang melibatkan pengguna yang sedang login.
  Stream<List<Chat>> daftarChat() {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return _db
        .collection('chats')
        .where(
      Filter.or(
        Filter('id_pemilik', isEqualTo: uid),
        Filter('id_penawar', isEqualTo: uid),
      ),
    )
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(Chat.fromDoc).toList();
      list.sort((a, b) => b.waktuTerakhir.compareTo(a.waktuTerakhir));
      return list;
    });
  }

  // Pesan dalam satu ruang chat, urut dari yang terlama.
  Stream<List<Message>> pesan(String chatId) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('waktu_kirim')
        .snapshots()
        .map((snap) => snap.docs.map(Message.fromDoc).toList());
  }

  Future<void> kirimPesan({
    required String chatId,
    required String idLawan,
    required String isi,
  }) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final chatRef = _db.collection('chats').doc(chatId);
    final msgRef = chatRef.collection('messages').doc();

    final batch = _db.batch();
    batch.set(msgRef, {
      'id_pesan': msgRef.id,
      'id_pengirim': uid,
      'isi_pesan': isi,
      'waktu_kirim': FieldValue.serverTimestamp(),
    });
    batch.update(chatRef, {
      'pesan_terakhir': isi,
      'waktu_terakhir': FieldValue.serverTimestamp(),
      'belum_dibaca.$idLawan': FieldValue.increment(1),
    });
    await batch.commit();
  }

  // Menandai semua pesan di chat ini sudah dibaca oleh pengguna yang login.
  Future<void> tandaiDibaca(String chatId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      await _db
          .collection('chats')
          .doc(chatId)
          .update({'belum_dibaca.$uid': 0});
    } catch (_) {}
  }
}