import 'package:flutter/material.dart';
import '../services/post_service.dart';
import '../widgets/foto_picker.dart';
import '../widgets/page_header.dart';

class CreatePostScreen extends StatefulWidget {
  final VoidCallback? onBerhasil;
  const CreatePostScreen({super.key, this.onBerhasil});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulC = TextEditingController();
  final _deskC = TextEditingController();
  final _dicariC = TextEditingController();
  String _foto = '';
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _judulC.dispose();
    _deskC.dispose();
    _dicariC.dispose();
    super.dispose();
  }

  Future<void> _posting() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await PostService().buatPostingan(
        judul: _judulC.text.trim(),
        deskripsi: _deskC.text.trim(),
        barangDicari: _dicariC.text.trim(),
        foto: _foto,
      );
      _judulC.clear();
      _deskC.clear();
      _dicariC.clear();
      if (!mounted) return;
      setState(() => _foto = '');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Postingan berhasil dibuat.')),
      );
      widget.onBerhasil?.call();
    } catch (e) {
      if (mounted) setState(() => _error = 'Gagal memposting: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const PageHeader(
              title: 'Posting',
              subtitle: 'Pajang barang hobi yang mau kamu tukar.',
              icon: Icons.add_circle_outline_rounded,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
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
                          hintText: 'Contoh: Hotwheels Skyline GT-R',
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
                          hintText: 'Kondisi, ukuran, kelengkapan, dan lain-lain',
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
                          hintText: 'Contoh: Kaset langka',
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
                        onPressed: _loading ? null : _posting,
                        child: _loading
                            ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : const Text('Posting'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}