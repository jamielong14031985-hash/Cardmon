import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class LiveTextScannerService {
  LiveTextScannerService({
    this.scanIntervalMs = 700,
  }) : _recognizer = TextRecognizer(
          script: TextRecognitionScript.latin,
        );

  final TextRecognizer _recognizer;
  final int scanIntervalMs;

  bool _isProcessing = false;
  DateTime _lastScan = DateTime.fromMillisecondsSinceEpoch(0);

  Future<String?> processFrame(
    CameraImage image, {
    required InputImageRotation rotation,
  }) async {
    if (_isProcessing) return null;

    final now = DateTime.now();
    if (now.difference(_lastScan).inMilliseconds < scanIntervalMs) {
      return null;
    }

    _isProcessing = true;
    _lastScan = now;

    try {
      final inputImage = _convertCameraImage(
        image,
        rotation: rotation,
      );

      if (inputImage == null) return null;

      final recognizedText = await _recognizer.processImage(inputImage);
      final text = recognizedText.text.trim();

      if (text.isEmpty) return null;
      return text;
    } catch (e) {
      debugPrint('LiveTextScannerService error: $e');
      return null;
    } finally {
      _isProcessing = false;
    }
  }

  InputImage? _convertCameraImage(
    CameraImage image, {
    required InputImageRotation rotation,
  }) {
    if (image.planes.isEmpty) return null;

    final inputImageFormat =
        InputImageFormatValue.fromRawValue(image.format.raw);
    if (inputImageFormat == null) return null;

    final bytes = _concatenatePlanes(image.planes);

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(
          image.width.toDouble(),
          image.height.toDouble(),
        ),
        rotation: rotation,
        format: inputImageFormat,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  Uint8List _concatenatePlanes(List<Plane> planes) {
    final writeBuffer = WriteBuffer();

    for (final plane in planes) {
      writeBuffer.putUint8List(plane.bytes);
    }

    return writeBuffer.done().buffer.asUint8List();
  }

  Future<void> dispose() async {
    await _recognizer.close();
  }
}