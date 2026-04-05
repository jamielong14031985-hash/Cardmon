import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

class CardScannerService {
  CardScannerService({
    ImagePicker? picker,
    TextRecognizer? recognizer,
  })  : _picker = picker ?? ImagePicker(),
        _recognizer =
            recognizer ?? TextRecognizer(script: TextRecognitionScript.latin);

  final ImagePicker _picker;
  final TextRecognizer _recognizer;

  Future<String?> scanPhotoAndExtractText() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (photo == null) return null;

      return extractTextFromImage(photo.path);
    } catch (e) {
      debugPrint('CardScannerService scanPhotoAndExtractText error: $e');
      return null;
    }
  }

  Future<String?> extractTextFromImage(String imagePath) async {
    try {
      final file = File(imagePath);
      if (!file.existsSync()) return null;

      final inputImage = InputImage.fromFile(file);
      final recognizedText = await _recognizer.processImage(inputImage);
      final text = recognizedText.text.trim();

      if (text.isEmpty) return null;
      return text;
    } catch (e) {
      debugPrint('CardScannerService extractTextFromImage error: $e');
      return null;
    }
  }

  Future<void> dispose() async {
    await _recognizer.close();
  }
}