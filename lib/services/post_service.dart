import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/post.dart';

class PostException implements Exception {
  final String pesan;
  PostException(this.pesan);

  static String teks(Object e) =>
      e is PostException ? e.pesan : 'Terjadi kesalahan: $e';
}

class PostService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _posts => _db.collection('posts');

  Future<void> buatPostingan({
    required String judul,
    required String deskripsi,
    required String barangDicari,
    String foto = '',
  }) async {
    final user = FirebaseAuth.instance.currentUser!;
    final doc = _posts.doc();
    await doc.set({
      'id_post': doc.id,
      'id_user': user.uid,
      'nama_pemilik': user.displayName ?? user.email ?? 'Pengguna',
      'judul': judul,
      'deskripsi': deskripsi,
      'foto': foto,
      'barang_dicari': barangDicari,
      'status': 'aktif',
      'tanggal_posting': FieldValue.serverTimestamp(),
    });
  }

  // Beranda: postingan aktif milik pengguna lain, terbaru di atas.
  Stream<List<Post>> postinganBeranda() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return _posts
        .orderBy('tanggal_posting', descending: true)
        .limit(100)
        .snapshots()
        .map((snap) => snap.docs
        .map(Post.fromDoc)
        .where((p) => p.status == 'aktif' && p.idUser != uid)
        .toList());
  }

  // Profil: semua postingan milik pengguna yang sedang login.
  Stream<List<Post>> postinganSaya() {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return _posts.where('id_user', isEqualTo: uid).snapshots().map((snap) {
      final list = snap.docs.map(Post.fromDoc).toList();
      list.sort((a, b) => b.tanggalPosting.compareTo(a.tanggalPosting));
      return list;
    });
  }
  // Postingan milik pengguna mana pun (untuk profil publik).
  Stream<List<Post>> postinganUser(String uid) {
    return _posts.where('id_user', isEqualTo: uid).snapshots().map((snap) {
      final list = snap.docs.map(Post.fromDoc).toList();
      list.sort((a, b) => b.tanggalPosting.compareTo(a.tanggalPosting));
      return list;
    });
  }
  // Memastikan postingan milik sendiri dan masih aktif.
  Future<DocumentReference<Map<String, dynamic>>> _siapkan(Post post) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || post.idUser != user.uid) {
      throw PostException('Anda hanya bisa mengubah postingan milik sendiri.');
    }
    final ref = _posts.doc(post.id);
    final doc = await ref.get();
    if (!doc.exists) {
      throw PostException('Postingan tidak ditemukan.');
    }
    if ((doc.data()?['status'] ?? '') != 'aktif') {
      throw PostException(
        'Postingan yang sudah selesai tidak bisa diubah atau dihapus '
            'karena menjadi riwayat tukar.',
      );
    }
    return ref;
  }

  Future<void> perbaruiPostingan({
    required Post post,
    required String judul,
    required String deskripsi,
    required String barangDicari,
    required String foto,
  }) async {
    final ref = await _siapkan(post);
    final penawaran =
    await _db.collection('offers').where('id_post', isEqualTo: post.id).get();

    final batch = _db.batch();
    batch.update(ref, {
      'judul': judul,
      'deskripsi': deskripsi,
      'barang_dicari': barangDicari,
      'foto': foto,
    });
    // Judul postingan pada penawaran ikut diperbarui.
    for (final o in penawaran.docs) {
      batch.update(o.reference, {'judul_post': judul});
    }
    await batch.commit();
  }

  Future<void> hapusPostingan(Post post) async {
    final ref = await _siapkan(post);
    final penawaran =
    await _db.collection('offers').where('id_post', isEqualTo: post.id).get();

    final batch = _db.batch();
    // Penawaran yang masih menunggu otomatis ditolak.
    for (final o in penawaran.docs) {
      if (o.data()['status'] == 'pending') {
        batch.update(o.reference, {'status': 'ditolak'});
      }
    }
    batch.delete(ref);
    await batch.commit();
  }
}