import 'package:flutter/material.dart';
import '../services/notif_service.dart';
import '../theme/app_theme.dart';
import '../widgets/neo_nav_bar.dart';
import '../widgets/page_background.dart';
import 'chat_list_screen.dart';
import 'create_post_screen.dart';
import 'home_screen.dart';
import 'offers_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  int _index = 0;
  final _notif = NotifService.instance;

  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );
  late final Animation<double> _kurva = CurvedAnimation(
    parent: _fade,
    curve: Curves.easeOutCubic,
  );

  // Warna latar tiap menu: Beranda, Penawaran, Posting, Chat, Profil.
  static const _warnaTab = <Color>[
    AppColors.peach,
    AppColors.lime,
    AppColors.pink,
    AppColors.lilac,
    AppColors.sky,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _notif.bukaTab.addListener(_tabDariNotif);
    _mulaiNotif();
  }

  Future<void> _mulaiNotif() async {
    await _notif.siapkan();
    if (mounted) _notif.mulai();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _notif.appDiDepan = state == AppLifecycleState.resumed;
  }

  // Notifikasi diketuk: buka menu yang sesuai.
  void _tabDariNotif() {
    final tab = _notif.bukaTab.value;
    if (tab == null) return;
    _notif.bukaTab.value = null;
    if (mounted) _pilih(tab);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _notif.bukaTab.removeListener(_tabDariNotif);
    _notif.berhenti();
    _fade.dispose();
    super.dispose();
  }

  void _pilih(int i) {
    if (i == _index) return;
    setState(() => _index = i);
    _fade.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const HomeScreen(),
      const OffersScreen(),
      CreatePostScreen(onBerhasil: () => _pilih(4)),
      const ChatListScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: _warnaTab[_index],
      body: FadeTransition(
        opacity: _kurva,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.025),
            end: Offset.zero,
          ).animate(_kurva),
          child: IndexedStack(
            index: _index,
            children: [
              for (var i = 0; i < pages.length; i++)
                TickerMode(
                  enabled: i == _index,
                  child: PageBackground(
                    color: _warnaTab[i],
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        scaffoldBackgroundColor: Colors.transparent,
                      ),
                      child: pages[i],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: Listenable.merge([
          _notif.badgePenawaran,
          _notif.badgeChat,
        ]),
        builder: (context, _) => NeoNavBar(
          index: _index,
          onTap: _pilih,
          badges: [
            0,
            _notif.badgePenawaran.value,
            0,
            _notif.badgeChat.value,
            0,
          ],
        ),
      ),
    );
  }
}