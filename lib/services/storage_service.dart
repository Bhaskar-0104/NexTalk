import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  // ── Pick Image from Gallery ────────────────────────────────────────────────
  Future<File?> pickImageFromGallery() async {
    final xFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
      maxWidth: 1080,
    );
    if (xFile == null) return null;
    return File(xFile.path);
  }

  // ── Pick Image from Camera ─────────────────────────────────────────────────
  Future<File?> pickImageFromCamera() async {
    final xFile = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
      maxWidth: 1080,
    );
    if (xFile == null) return null;
    return File(xFile.path);
  }

  // ── Upload Profile Photo ───────────────────────────────────────────────────
  Future<String> uploadProfilePhoto(String uid, File file) async {
    final ref = _storage.ref('profile_photos/$uid.jpg');
    final task = await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return await task.ref.getDownloadURL();
  }

  // ── Upload Chat Image ──────────────────────────────────────────────────────
  Future<String> uploadChatImage(String chatId, String messageId, File file) async {
    final ref = _storage.ref('chat_images/$chatId/$messageId.jpg');
    final task = await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return await task.ref.getDownloadURL();
  }

  // ── Delete Profile Photo ───────────────────────────────────────────────────
  Future<void> deleteProfilePhoto(String uid) async {
    try {
      await _storage.ref('profile_photos/$uid.jpg').delete();
    } catch (_) {
      // File may not exist, ignore
    }
  }
}
