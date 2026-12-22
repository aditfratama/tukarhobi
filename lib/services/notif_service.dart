import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Mengurus lencana angka dan notifikasi sistem.
// Notifikasi sistem hanya muncul saat aplikasi berada di latar belakang.
class NotifService {
  NotifService._();
  static final NotifService instance = NotifService._();

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Jumlah pengajuan masuk yang belum diproses.
  final ValueNotifier<int> badgePenawaran = ValueNotifier<int>(0);
  // Jumlah pesan chat yang belum dibaca.
  final ValueNotifier<int> badgeChat = ValueNotifier<int>(0);
  // Diisi saat notifikasi diketuk: 1 = Penawaran, 3 = Chat.
  final ValueNotifier<int?> bukaTab = ValueNotifier<int?>(null);

  bool appDiDepan = true;

  bool _siap = false;
  final List<StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
  _langganan = [];
  final Map<String, int> _unreadSebelumnya = {};
  final Map<String, String> _statusTerkirim = {};
  bool _awalMasuk = true;
  bool _awalChat = true;
  bool _awalTerkirim = true;

  Future<void> siapkan() async {
    if (_siap) return;
    try {
      const pengaturan = InitializationSettings(
        android: AndroidInitializationSettings('ic_notif'),
      );
      await _plugin.initialize(
        pengaturan,
        onDidReceiveNotificationResponse: (r) {
          if (r.payload == 'chat') {
            bukaTab.value = 3;
          } else if (r.payload == 'penawaran') {
            bukaTab.value = 1;
          }
        },
      );
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
      _siap = true;
    } catch (e) {
      debugPrint('Notifikasi sistem tidak aktif: $e');
    }
  }

  void mulai() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    berhenti();

    // 1. Pengajuan tukar yang masuk ke postingan saya.
    _langganan.add(
      _db
          .collection('offers')
          .where('id_pemilik', isEqualTo: uid)
          .snapshots()
          .listen(
            (snap) {
          badgePenawaran.value =
              snap.docs.where((d) => d.data()['status'] == 'pending').length;
          if (_awalMasuk) {
            if (!snap.metadata.isFromCache) _awalMasuk = false;
            return;
          }
          for (final c in snap.docChanges) {
            if (c.type != DocumentChangeType.added) continue;
            final d = c.doc.data() ?? {};
            if (d['status'] != 'pending') continue;
            _tampilkan(
              id: c.doc.id.hashCode,
              kanal: 'tukarhobi_penawaran',
              namaKanal: 'Pengajuan Tukar',
              judul: 'Pengajuan tukar baru',
              isi: '${d['nama_penawar'] ?? 'Seseorang'} menawar '
                  '"${d['judul'] ?? ''}" untuk "${d['judul_post'] ?? ''}"',
              payload: 'penawaran',
            );
          }
        },
        onError: (Object e) => debugPrint('Pantauan penawaran gagal: $e'),
      ),
    );

    // 2. Penawaran saya diterima atau ditolak.
    _langganan.add(
      _db
          .collection('offers')
          .where('id_penawar', isEqualTo: uid)
          .snapshots()
          .listen(
            (snap) {
          for (final doc in snap.docs) {
            final d = doc.data();
            final status = (d['status'] ?? '') as String;
            final sebelum = _statusTerkirim[doc.id];
            if (!_awalTerkirim && sebelum == 'pending' && status != 'pending') {
              final diterima = status == 'diterima';
              _tampilkan(
                id: doc.id.hashCode,
                kanal: 'tukarhobi_penawaran',
                namaKanal: 'Pengajuan Tukar',
                judul: diterima
                    ? 'Penawaranmu diterima!'
                    : 'Penawaranmu ditolak',
                isi: diterima
                    ? 'Penawaran untuk "${d['judul_post'] ?? ''}" diterima. '
                    'Yuk chat untuk atur tukarnya.'
                    : 'Penawaran untuk "${d['judul_post'] ?? ''}" ditolak.',
                payload: diterima ? 'chat' : 'penawaran',
              );
            }
            _statusTerkirim[doc.id] = status;
          }
          if (_awalTerkirim && !snap.metadata.isFromCache) {
            _awalTerkirim = false;
          }
        },
        onError: (Object e) => debugPrint('Pantauan status gagal: $e'),
      ),
    );

    // 3. Pesan chat yang belum dibaca.
    _langganan.add(
      _db
          .collection('chats')
          .where(
        Filter.or(
          Filter('id_pemilik', isEqualTo: uid),
          Filter('id_penawar', isEqualTo: uid),
        ),
      )
          .snapshots()
          .listen(
            (snap) {
          var total = 0;
          for (final doc in snap.docs) {
            final d = doc.data();
            final peta = d['belum_dibaca'];
            final n = (peta is Map && peta[uid] is num)
                ? (peta[uid] as num).toInt()
                : 0;
            total += n;
            final sebelum = _unreadSebelumnya[doc.id] ?? 0;
            if (!_awalChat && n > sebelum) {
              final nama = uid == d['id_pemilik']
                  ? d['nama_penawar']
                  : d['nama_pemilik'];
              _tampilkan(
                id: doc.id.hashCode,
                kanal: 'tukarhobi_chat',
                namaKanal: 'Pesan Chat',
                judul: 'Pesan baru dari ${nama ?? 'teman tukar'}',
                isi: '${d['pesan_terakhir'] ?? 'Pesan baru'}',
                payload: 'chat',
              );
            }
            _unreadSebelumnya[doc.id] = n;
          }
          badgeChat.value = total;
          if (_awalChat && !snap.metadata.isFromCache) _awalChat = false;
        },
        onError: (Object e) => debugPrint('Pantauan chat gagal: $e'),
      ),
    );
  }

  void berhenti() {
    for (final s in _langganan) {
      s.cancel();
    }
    _langganan.clear();
    _unreadSebelumnya.clear();
    _statusTerkirim.clear();
    _awalMasuk = true;
    _awalChat = true;
    _awalTerkirim = true;
    badgePenawaran.value = 0;
    badgeChat.value = 0;
  }

  Future<void> _tampilkan({
    required int id,
    required String kanal,
    required String namaKanal,
    required String judul,
    required String isi,
    required String payload,
  }) async {
    // Saat aplikasi sedang dibuka, cukup lencana angka.
    if (!_siap || appDiDepan) return;
    try {
      await _plugin.show(
        id & 0x7fffffff,
        judul,
        isi,
        NotificationDetails(
          android: AndroidNotificationDetails(
            kanal,
            namaKanal,
            importance: Importance.high,
            priority: Priority.high,
            icon: 'ic_notif',
            styleInformation: BigTextStyleInformation(isi),
          ),
        ),
        payload: payload,
      );
    } catch (e) {
      debugPrint('Gagal menampilkan notifikasi: $e');
    }
  }
}