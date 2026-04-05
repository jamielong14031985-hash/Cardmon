import 'dart:ui';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'pokemon_card_parser.dart';
import 'scan_feedback_service.dart';
import 'text_filter_service.dart';

class PokemonScanResult {
  final bool success;
  final bool isDuplicate;
  final String rawText;
  final PokemonCardData card;
  final double confidence;
  final String message;
  final DateTime scannedAt;
  final List<Rect> textBlocks;

  const PokemonScanResult({
    required this.success,
    required this.isDuplicate,
    required this.rawText,
    required this.card,
    required this.confidence,
    required this.message,
    required this.scannedAt,
    required this.textBlocks,
  });

  factory PokemonScanResult.failure({
    required String rawText,
    required String message,
    double confidence = 0.0,
    List<Rect> textBlocks = const [],
  }) {
    return PokemonScanResult(
      success: false,
      isDuplicate: false,
      rawText: rawText,
      card: PokemonCardData.empty(rawText: rawText),
      confidence: confidence,
      message: message,
      scannedAt: DateTime.now(),
      textBlocks: textBlocks,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'isDuplicate': isDuplicate,
      'rawText': rawText,
      'card': card.toJson(),
      'confidence': confidence,
      'message': message,
      'scannedAt': scannedAt.toIso8601String(),
      'textBlockCount': textBlocks.length,
    };
  }
}

class PokemonScanService {
  PokemonScanService({
    TextRecognitionScript script = TextRecognitionScript.latin,
    Duration duplicateCooldown = const Duration(seconds: 2),
    double minimumConfidence = 0.40,
    double autoCaptureConfidence = 0.72,
  })  : _textRecognizer = TextRecognizer(script: script),
        _duplicateCooldown = duplicateCooldown,
        _minimumConfidence = minimumConfidence,
        _autoCaptureConfidence = autoCaptureConfidence;

  final TextRecognizer _textRecognizer;
  final Duration _duplicateCooldown;
  final double _minimumConfidence;
  final double _autoCaptureConfidence;

  String? _lastFingerprint;
  DateTime? _lastScanTime;
  bool _isProcessing = false;

  bool get isProcessing => _isProcessing;
  double get autoCaptureConfidence => _autoCaptureConfidence;
  double get minimumConfidence => _minimumConfidence;

  Future<PokemonScanResult> scanCard(InputImage inputImage) async {
    if (_isProcessing) {
      return PokemonScanResult.failure(
        rawText: '',
        message: 'A scan is already in progress.',
      );
    }

    _isProcessing = true;

    try {
      await ScanFeedbackService.scanStarted();

      final recognizedText = await _textRecognizer.processImage(inputImage);

      final textBlocks = recognizedText.blocks
          .map((block) => block.boundingBox)
          .toList(growable: false);

      final imageSize = _extractImageSize(inputImage, recognizedText);

      final filteredText = TextFilterService.filterCardText(
        recognizedText: recognizedText,
        imageSize: imageSize,
      ).trim();

      if (filteredText.isEmpty) {
        await ScanFeedbackService.error();

        return PokemonScanResult.failure(
          rawText: '',
          message: 'No useful card text detected.',
          textBlocks: textBlocks,
        );
      }

      final fingerprint = _createFingerprint(filteredText);

      if (_isRecentDuplicate(fingerprint)) {
        final duplicateCard = PokemonCardParser.parse(filteredText);

        return PokemonScanResult(
          success: false,
          isDuplicate: true,
          rawText: filteredText,
          card: duplicateCard,
          confidence: 0.0,
          message: 'Duplicate scan ignored.',
          scannedAt: DateTime.now(),
          textBlocks: textBlocks,
        );
      }

      final card = PokemonCardParser.parse(filteredText);
      final confidence = _calculateConfidence(
        rawText: filteredText,
        card: card,
      );

      _lastFingerprint = fingerprint;
      _lastScanTime = DateTime.now();

      if (card.looksValid && confidence >= _minimumConfidence) {
        await ScanFeedbackService.success();

        return PokemonScanResult(
          success: true,
          isDuplicate: false,
          rawText: filteredText,
          card: card,
          confidence: confidence,
          message: confidence >= _autoCaptureConfidence
              ? 'Card captured.'
              : 'Pokémon card detected.',
          scannedAt: DateTime.now(),
          textBlocks: textBlocks,
        );
      }

      await ScanFeedbackService.warning();

      return PokemonScanResult(
        success: false,
        isDuplicate: false,
        rawText: filteredText,
        card: card,
        confidence: confidence,
        message: 'Text detected, but the match is weak.',
        scannedAt: DateTime.now(),
        textBlocks: textBlocks,
      );
    } catch (e) {
      await ScanFeedbackService.error();

      return PokemonScanResult.failure(
        rawText: '',
        message: 'Scan failed: $e',
      );
    } finally {
      _isProcessing = false;
    }
  }

  Size _extractImageSize(InputImage inputImage, RecognizedText recognizedText) {
    final metadataSize = inputImage.metadata?.size;
    if (metadataSize != null &&
        metadataSize.width > 0 &&
        metadataSize.height > 0) {
      return metadataSize;
    }

    if (recognizedText.blocks.isNotEmpty) {
      double maxRight = 1;
      double maxBottom = 1;

      for (final block in recognizedText.blocks) {
        final box = block.boundingBox;
        if (box.right > maxRight) maxRight = box.right;
        if (box.bottom > maxBottom) maxBottom = box.bottom;
      }

      return Size(maxRight, maxBottom);
    }

    return const Size(1, 1);
  }

  bool _isRecentDuplicate(String fingerprint) {
    if (_lastFingerprint == null || _lastScanTime == null) {
      return false;
    }

    final withinCooldown =
        DateTime.now().difference(_lastScanTime!) < _duplicateCooldown;

    return withinCooldown && _lastFingerprint == fingerprint;
  }

  String _createFingerprint(String rawText) {
    final normalized = rawText
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\n ]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (normalized.length <= 140) {
      return normalized;
    }

    return normalized.substring(0, 140);
  }

  double _calculateConfidence({
    required String rawText,
    required PokemonCardData card,
  }) {
    double score = 0.0;
    final lower = rawText.toLowerCase();

    if (card.name != 'Unknown') score += 0.22;
    if (card.hp != 'Unknown') score += 0.18;
    if (card.cardNumber != 'Unknown') score += 0.16;
    if (card.supertype != 'Unknown') score += 0.10;
    if (card.subtypes.isNotEmpty) score += 0.08;
    if (card.attacks.isNotEmpty) score += 0.10;
    if (card.abilities.isNotEmpty) score += 0.06;
    if (card.weakness != 'Unknown') score += 0.04;
    if (card.resistance != 'Unknown') score += 0.03;
    if (card.retreatCost != 'Unknown') score += 0.03;

    if (lower.contains('pokemon') || lower.contains('pokémon')) score += 0.02;
    if (lower.contains('hp')) score += 0.01;
    if (lower.contains('weakness')) score += 0.02;
    if (lower.contains('resistance')) score += 0.02;
    if (lower.contains('retreat')) score += 0.02;
    if (lower.contains('ability')) score += 0.02;

    if (score > 1.0) {
      score = 1.0;
    }

    return score;
  }

  Future<void> dispose() async {
    await _textRecognizer.close();
  }
}