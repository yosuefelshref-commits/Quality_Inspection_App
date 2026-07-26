import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as p;

class ImageUploadService {
  ImageUploadService._privateConstructor();
  static final ImageUploadService instance = ImageUploadService._privateConstructor();

  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadInspectionPhoto({
    required File file,
    required String inspectionId,
  }) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${p.basename(file.path)}';
    final ref = _storage.ref().child('inspections/$inspectionId/$fileName');
    final task = await ref.putFile(file);
    return task.ref.getDownloadURL();
  }

  Future<void> deletePhoto(String url) async {
    try {
      await _storage.refFromURL(url).delete();
    } catch (_) {}
  }
}
