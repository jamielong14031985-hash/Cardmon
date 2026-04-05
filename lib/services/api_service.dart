import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/scanned_card.dart';

class CardMatchService {
  CardMatchService({
    http.Client? client,
    String? apiKey,
  })  : _client = client ?? http.Client(),
        _apiKey = apiKey ?? const String.fromEnvironment('POKEMON_TCG_API_KEY');

  final http.Client _client;
  final String _apiKey;

  static const String _baseUrl = 'https://api.pokemontcg.io/v2/cards';

  Future<ScannedCard?> matchCardFromText(String text) async {
    final candidates = await matchCardCandidatesFromText(text);
    return candidates.isEmpty ? null : candidates.first;
  }

  Future<List<ScannedCard>> matchCardCandidatesFromText(String text) async {
    final normalizedText = _normalize(text);
    if (normalizedText.isEmpty) return [];

    final extractedCardNumber = _extractCardNumber(normalizedText);
    final extractedName = _extractBestPokemonName(normalizedText);

    if (extractedName == null && extractedCardNumber == null) {
      return [];
    }

    final candidates = <ScannedCard>[];

    if (extractedName != null && extractedCardNumber != null) {
      candidates.addAll(
        await _searchCards(
          name: extractedName,
          cardNumber: extractedCardNumber,
          pageSize: 12,
        ),
      );
    }

    if (candidates.isEmpty && extractedName != null) {
      candidates.addAll(
        await _searchCards(
          name: extractedName,
          pageSize: 15,
        ),
      );
    }

    if (candidates.isEmpty && extractedCardNumber != null) {
      candidates.addAll(
        await _searchCards(
          cardNumber: extractedCardNumber,
          pageSize: 15,
        ),
      );
    }

    if (candidates.isEmpty) {
      return [];
    }

    final ranked = _rankCandidates(
      ocrText: normalizedText,
      candidates: candidates,
      extractedName: extractedName,
      extractedCardNumber: extractedCardNumber,
    );

    return ranked.take(5).toList();
  }

  Future<List<ScannedCard>> _searchCards({
    String? name,
    String? cardNumber,
    int pageSize = 10,
  }) async {
    final query = _buildSearchQuery(
      name: name,
      cardNumber: cardNumber,
    );

    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'q': query,
        'pageSize': '$pageSize',
        'orderBy': '-set.releaseDate',
        'select': 'id,name,number,images,set,tcgplayer,cardmarket,rarity',
      },
    );

    final headers = <String, String>{
      'Accept': 'application/json',
    };

    if (_apiKey.isNotEmpty) {
      headers['X-Api-Key'] = _apiKey;
    }

    final response = await _client.get(uri, headers: headers);

    if (response.statusCode != 200) {
      throw Exception(
        'Card lookup failed (${response.statusCode}): ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final data = (decoded['data'] as List<dynamic>? ?? []);

    return data
        .whereType<Map<String, dynamic>>()
        .map(_mapApiCardToScannedCard)
        .where((card) => card.id.isNotEmpty && card.name.isNotEmpty)
        .toList();
  }

  String _buildSearchQuery({
    String? name,
    String? cardNumber,
  }) {
    final parts = <String>[];

    if (name != null && name.trim().isNotEmpty) {
      final escapedName = name.replaceAll('"', r'\"').trim();
      parts.add('name:"$escapedName"');
    }

    if (cardNumber != null && cardNumber.trim().isNotEmpty) {
      final numberOnly = cardNumber.split('/').first.trim();
      if (numberOnly.isNotEmpty) {
        parts.add('number:"$numberOnly"');
      }
    }

    if (parts.isEmpty) {
      return 'supertype:Pokémon';
    }

    return parts.join(' ');
  }

  List<ScannedCard> _rankCandidates({
    required String ocrText,
    required List<ScannedCard> candidates,
    required String? extractedName,
    required String? extractedCardNumber,
  }) {
    final scored = candidates.map((card) {
      int score = 0;

      final normalizedName = _normalize(card.name);
      final normalizedSet = _normalize(card.setName);
      final normalizedNumber = _normalize(card.cardNumber);

      if (extractedName != null &&
          _normalize(extractedName) == normalizedName) {
        score += 120;
      }

      if (ocrText.contains(normalizedName)) {
        score += 100;
      } else if (_looksLikePossibleOcrMistakeMatch(ocrText, normalizedName)) {
        score += 35;
      }

      if (extractedCardNumber != null) {
        final extractedLeading =
            _normalize(extractedCardNumber.split('/').first);
        final candidateLeading =
            _normalize(card.cardNumber.split('/').first);

        if (extractedLeading == candidateLeading) {
          score += 110;
        }
      }

      if (ocrText.contains(normalizedNumber)) {
        score += 70;
      }

      if (normalizedSet.isNotEmpty && ocrText.contains(normalizedSet)) {
        score += 30;
      }

      if (card.rawMarketPrice > 0) {
        score += 5;
      }

      return MapEntry(card, score);
    }).toList();

    scored.sort((a, b) => b.value.compareTo(a.value));

    return scored
        .where((entry) => entry.value >= 60)
        .map((entry) => entry.key)
        .toList();
  }

  ScannedCard _mapApiCardToScannedCard(Map<String, dynamic> card) {
    final set = (card['set'] as Map<String, dynamic>? ?? {});
    final images = (card['images'] as Map<String, dynamic>? ?? {});
    final tcgplayer = (card['tcgplayer'] as Map<String, dynamic>? ?? {});
    final cardmarket = (card['cardmarket'] as Map<String, dynamic>? ?? {});

    return ScannedCard(
      id: (card['id'] ?? '').toString(),
      name: (card['name'] ?? '').toString(),
      setName: (set['name'] ?? '').toString(),
      cardNumber: (card['number'] ?? '').toString(),
      imageUrl: (images['large'] ?? images['small'] ?? '').toString(),
      rawMarketPrice: _extractBestRawPrice(
        tcgplayer: tcgplayer,
        cardmarket: cardmarket,
      ),
    );
  }

  double _extractBestRawPrice({
    required Map<String, dynamic> tcgplayer,
    required Map<String, dynamic> cardmarket,
  }) {
    final tcgPrices = (tcgplayer['prices'] as Map<String, dynamic>? ?? {});
    final cardmarketPrices =
        (cardmarket['prices'] as Map<String, dynamic>? ?? {});

    const preferredTcgTypes = [
      'normal',
      'holofoil',
      'reverseHolofoil',
      '1stEditionHolofoil',
      '1stEditionNormal',
    ];

    for (final type in preferredTcgTypes) {
      final bucket = tcgPrices[type];
      if (bucket is Map<String, dynamic>) {
        final market = _asDouble(bucket['market']);
        if (market != null && market > 0) return market;

        final mid = _asDouble(bucket['mid']);
        if (mid != null && mid > 0) return mid;

        final low = _asDouble(bucket['low']);
        if (low != null && low > 0) return low;
      }
    }

    final cmCandidates = [
      cardmarketPrices['trendPrice'],
      cardmarketPrices['averageSellPrice'],
      cardmarketPrices['lowPrice'],
      cardmarketPrices['avg30'],
      cardmarketPrices['avg7'],
      cardmarketPrices['avg1'],
    ];

    for (final value in cmCandidates) {
      final parsed = _asDouble(value);
      if (parsed != null && parsed > 0) return parsed;
    }

    return 0.0;
  }

  String _normalize(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9/ ]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  String? _extractCardNumber(String text) {
    final slashMatch = RegExp(r'\b\d{1,3}/\d{1,3}\b').firstMatch(text);
    if (slashMatch != null) {
      return slashMatch.group(0);
    }

    final looseMatch = RegExp(r'\b\d{1,3}\b').allMatches(text).toList();
    if (looseMatch.isNotEmpty) {
      return looseMatch.first.group(0);
    }

    return null;
  }

  String? _extractBestPokemonName(String text) {
    const knownNames = [
      'charizard',
      'pikachu',
      'blastoise',
      'venusaur',
      'mewtwo',
      'gyarados',
      'raichu',
      'bulbasaur',
      'charmander',
      'charmeleon',
      'squirtle',
      'wartortle',
      'dragonite',
      'alakazam',
      'machamp',
      'ninetales',
      'nidoking',
      'pidgeotto',
      'arcanine',
      'growlithe',
      'magikarp',
      'porygon',
      'onix',
      'starmie',
      'electabuzz',
      'electrode',
      'zapdos',
      'beedrill',
      'pidgey',
      'rattata',
      'sandshrew',
      'voltorb',
      'eevee',
      'snorlax',
      'jigglypuff',
      'meowth',
      'psyduck',
      'lapras',
      'vaporeon',
      'jolteon',
      'flareon',
      'moltres',
      'articuno',
    ];

    for (final name in knownNames) {
      if (text.contains(name)) {
        return _titleCase(name);
      }
    }

    final words = text.split(' ');
    for (final candidate in knownNames) {
      for (final word in words) {
        if (word.length >= 4 &&
            _levenshteinDistance(word, candidate) <= 2) {
          return _titleCase(candidate);
        }
      }
    }

    return null;
  }

  bool _looksLikePossibleOcrMistakeMatch(String text, String cardName) {
    final words = text.split(' ');
    final targetWords = cardName.split(' ');

    for (final target in targetWords) {
      for (final word in words) {
        if (word.length >= 4 &&
            target.length >= 4 &&
            _levenshteinDistance(word, target) <= 2) {
          return true;
        }
      }
    }

    return false;
  }

  int _levenshteinDistance(String s, String t) {
    if (s == t) return 0;
    if (s.isEmpty) return t.length;
    if (t.isEmpty) return s.length;

    final rows = s.length + 1;
    final cols = t.length + 1;
    final matrix = List.generate(
      rows,
      (_) => List<int>.filled(cols, 0),
    );

    for (int i = 0; i < rows; i++) {
      matrix[i][0] = i;
    }

    for (int j = 0; j < cols; j++) {
      matrix[0][j] = j;
    }

    for (int i = 1; i < rows; i++) {
      for (int j = 1; j < cols; j++) {
        final cost = s[i - 1] == t[j - 1] ? 0 : 1;
        matrix[i][j] = [
          matrix[i - 1][j] + 1,
          matrix[i][j - 1] + 1,
          matrix[i - 1][j - 1] + cost,
        ].reduce((a, b) => a < b ? a : b);
      }
    }

    return matrix[rows - 1][cols - 1];
  }

  double? _asDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  String _titleCase(String value) {
    if (value.isEmpty) return value;
    return value
        .split(' ')
        .map((word) =>
            word.isEmpty ? word : '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  void dispose() {
    _client.close();
  }
}