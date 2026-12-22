import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String id;
  final String idPengirim;
  final String isi;
  final DateTime waktu;

  Message({
    required this.id,
    required this.idPengirim,
    required this.isi,
    required this.waktu,
  });

  factory Message.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final ts = d['waktu_kirim'];
    return Message(
      id: doc.id,
      idPengirim: d['id_pengirim'] ?? '',
      isi: d['isi_pesan'] ?? '',
      waktu: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }
}