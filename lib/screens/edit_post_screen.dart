import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/post_service.dart';
import '../theme/app_theme.dart';
import '../widgets/back_circle.dart';
import '../widgets/foto_picker.dart';
import '../widgets/page_background.dart';

class EditPostScreen extends StatefulWidget {
  final Post post;
  const EditPostScreen({super.key, required this.post});

  @override
  State<EditPostScreen> createState() => _EditPostScreenState();
}

class _EditPostScreenState extends State<EditPostScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulC =
  TextEditingController(text: widget.post.judul);
  late final TextEditingController _deskC =
  TextEditingController(text: widget.post.deskripsi);
  late final TextEditingController _dicariC =
  TextEditingController(text: widget.post.barangDicari);
  late String _foto = widget.post.foto;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _judulC.dispose();
    _deskC.dispose();
    _dicariC.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    try {
      await PostService().perbaruiPostingan(
        post: widget.post,
        judul: _judulC.text.trim(),
        deskripsi: _deskC.text.trim(),
        barangDicari: _dicariC.text.trim(),
        foto: _foto,
      );
      navigator.pop(true);
    } catch (e) {
      if (mounted) setState(() => _error = PostException.teks(e));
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
                        'Ubah Postingan',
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
                        FotoPicker(
                          foto: _foto,
                          onChanged: (f) => setState(() => _foto = f),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _judulC,
                          decoration: const InputDecoration(
                            labelText: 'Judul barang',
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
                            labelText: 'Deskripsi',
                            alignLabelWithHint: true,
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Deskripsi wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _dicariC,
                          decoration: const InputDecoration(
                            labelText: 'Barang yang dicari',
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Barang yang dicari wajib diisi'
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
                          onPressed: _loading ? null : _simpan,
                          child: _loading
                              ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                              : const Text('Simpan Perubahan'),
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