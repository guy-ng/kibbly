import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';

/// Handles Firebase Storage uploads (images, etc.)
class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  /// Pick an image from gallery or camera
  Future<File?> pickImage({
    ImageSource source = ImageSource.gallery,
    int maxWidth = 800,
    int maxHeight = 800,
    int quality = 80,
  }) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        maxWidth: maxWidth.toDouble(),
        maxHeight: maxHeight.toDouble(),
        imageQuality: quality,
      );
      if (picked == null) return null;
      return File(picked.path);
    } catch (e) {
      debugPrint('Error picking image: $e');
      return null;
    }
  }

  /// Upload a file to Firebase Storage and return the download URL
  Future<String?> uploadFamilyPhoto({
    required File file,
    required String familyId,
  }) async {
    try {
      final ext = file.path.split('.').last;
      final ref = _storage.ref('families/$familyId/photo.$ext');

      final uploadTask = ref.putFile(
        file,
        SettableMetadata(
          contentType: 'image/$ext',
          customMetadata: {'familyId': familyId},
        ),
      );

      final snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      debugPrint('Error uploading family photo: $e');
      return null;
    }
  }

  /// Upload a member/user avatar
  Future<String?> uploadUserPhoto({
    required File file,
    required String userId,
  }) async {
    try {
      final ext = file.path.split('.').last;
      final ref = _storage.ref('users/$userId/avatar.$ext');

      final uploadTask = ref.putFile(
        file,
        SettableMetadata(
          contentType: 'image/$ext',
          customMetadata: {'userId': userId},
        ),
      );

      final snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      debugPrint('Error uploading user photo: $e');
      return null;
    }
  }

  /// Delete a file from Firebase Storage
  Future<void> deleteFile(String url) async {
    try {
      await _storage.refFromURL(url).delete();
    } catch (e) {
      debugPrint('Error deleting file: $e');
    }
  }
}
