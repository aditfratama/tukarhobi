import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/review.dart';

class ReviewException implements Exception {
  final String pesan;
  ReviewException(this.pesan);

  static String teks(Object e) =>
      e is ReviewException ? e.pesan : 'Terjadi kesalahan: $e';
}

class RingkasanRating {
  final double rata;
  final int jumlah;
  const RingkasanRating(this.rata, this.jumlah);
}

class ReviewService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _reviews =>
      _db.collection('reviews');

  // Semua ulasan yang diterima seorang pengguna, terbaru di atas.
  Stream<List<Review>> ulasanUntuk(String uid) {
    return _reviews.where('id_dinilai', isEqualTo: uid).snapshots().map((snap) {
      final list = snap.docs.map(Review.fromDoc).toList();
      list.sort((a, b) => b.tanggal.compareTo(a.tanggal));
      return list;
    });
  }

  static RingkasanRating hitung(List<Review> list) {
    if (list.isEmpty) return const RingkasanRating(0, 0);
    final total = list.fold<int>(0, (a, r) => a + r.bintang);
    return RingkasanRating(total / list.length, list.length);
  }

  Stream<RingkasanRating> ringkasan(String uid) =>
      ulasanUntuk(uid).map(hitung);

  // Rating yang sudah saya berikan untuk satu tukar (null kalau belum).
  Stream<Review?> ulasanSaya(String idOffer) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    return _reviews
        .doc('${idOffer}_$uid')
        .snapshots()
        .map((s) => s.exists ? Review.fromDoc(s) : null);
  }

  Future<void> beriRating({
    required String idOffer,
    required String idDinilai,
    required int bintang,
    required String komentar,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw ReviewException('Anda belum masuk.');
    if (bintang < 1 || bintang > 5) {
      throw ReviewException('Pilih 1 sampai 5 bintang.');
    }
    if (idDinilai == user.uid) {
      throw ReviewException('Anda tidak bisa menilai diri sendiri.');
    }

    final offerDoc = await _db.collection('offers').doc(idOffer).get();
    final o = offerDoc.data();
    if (o == null || o['status'] != 'diterima') {
      throw ReviewException(
        'Rating hanya bisa diberikan untuk tukar yang sudah diterima.',
      );
    }
    final pihak = <dynamic>{o['id_pemilik'], o['id_penawar']};
    if (!pihak.contains(user.uid) || !pihak.contains(idDinilai)) {
      throw ReviewException('Anda bukan bagian dari tukar ini.');
    }

    final ref = _reviews.doc('${idOffer}_${user.uid}');
    final ada = await ref.get();
    if (ada.exists) {
      throw ReviewException('Anda sudah memberi rating untuk tukar ini.');
    }

    await ref.set({
      'id_review': ref.id,
      'id_offer': idOffer,
      'id_penilai': user.uid,
      'nama_penilai': user.displayName ?? user.email ?? 'Pengguna',
      'id_dinilai': idDinilai,
      'bintang': bintang,
      'komentar': komentar,
      'tanggal': FieldValue.serverTimestamp(),
    });
  }
}