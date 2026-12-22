import 'package:flutter/material.dart';

// Memunculkan child dengan efek naik pelan, memantul, dan memudar masuk.
class AnimasiMasuk extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Offset dari;

  const AnimasiMasuk({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.dari = const Offset(0, 0.12),
  });

  @override
  State<AnimasiMasuk> createState() => _AnimasiMasukState();
}

class _AnimasiMasukState extends State<AnimasiMasuk> {
  bool _tampil = false;

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _tampil = true);
      });
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) setState(() => _tampil = true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      offset: _tampil ? Offset.zero : widget.dari,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutBack,
      child: AnimatedOpacity(
        opacity: _tampil ? 1 : 0,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}