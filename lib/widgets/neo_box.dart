import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// Kotak dengan garis hitam tebal dan bayangan keras (gaya neobrutalism).
// Kalau onTap diisi, kotak "menekan" ke bawah saat disentuh.
class NeoBox extends StatefulWidget {
  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double shadow;
  final VoidCallback? onTap;

  const NeoBox({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.padding = const EdgeInsets.all(14),
    this.radius = 20,
    this.shadow = 4,
    this.onTap,
  });

  @override
  State<NeoBox> createState() => _NeoBoxState();
}

class _NeoBoxState extends State<NeoBox> {
  bool _ditekan = false;

  void _atur(bool nilai) {
    if (widget.onTap == null) return;
    if (_ditekan != nilai) setState(() => _ditekan = nilai);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.shadow;
    final geser = _ditekan ? s : 0.0;

    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(geser, geser, 0),
      padding: widget.padding,
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: BorderRadius.circular(widget.radius),
        border: Border.all(color: AppColors.ink, width: AppTheme.garis),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink,
            offset: Offset(s - geser, s - geser),
          ),
        ],
      ),
      child: widget.child,
    );

    if (widget.onTap == null) return box;
    return GestureDetector(
      onTapDown: (_) => _atur(true),
      onTapUp: (_) => _atur(false),
      onTapCancel: () => _atur(false),
      onTap: widget.onTap,
      child: box,
    );
  }
}