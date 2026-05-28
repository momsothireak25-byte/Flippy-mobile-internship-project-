import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class CloudinaryService {
  static const String cloudName = 'dntp01n4f';
  static const String uploadPreset = 'flippy_uploads';

  static Future<String?> uploadImage(File imageFile) async {
    try {
      final Uri uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
      );

      final http.MultipartRequest request =
          http.MultipartRequest('POST', uri)
            ..fields['upload_preset'] = uploadPreset
            ..files.add(await http.MultipartFile.fromPath(
              'file',
              imageFile.path,
            ));

      final http.StreamedResponse response = await request.send();
      final List<int> responseData = await response.stream.toBytes();
      final String responseString = String.fromCharCodes(responseData);
      final dynamic jsonData = jsonDecode(responseString);

      if (response.statusCode == 200) {
        return jsonData['secure_url'] as String;
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
