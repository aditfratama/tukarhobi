import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/offer_service.dart';
import '../theme/app_theme.dart';
import '../widgets/back_circle.dart';
import '../widgets/foto_picker.dart';
import '../widgets/neo_box.dart';
import '../widgets/page_background.dart';

class OfferFormScreen extends StatefulWidget {
  final Post post;
  const OfferFormScreen({super.key, required this.post});

  @override
  State<OfferFormScreen> createState() => _OfferFormScreenState();
}

class _OfferFormScreenState extends State<OfferFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulC = TextEditingController();
  final _deskC = TextEditingController();
  String _foto = '';
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _judulC.dispose();
    _deskC.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await OfferService().kirimPenawaran(
        post: widget.post,
        judul: _judulC.text.trim(),
        deskripsi: _deskC.text.trim(),
        foto: _foto,
      );
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Penawaran berhasil dikirim.')),
      );
    } catch (e) {
      if (mounted) setState(() => _error = PenawaranException.teks(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageBackground(
        color: AppColors.cream,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    const BackCircle(),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Text(
                        'Kirim Penawaran',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: NeoBox(
                            color: AppColors.lime,
                            radius: 24,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Anda menawar untuk:',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.post.judul,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Dicari: ${widget.post.barangDicari}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        FotoPicker(
                          foto: _foto,
                          onChanged: (f) => setState(() => _foto = f),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _judulC,
                          decoration: const InputDecoration(
                            labelText: 'Judul barang yang Anda tawarkan',
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Judul wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _deskC,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Deskripsi barang',
                            hintText: 'Kondisi, kelengkapan, dan lain-lain',
                            alignLabelWithHint: true,
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Deskripsi wajib diisi'
                              : null,
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            _error!,
                            style: const TextStyle(color: Colors.red),
                            textAlign: TextAlign.center,
                          ),
                        ],
                        const SizedBox(height: 24),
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
                              : const Text('Kirim Penawaran'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}