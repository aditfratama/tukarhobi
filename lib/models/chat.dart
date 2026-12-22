import 'package:cloud_firestore/cloud_firestore.dart';

class Chat {
  final String id;
  final String idPemilik;
  final String idPenawar;
  final String namaPemilik;
  final String namaPenawar;
  final String judulPost;
  final String pesanTerakhir;
  final DateTime waktuTerakhir;

  Chat({
    required this.id,
    required this.idPemilik,
    required this.idPenawar,
    required this.namaPemilik,
    required this.namaPenawar,
    required this.judulPost,
    required this.pesanTerakhir,
    required this.waktuTerakhir,
  });

  factory Chat.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final ts = d['waktu_terakhir'] ?? d['tanggal_dibuat'];
    return Chat(
      id: doc.id,
      idPemilik: d['id_pemilik'] ?? '',
      idPenawar: d['id_penawar'] ?? '',
      namaPemilik: d['nama_pemilik'] ?? '',
      namaPenawar: d['nama_penawar'] ?? '',
      judulPost: d['judul_post'] ?? '',
      pesanTerakhir: d['pesan_terakhir'] ?? '',
      waktuTerakhir: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }

  // Nama lawan bicara dilihat dari pengguna yang sedang login.
  String namaLawan(String uid) => uid == idPemilik ? namaPenawar : namaPemilik;
}