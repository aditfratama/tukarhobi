import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/offer.dart';
import '../models/post.dart';

class PenawaranException implements Exception {
  final String pesan;
  PenawaranException(this.pesan);

  static String teks(Object e) {
    if (e is PenawaranException) return e.pesan;
    return 'Terjadi kesalahan: $e';
  }
}

class OfferService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _offers =>
      _db.collection('offers');

  Future<void> kirimPenawaran({
    required Post post,
    required String judul,
    required String deskripsi,
    String foto = '',
  }) async {
    final user = FirebaseAuth.instance.currentUser!;
    if (post.idUser == user.uid) {
      throw PenawaranException('Anda tidak bisa menawar postingan sendiri.');
    }

    final postDoc = await _db.collection('posts').doc(post.id).get();
    if ((postDoc.data()?['status'] ?? '') != 'aktif') {
      throw PenawaranException('Postingan ini sudah selesai.');
    }

    final sudah = await _offers
        .where('id_post', isEqualTo: post.id)
        .where('id_penawar', isEqualTo: user.uid)
        .get();
    final adaPending = sudah.docs.any((d) => d.data()['status'] == 'pending');
    if (adaPending) {
      throw PenawaranException(
        'Anda sudah mengirim penawaran untuk postingan ini.',
      );
    }

    final doc = _offers.doc();
    await doc.set({
      'id_offer': doc.id,
      'id_post': post.id,
      'judul_post': post.judul,
      'id_pemilik': post.idUser,
      'id_penawar': user.uid,
      'nama_penawar': user.displayName ?? user.email ?? 'Pengguna',
      'judul': judul,
      'deskripsi': deskripsi,
      'foto': foto,
      'status': 'pending',
      'tanggal_kirim': FieldValue.serverTimestamp(),
    });
  }

  // Penawaran untuk postingan milik pengguna yang sedang login.
  Stream<List<Offer>> penawaranMasuk() {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return _offers
        .where('id_pemilik', isEqualTo: uid)
        .snapshots()
        .map(_urutkan);
  }

  // Penawaran yang dikirim pengguna yang sedang login.
  Stream<List<Offer>> penawaranTerkirim() {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return _offers
        .where('id_penawar', isEqualTo: uid)
        .snapshots()
        .map(_urutkan);
  }

  List<Offer> _urutkan(QuerySnapshot<Map<String, dynamic>> snap) {
    final list = snap.docs.map(Offer.fromDoc).toList();
    list.sort((a, b) => b.tanggalKirim.compareTo(a.tanggalKirim));
    return list;
  }

  Future<void> tolak(Offer offer) async {
    final ref = _offers.doc(offer.id);
    final doc = await ref.get();
    if ((doc.data()?['status'] ?? '') != 'pending') {
      throw PenawaranException('Penawaran ini sudah diproses.');
    }
    await ref.update({'status': 'ditolak'});
  }

  Future<void> terima(Offer offer) async {
    final user = FirebaseAuth.instance.currentUser!;
    final offerRef = _offers.doc(offer.id);
    final postRef = _db.collection('posts').doc(offer.idPost);

    final offerDoc = await offerRef.get();
    if ((offerDoc.data()?['status'] ?? '') != 'pending') {
      throw PenawaranException('Penawaran ini sudah diproses.');
    }
    final postDoc = await postRef.get();
    if ((postDoc.data()?['status'] ?? '') != 'aktif') {
      throw PenawaranException('Postingan ini sudah selesai.');
    }

    final semua = await _offers.where('id_post', isEqualTo: offer.idPost).get();

    final batch = _db.batch();
    batch.update(offerRef, {'status': 'diterima'});
    batch.update(postRef, {'status': 'selesai'});
    for (final d in semua.docs) {
      if (d.id != offer.id && d.data()['status'] == 'pending') {
        batch.update(d.reference, {'status': 'ditolak'});
      }
    }
    batch.set(_db.collection('chats').doc(offer.id), {
      'id_chat': offer.id,
      'id_pemilik': user.uid,
      'id_penawar': offer.idPenawar,
      'nama_pemilik': user.displayName ?? user.email ?? 'Pengguna',
      'nama_penawar': offer.namaPenawar,
      'judul_post': offer.judulPost,
      'belum_dibaca': {user.uid: 0, offer.idPenawar: 0},
      'tanggal_dibuat': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }
}