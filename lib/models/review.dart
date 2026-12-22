import 'package:cloud_firestore/cloud_firestore.dart';

class Review {
  final String id;
  final String idOffer;
  final String idPenilai;
  final String namaPenilai;
  final String idDinilai;
  final int bintang;
  final String komentar;
  final DateTime tanggal;

  Review({
    required this.id,
    required this.idOffer,
    required this.idPenilai,
    required this.namaPenilai,
    required this.idDinilai,
    required this.bintang,
    required this.komentar,
    required this.tanggal,
  });

  factory Review.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final ts = d['tanggal'];
    final b = d['bintang'];
    return Review(
      id: doc.id,
      idOffer: d['id_offer'] ?? '',
      idPenilai: d['id_penilai'] ?? '',
      namaPenilai: d['nama_penilai'] ?? 'Pengguna',
      idDinilai: d['id_dinilai'] ?? '',
      bintang: b is num ? b.toInt().clamp(1, 5).toInt() : 1,
      komentar: d['komentar'] ?? '',
      tanggal: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }
}