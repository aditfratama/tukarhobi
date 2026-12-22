import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Alamat foto profil milik pengguna mana pun (kosong kalau belum ada).
  Stream<String> fotoPengguna(String uid) {
    return _db.collection('users').doc(uid).snapshots().map(
          (s) => (s.data()?['foto_profil'] ?? '') as String,
    );
  }

  // Foto profil pengguna yang sedang login.
  Stream<String> fotoProfil() {
    return fotoPengguna(FirebaseAuth.instance.currentUser!.uid);
  }

  // Data akun (nama, tanggal daftar, dan lain-lain) milik pengguna mana pun.
  Stream<Map<String, dynamic>> dataPengguna(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((s) => s.data() ?? <String, dynamic>{});
  }

  Future<void> ubahFotoProfil(String url) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await _db
        .collection('users')
        .doc(uid)
        .set({'foto_profil': url}, SetOptions(merge: true));
  }
}