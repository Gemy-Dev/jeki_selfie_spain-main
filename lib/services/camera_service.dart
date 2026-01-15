import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;

class CameraService {
  final ImagePicker _imagePicker = ImagePicker();

  Future<Map<String, String>?> captureFromCamera() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (pickedFile == null) return null;

      return await _processImage(pickedFile.path);
    } catch (e) {
      throw Exception('Error capturing from camera: $e');
    }
  }

  Future<Map<String, String>?> pickFromGallery() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (pickedFile == null) return null;

      return await _processImage(pickedFile.path);
    } catch (e) {
      throw Exception('Error picking from gallery: $e');
    }
  }

  Future<Map<String, String>> _processImage(String imagePath) async {
    try {
      final imageFile = File(imagePath);
      final imageBytes = await imageFile.readAsBytes();

      // Compress and optimize image
      final compressedBytes = await _compressImage(imageBytes);
      final base64String = base64Encode(compressedBytes);

      return {
        'path': imagePath,
        'base64': base64String,
        'fileName': imageFile.path.split('/').last,
      };
    } catch (e) {
      throw Exception('Error processing image: $e');
    }
  }

  Future<List<int>> _compressImage(List<int> imageBytes) async {
    try {
      final image = img.decodeImage(Uint8List.fromList(imageBytes));
      if (image == null) return imageBytes;

      // Resize to max 1920x1920 while maintaining aspect ratio
      final resized = img.copyResize(
        image,
        width: 1920,
        height: 1920,
        maintainAspect: true,
      );

      // Encode to JPEG with 85% quality
      return img.encodeJpg(resized, quality: 85);
    } catch (e) {
      // If compression fails, return original bytes
      return imageBytes;
    }
  }

  bool isValidImageSize(List<int> imageBytes) {
    // Check if image is not too large (max 5MB)
    return imageBytes.length <= 5 * 1024 * 1024;
  }

  String getImageMimeType(String fileName) {
    final ext = fileName.toLowerCase().split('.').last;
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }
}
