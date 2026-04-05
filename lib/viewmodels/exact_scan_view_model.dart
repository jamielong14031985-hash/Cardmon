import 'package:flutter/foundation.dart';

import '../models/pokemon_card.dart';
import '../services/card_match_service.dart';
import '../services/card_scanner_service.dart';
import '../services/pokemon_card_parser.dart';

class ExactScanViewModel extends ChangeNotifier {
  ExactScanViewModel({
    CardScannerService? scanner,
    CardMatchService? matcher,
  })  : _scanner = scanner ?? CardScannerService(),
        _matcher = matcher ?? CardMatchService();

  final CardScannerService _scanner;
  final CardMatchService _matcher;

  bool _loading = false;
  String? _error;
  String? _rawText;
  dynamic _parsedCard;
  PokemonCard? _matchedCard;

  bool get loading => _loading;
  String? get error => _error;
  String? get rawText => _rawText;
  dynamic get parsedCard => _parsedCard;
  PokemonCard? get matchedCard => _matchedCard;

  Future<void> scan() async {
    _loading = true;
    _error = null;
    _rawText = null;
    _parsedCard = null;
    _matchedCard = null;
    notifyListeners();

    try {
      final text = await _scanner.scanPhotoAndExtractText();

      if (text == null || text.trim().isEmpty) {
        _error = 'No text could be extracted from the card image.';
        return;
      }

      _rawText = text;

      final parsed = PokemonCardParser.parse(text);
      _parsedCard = parsed;
      notifyListeners();

      final bool looksValid = parsed.looksValid == true;

      // ✅ FIXED: removed useless ?? ''
      final String name = parsed.name.toString();
      final String number = parsed.cardNumber.toString();

      if (!looksValid) {
        _error = 'Could not read enough card details from the image.';
        return;
      }

      if (name.isEmpty ||
          number.isEmpty ||
          name == 'Unknown' ||
          number == 'Unknown') {
        _error = 'Could not extract the card name and number clearly enough.';
        return;
      }

      final result = await _matcher.findExactCard(
        name: name,
        number: number,
      );

      if (result == null) {
        _error = 'No exact card match was found.';
        return;
      }

      if (result is PokemonCard) {
        _matchedCard = result;
      } else if (result is Map<String, dynamic>) {
        _matchedCard = PokemonCard.fromJson(result);
      } else {
        _error = 'Card match result was in an unsupported format.';
      }
    } catch (e) {
      _error = 'Scan failed: $e';
      debugPrint('Exact scan error: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void clear() {
    _loading = false;
    _error = null;
    _rawText = null;
    _parsedCard = null;
    _matchedCard = null;
    notifyListeners();
  }
}