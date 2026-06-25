import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class StorageService {
  static const _supabaseUrl = 'https://zhnxrqncicajonmptfme.supabase.co';
  static const _anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InpobnhycW5jaWNham9ubXB0Zm1lIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODIzOTk5NjgsImV4cCI6MjA5Nzk3NTk2OH0.6lEVmxcs5-JqDxRTuA0wqoK41wjBmxrEcfGehcyATe0';
  static const _bucket = 'uploads';

  static Future<String> uploadXFile(XFile file, String path) async {
    final bytes = await file.readAsBytes();
    final fileName = path.replaceFirst('uploads/', '');
    final uri = Uri.parse('$_supabaseUrl/storage/v1/object/$_bucket/$fileName');

    final response = await http.put(
      uri,
      headers: {
        'Authorization': 'Bearer $_anonKey',
        'Content-Type': file.mimeType ?? 'application/octet-stream',
        'x-upsert': 'true',
      },
      body: bytes,
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Upload gagal: ${response.statusCode} ${response.body}');
    }

    return '$_supabaseUrl/storage/v1/object/public/$_bucket/$fileName';
  }
}