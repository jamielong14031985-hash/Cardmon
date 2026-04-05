import 'dart:ui';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class TextFilterService {
  const TextFilterService._();

  /// Main entry: filters OCR text to only relevant Pokémon card content
  static String filterCardText({
    required RecognizedText recognizedText,
    required Size imageSize,
    double cardWidthFactor = 0.82,
    double cardHeightFactor = 0.38,
  }) {
    final cardRect = _getCardRect(
      imageSize,
      cardWidthFactor,
      cardHeightFactor,
    );

    final keptLines = <String>[];

    for (final block in recognizedText.blocks) {
      final blockBox = block.boundingBox;

      // ❌ Skip text outside card area
      if (!_isInsideCard(blockBox, cardRect)) continue;

      // ❌ Skip tiny/noise blocks
      if (_isTooSmall(blockBox)) continue;

      for (final line in block.lines) {
        final text = line.text.trim();

        if (text.isEmpty) continue;

        // ❌ Remove garbage / noise text
        if (_isGarbage(text)) continue;

        keptLines.add(text);
      }
    }

    // Clean duplicates + join
    final cleaned = _deduplicate(keptLines);

    return cleaned.join('\n');
  }

  /// Defines the center card scanning area
  static Rect _getCardRect(
    Size size,
    double widthFactor,
    double heightFactor,
  ) {
    final width = size.width * widthFactor;
    final height = size.height * heightFactor;

    final left = (size.width - width) / 2;
    final top = (size.height - height) / 2;

    return Rect.fromLTWH(left, top, width, height);
  }

  /// Check if OCR block is inside scan box
  static bool _isInsideCard(Rect box, Rect cardRect) {
    final center = box.center;
    return cardRect.contains(center);
  }

  /// Remove very small text (background noise)
  static bool _isTooSmall(Rect box) {
    return box.width < 30 || box.height < 12;
  }

  /// Detect useless text
  static bool _isGarbage(String text) {
    final lower = text.toLowerCase();

    // Too short
    if (text.length <= 1) return true;

    // Only symbols/numbers
    if (RegExp(r'^[^a-zA-Z]+$').hasMatch(text)) return true;

    // Common junk
    const junk = [
      'copyright',
      'pokemon company',
      'nintendo',
      'gamefreak',
      'illustration',
      'promo',
      'tm',
      '©',
      '®',
    ];

    if (junk.any((j) => lower.contains(j))) return true;

    // Random OCR garbage (like broken words)
    if (RegExp(r'[^\x00-\x7F]').hasMatch(text) && text.length < 4) {
      return true;
    }

    return false;
  }

  /// Remove duplicates while keeping order
  static List<String> _deduplicate(List<String> lines) {
    final seen = <String>{};
    final result = <String>[];

    for (final line in lines) {
      final key = line.toLowerCase();
      if (!seen.contains(key)) {
        seen.add(key);
        result.add(line);
      }
    }

    return result;
  }
}