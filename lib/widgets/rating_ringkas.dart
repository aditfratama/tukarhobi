import 'package:flutter/material.dart';
import '../services/review_service.dart';
import '../theme/app_theme.dart';
import 'rating_bintang.dart';

// Ringkasan rating seseorang: "★ 4.5 (3)" atau "Belum ada rating".
class RatingRingkas extends StatefulWidget {
  final String uid;
  final bool pill;
  final VoidCallback? onTap;

  const RatingRingkas({
    super.key,
    required this.uid,
    this.pill = true,
    this.onTap,
  });

  @override
  State<RatingRingkas> createState() => _RatingRingkasState();
}

class _RatingRingkasState extends State<RatingRingkas> {
  late Stream<RingkasanRating> _stream =
  ReviewService().ringkasan(widget.uid);

  @override
  void didUpdateWidget(covariant RatingRingkas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.uid != widget.uid) {
      _stream = ReviewService().ringkasan(widget.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<RingkasanRating>(
      stream: _stream,
      builder: (context, snap) {
        final r = snap.hasError ? null : snap.data;
        final ada = r != null && r.jumlah > 0;
        final isi = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              ada ? Icons.star_rounded : Icons.star_outline_rounded,
              size: 17,
              color: ada ? warnaBintang : Colors.black54,
            ),
            const SizedBox(width: 4),
            Text(
              ada
                  ? '${r.rata.toStringAsFixed(1)} (${r.jumlah})'
                  : 'Belum ada rating',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
            ),
          ],
        );

        final tampil = widget.pill
            ? Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.ink, width: 2),
          ),
          child: isi,
        )
            : isi;

        if (widget.onTap == null) return tampil;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: tampil,
        );
      },
    );
  }
}