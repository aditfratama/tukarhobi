import 'package:cloud_firestore/cloud_firestore.dart';

class Offer {
  final String id;
  final String idPost;
  final String judulPost;
  final String idPemilik;
  final String idPenawar;
  final String namaPenawar;
  final String judul;
  final String deskripsi;
  final String foto;
  final String status;
  final DateTime tanggalKirim;

  Offer({
    required this.id,
    required this.idPost,
    required this.judulPost,
    required this.idPemilik,
    required this.idPenawar,
    required this.namaPenawar,
    required this.judul,
    required this.deskripsi,
    required this.foto,
    required this.status,
    required this.tanggalKirim,
  });

  factory Offer.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final ts = d['tanggal_kirim'];
    return Offer(
      id: doc.id,
      idPost: d['id_post'] ?? '',
      judulPost: d['judul_post'] ?? '',
      idPemilik: d['id_pemilik'] ?? '',
      idPenawar: d['id_penawar'] ?? '',
      namaPenawar: d['nama_penawar'] ?? '',
      judul: d['judul'] ?? '',
      deskripsi: d['deskripsi'] ?? '',
      foto: d['foto'] ?? '',
      status: d['status'] ?? 'pending',
      tanggalKirim: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }
}