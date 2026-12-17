import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class StorageService {
  static final supabase = Supabase.instance.client;

  static Future<String?> uploadFoto({
    required File file,
    required String folder,
  }) async {
    try {
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}.jpg';

      final path = '$folder/$fileName';

      await supabase.storage
          .from('foto-panen')
          .upload(path, file);

      return supabase.storage
          .from('foto-panen')
          .getPublicUrl(path);
    } catch (e) {
      throw Exception('Gagal upload foto: $e');
    }
  }
}