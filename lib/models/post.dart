import 'package:cloud_firestore/cloud_firestore.dart';

class Post {
  final String id;
  final String idUser;
  final String namaPemilik;
  final String judul;
  final String deskripsi;
  final String foto;
  final String barangDicari;
  final String status;
  final DateTime tanggalPosting;

  Post({
    required this.id,
    required this.idUser,
    required this.namaPemilik,
    required this.judul,
    required this.deskripsi,
    required this.foto,
    required this.barangDicari,
    required this.status,
    required this.tanggalPosting,
  });

  factory Post.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final ts = d['tanggal_posting'];
    return Post(
      id: doc.id,
      idUser: d['id_user'] ?? '',
      namaPemilik: d['nama_pemilik'] ?? '',
      judul: d['judul'] ?? '',
      deskripsi: d['deskripsi'] ?? '',
      foto: d['foto'] ?? '',
      barangDicari: d['barang_dicari'] ?? '',
      status: d['status'] ?? 'aktif',
      tanggalPosting: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }
}