import 'package:flutter/material.dart';
import '../services/review_service.dart';
import '../theme/app_theme.dart';
import 'rating_bintang.dart';

// Lembar bawah untuk memberi rating dan ulasan.
class FormRatingSheet extends StatefulWidget {
  final String idOffer;
  final String idDinilai;
  final String namaDinilai;

  const FormRatingSheet({
    super.key,
    required this.idOffer,
    required this.idDinilai,
    required this.namaDinilai,
  });

  static Future<bool?> tampilkan(
      BuildContext context, {
        required String idOffer,
        required String idDinilai,
        required String namaDinilai,
      }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        side: BorderSide(color: AppColors.ink, width: AppTheme.garis),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: FormRatingSheet(
          idOffer: idOffer,
          idDinilai: idDinilai,
          namaDinilai: namaDinilai,
        ),
      ),
    );
  }

  @override
  State<FormRatingSheet> createState() => _FormRatingSheetState();
}

class _FormRatingSheetState extends State<FormRatingSheet> {
  static const _label = [
    'Ketuk bintang untuk menilai',
    'Kurang baik',
    'Biasa saja',
    'Cukup baik',
    'Bagus',
    'Luar biasa!',
  ];

  final _komenC = TextEditingController();
  int _bintang = 0;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _komenC.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (_bintang == 0) {
      setState(() => _error = 'Pilih jumlah bintang dulu.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ReviewService().beriRating(
        idOffer: widget.idOffer,
        idDinilai: widget.idDinilai,
        bintang: _bintang,
        komentar: _komenC.text.trim(),
      );
      navigator.pop(true);
      messenger.showSnackBar(
        const SnackBar(content: Text('Terima kasih! Rating terkirim.')),
      );
    } catch (e) {
      if (mounted) setState(() => _error = ReviewException.teks(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Beri rating untuk ${widget.namaDinilai}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            PilihBintang(
              nilai: _bintang,
              onChanged: (v) => setState(() {
                _bintang = v;
                _error = null;
              }),
            ),
            const SizedBox(height: 8),
            Text(
              _label[_bintang],
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _komenC,
              maxLines: 3,
              maxLength: 200,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Ceritakan pengalaman tukarmu (opsional)',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 4),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            ],
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _loading ? null : _kirim,
              child: _loading
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : const Text('Kirim Rating'),
            ),
          ],
        ),
      ),
    );
  }
}