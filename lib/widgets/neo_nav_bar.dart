import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class _MenuItem {
  final IconData ikon;
  final String label;
  const _MenuItem(this.ikon, this.label);
}

class NeoNavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  // Angka lencana per menu (Beranda, Penawaran, Posting, Chat, Profil).
  final List<int> badges;

  const NeoNavBar({
    super.key,
    required this.index,
    required this.onTap,
    this.badges = const [0, 0, 0, 0, 0],
  });

  static const _items = <_MenuItem>[
    _MenuItem(Icons.home_rounded, 'Beranda'),
    _MenuItem(Icons.local_offer_rounded, 'Penawaran'),
    _MenuItem(Icons.add_circle_rounded, 'Posting'),
    _MenuItem(Icons.chat_bubble_rounded, 'Chat'),
    _MenuItem(Icons.person_rounded, 'Profil'),
  ];

  Widget _item(int i) {
    final m = _items[i];
    final aktif = i == index;
    final n = i < badges.length ? badges[i] : 0;

    final tombol = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap(i),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(
            end: aktif ? Colors.white : const Color(0xFF3A3A3A),
          ),
          duration: const Duration(milliseconds: 280),
          builder: (context, warna, child) => Container(
            height: 44,
            padding: EdgeInsets.symmetric(horizontal: aktif ? 14 : 11),
            decoration: BoxDecoration(
              color: warna,
              borderRadius: BorderRadius.circular(30),
            ),
            child: child,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: aktif ? 1.18 : 1.0,
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutBack,
                child: Icon(
                  m.ikon,
                  size: 22,
                  color: aktif ? AppColors.ink : Colors.white,
                ),
              ),
              if (aktif) ...[
                const SizedBox(width: 6),
                Text(
                  m.label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        tombol,
        Positioned(top: -6, right: -4, child: _Lencana(n)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(40),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [for (var i = 0; i < _items.length; i++) _item(i)],
          ),
        ),
      ),
    );
  }
}

class _Lencana extends StatelessWidget {
  final int n;
  const _Lencana(this.n);

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        switchInCurve: Curves.elasticOut,
        transitionBuilder: (child, anim) =>
            ScaleTransition(scale: anim, child: child),
        child: n <= 0
            ? const SizedBox.shrink(key: ValueKey(0))
            : Container(
          key: ValueKey(n),
          constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.coral,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Text(
            n > 99 ? '99+' : '$n',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}