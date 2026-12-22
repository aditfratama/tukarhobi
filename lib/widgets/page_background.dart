import 'package:flutter/material.dart';

// Latar halaman: warna dasar + gumpalan + bintang kilau.
class PageBackground extends StatelessWidget {
  final Color color;
  final Widget child;
  const PageBackground({super.key, required this.color, required this.child});

  @override
  Widget build(BuildContext context) {
    final gelap = Color.alphaBlend(Colors.black.withValues(alpha: 0.07), color);
    return Stack(
      children: [
        Positioned.fill(child: ColoredBox(color: color)),
        Positioned(top: -40, left: -50, child: _Blob(w: 150, h: 120, color: gelap)),
        Positioned(top: 90, right: -70, child: _Blob(w: 170, h: 150, color: gelap)),
        Positioned(bottom: 160, left: -80, child: _Blob(w: 190, h: 170, color: gelap)),
        Positioned(bottom: -60, right: -60, child: _Blob(w: 230, h: 190, color: gelap)),
        const Positioned(top: 300, right: 40, child: _Sparkle(size: 26)),
        const Positioned(top: 420, left: 28, child: _Sparkle(size: 34)),
        const Positioned(bottom: 220, right: 70, child: _Sparkle(size: 22)),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  final double w;
  final double h;
  final Color color;
  const _Blob({required this.w, required this.h, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.only(
          topLeft: Radius.elliptical(w * 0.6, h * 0.5),
          topRight: Radius.elliptical(w * 0.4, h * 0.6),
          bottomLeft: Radius.elliptical(w * 0.5, h * 0.4),
          bottomRight: Radius.elliptical(w * 0.5, h * 0.5),
        ),
      ),
    );
  }
}

class _Sparkle extends StatelessWidget {
  final double size;
  const _Sparkle({required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: const _SparklePainter(),
    );
  }
}

class _SparklePainter extends CustomPainter {
  const _SparklePainter();

  @override
  void paint(Canvas canvas, Size s) {
    final c = Offset(s.width / 2, s.height / 2);
    final p = Path()
      ..moveTo(c.dx, 0)
      ..quadraticBezierTo(c.dx, c.dy, s.width, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, s.height)
      ..quadraticBezierTo(c.dx, c.dy, 0, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, 0)
      ..close();
    canvas.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0x99111111),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}