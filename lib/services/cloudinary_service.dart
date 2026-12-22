import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../config/cloudinary_config.dart';

class CloudinaryService {
  // Mengunggah foto ke Cloudinary dan mengembalikan alamat (URL) fotonya.
  Future<String> unggahFoto(XFile file) async {
    if (CloudinaryConfig.cloudName.startsWith('ISI_')) {
      throw Exception('Cloud name Cloudinary belum diisi.');
    }

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/${CloudinaryConfig.cloudName}/image/upload',
    );
    final bytes = await file.readAsBytes();
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = CloudinaryConfig.uploadPreset
      ..files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: 'foto.jpg'),
      );

    final response = await request.send().timeout(const Duration(seconds: 90));
    final body = await response.stream.bytesToString();

    Map<String, dynamic> data = {};
    try {
      data = jsonDecode(body) as Map<String, dynamic>;
    } catch (_) {}

    final url = data['secure_url'];
    if (response.statusCode == 200 && url is String) return url;

    final err = data['error'];
    final pesan = err is Map ? '${err['message']}' : 'respons tidak dikenal';
    throw Exception('Unggah gagal (${response.statusCode}): $pesan');
  }
}