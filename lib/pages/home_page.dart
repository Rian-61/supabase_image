import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final supabase = Supabase.instance.client;

  String? _publicImageUrl;
  bool _isUploading = false;

  Future<void> _pickAndUploadToPublicBucket() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked == null) return;

    setState(() => _isUploading = true);

    try {
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${picked.name}';
      final filePath = 'uploads/$fileName';

      // ===== KHUSUS WEB =====
      if (kIsWeb) {
        final bytes = await picked.readAsBytes();

        await supabase.storage
            .from('bucket_images')
            .uploadBinary(
              filePath,
              bytes,
              fileOptions: const FileOptions(
                contentType: 'image/png',
              ),
            );
      } 
      // ===== ANDROID / IOS =====
      else {
      final bytes = await picked.readAsBytes();

      await supabase.storage
          .from('bucket_images')
          .uploadBinary(
            filePath,
            bytes,
            fileOptions: FileOptions(
              contentType: picked.mimeType ?? 'image/jpeg',
            ),
          );
    }


      // Ambil public URL
      final publicUrl = supabase.storage
          .from('bucket_images')
          .getPublicUrl(filePath);

      if (mounted) {
        setState(() {
          _publicImageUrl = publicUrl;
        });
      }
    } catch (e) {
      debugPrint('Error upload: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal upload: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Supabase Image Upload'),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (_isUploading) ...[
                  const LinearProgressIndicator(),
                  const SizedBox(height: 16),
                ],

                ElevatedButton(
                  onPressed: _isUploading ? null : _pickAndUploadToPublicBucket,
                  child: const Text('Pilih & Upload Gambar'),
                ),

                const SizedBox(height: 24),

                if (_publicImageUrl != null) ...[
                  const Text(
                    'Gambar dari Public URL:',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),

                  Image.network(
                    _publicImageUrl!,
                    width: 300,
                    fit: BoxFit.contain,
                  ),

                  const SizedBox(height: 12),

                  SelectableText(
                    _publicImageUrl!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
