import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/storage_service.dart';
import '../../widgets/app_button.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  XFile? _pickedFile;
  bool _uploading = false;
  String? _downloadUrl;
  String? _error;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      setState(() {
        _pickedFile = file;
        _downloadUrl = null;
        _error = null;
      });
    }
  }

  Future<void> _upload() async {
    if (_pickedFile == null) return;
    setState(() {
      _uploading = true;
      _error = null;
    });

    try {
      final url = await StorageService.uploadXFile(
        _pickedFile!,
        'uploads/${DateTime.now().millisecondsSinceEpoch}_${_pickedFile!.name}',
      );
      setState(() => _downloadUrl = url);
    } catch (e) {
      setState(() => _error = 'Upload gagal: $e');
    } finally {
      setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Bukti')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Upload foto sebagai bukti kehadiran event.',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 16),
            AppButton(text: 'Pilih Gambar', onPressed: _pickImage),
            const SizedBox(height: 16),
            if (_pickedFile != null)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.image, color: Colors.indigo),
                  title: Text(_pickedFile!.name,
                      style: const TextStyle(fontWeight: FontWeight.w500)),
                  subtitle: const Text('Siap diupload'),
                ),
              ),
            const SizedBox(height: 16),
            _uploading
                ? const Center(
                    child: Column(children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 8),
                      Text('Mengupload...', style: TextStyle(color: Colors.grey)),
                    ]),
                  )
                : AppButton(text: 'Upload Bukti', onPressed: _upload),
            const SizedBox(height: 16),
            if (_downloadUrl != null) ...[
              Card(
                color: Colors.green.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(children: [
                        Icon(Icons.check_circle, color: Colors.green),
                        SizedBox(width: 8),
                        Text('Upload berhasil!',
                            style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.w600)),
                      ]),
                      const SizedBox(height: 8),
                      SelectableText(
                        _downloadUrl!,
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (_error != null)
              Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(children: [
                    const Icon(Icons.error_outline, color: Colors.red),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(_error!,
                          style: const TextStyle(color: Colors.red)),
                    ),
                  ]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}