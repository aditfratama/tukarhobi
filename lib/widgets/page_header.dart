import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// Header besar: judul, percikan, subjudul, garis coretan, dan lencana ikon
// yang bergoyang pelan.
class PageHeader extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  const PageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  State<PageHeader> createState() => _PageHeaderState();
}

class _PageHeaderState extends State<PageHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: Curves.easeInOut,
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 36),
                      child: Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                        ),
                      ),
                    ),
                    const Positioned(
                      right: 0,
                      top: -6,
                      child: CustomPaint(
                        size: Size(34, 30),
                        painter: _BurstPainter(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  widget.subtitle,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                const CustomPaint(
                  size: Size(120, 12),
                  painter: _UnderlinePainter(),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          RotationTransition(
            turns: Tween<double>(begin: -0.02, end: 0.02).animate(_t),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1.06).animate(_t),
              child: Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.35),
                ),
                child: Icon(widget.icon, size: 42, color: AppColors.ink),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  const _BurstPainter();

  @override
  void paint(Canvas canvas, Size s) {
    final paint = Paint()
      ..color = AppColors.ink
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    final c = Offset(6, s.height - 4);
    const sudut = [-80.0, -50.0, -20.0];
    const panjang = [11.0, 14.0, 11.0];
    for (var i = 0; i < sudut.length; i++) {
      final a = sudut[i] * math.pi / 180;
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + dir * 9, c + dir * (9 + panjang[i]), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _UnderlinePainter extends CustomPainter {
  const _UnderlinePainter();

  @override
  void paint(Canvas canvas, Size s) {
    final p = Path()
      ..moveTo(0, s.height * 0.75)
      ..quadraticBezierTo(
        s.width * 0.45,
        -s.height * 0.1,
        s.width,
        s.height * 0.45,
      );
    canvas.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = AppColors.ink,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}