class PokemonCardData {
  final String name;
  final String hp;
  final String cardNumber;
  final String rarity;
  final String supertype;
  final List<String> subtypes;
  final List<String> attacks;
  final List<String> abilities;
  final String weakness;
  final String resistance;
  final String retreatCost;
  final String rawText;
  final DateTime scannedAt;

  const PokemonCardData({
    required this.name,
    required this.hp,
    required this.cardNumber,
    required this.rarity,
    required this.supertype,
    required this.subtypes,
    required this.attacks,
    required this.abilities,
    required this.weakness,
    required this.resistance,
    required this.retreatCost,
    required this.rawText,
    required this.scannedAt,
  });

  factory PokemonCardData.empty({String rawText = ''}) {
    return PokemonCardData(
      name: 'Unknown',
      hp: 'Unknown',
      cardNumber: 'Unknown',
      rarity: 'Unknown',
      supertype: 'Unknown',
      subtypes: const [],
      attacks: const [],
      abilities: const [],
      weakness: 'Unknown',
      resistance: 'Unknown',
      retreatCost: 'Unknown',
      rawText: rawText,
      scannedAt: DateTime.now(),
    );
  }

  factory PokemonCardData.fromJson(Map<String, dynamic> json) {
    return PokemonCardData(
      name: json['name'] as String? ?? 'Unknown',
      hp: json['hp'] as String? ?? 'Unknown',
      cardNumber: json['cardNumber'] as String? ?? 'Unknown',
      rarity: json['rarity'] as String? ?? 'Unknown',
      supertype: json['supertype'] as String? ?? 'Unknown',
      subtypes: (json['subtypes'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      attacks: (json['attacks'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      abilities: (json['abilities'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      weakness: json['weakness'] as String? ?? 'Unknown',
      resistance: json['resistance'] as String? ?? 'Unknown',
      retreatCost: json['retreatCost'] as String? ?? 'Unknown',
      rawText: json['rawText'] as String? ?? '',
      scannedAt: DateTime.tryParse(json['scannedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'hp': hp,
      'cardNumber': cardNumber,
      'rarity': rarity,
      'supertype': supertype,
      'subtypes': subtypes,
      'attacks': attacks,
      'abilities': abilities,
      'weakness': weakness,
      'resistance': resistance,
      'retreatCost': retreatCost,
      'rawText': rawText,
      'scannedAt': scannedAt.toIso8601String(),
    };
  }

  String get uniqueKey {
    final safeName = name.trim().toLowerCase();
    final safeNumber = cardNumber.trim().toLowerCase();
    return '$safeName|$safeNumber';
  }

  bool get looksValid {
    int score = 0;
    if (name != 'Unknown') score++;
    if (hp != 'Unknown') score++;
    if (cardNumber != 'Unknown') score++;
    if (attacks.isNotEmpty || abilities.isNotEmpty) score++;
    return score >= 2;
  }

  PokemonCardData copyWith({
    String? name,
    String? hp,
    String? cardNumber,
    String? rarity,
    String? supertype,
    List<String>? subtypes,
    List<String>? attacks,
    List<String>? abilities,
    String? weakness,
    String? resistance,
    String? retreatCost,
    String? rawText,
    DateTime? scannedAt,
  }) {
    return PokemonCardData(
      name: name ?? this.name,
      hp: hp ?? this.hp,
      cardNumber: cardNumber ?? this.cardNumber,
      rarity: rarity ?? this.rarity,
      supertype: supertype ?? this.supertype,
      subtypes: subtypes ?? this.subtypes,
      attacks: attacks ?? this.attacks,
      abilities: abilities ?? this.abilities,
      weakness: weakness ?? this.weakness,
      resistance: resistance ?? this.resistance,
      retreatCost: retreatCost ?? this.retreatCost,
      rawText: rawText ?? this.rawText,
      scannedAt: scannedAt ?? this.scannedAt,
    );
  }
}

class PokemonCardParser {
  static const List<String> _knownRarities = [
    'Common',
    'Uncommon',
    'Rare',
    'Double Rare',
    'Ultra Rare',
    'Illustration Rare',
    'Special Illustration Rare',
    'Hyper Rare',
    'Promo',
  ];

  static const List<String> _knownSupertypes = [
    'Pokémon',
    'Pokemon',
    'Trainer',
    'Energy',
  ];

  static const List<String> _knownSubtypes = [
    'Basic',
    'Stage 1',
    'Stage 2',
    'Item',
    'Supporter',
    'Stadium',
    'Special Energy',
    'EX',
    'GX',
    'V',
    'VMAX',
    'VSTAR',
    'Radiant',
    'Ancient',
    'Future',
    'Baby',
    'Mega',
    'BREAK',
    'LEGEND',
    'Restored',
    'Fusion Strike',
    'Single Strike',
    'Rapid Strike',
  ];

  static PokemonCardData parse(String rawText) {
    if (rawText.trim().isEmpty) {
      return PokemonCardData.empty(rawText: rawText);
    }

    final normalized = _normalizeText(rawText);
    final lines = _lines(normalized);

    final name = _extractName(lines);
    final hp = _extractHp(normalized);
    final cardNumber = _extractCardNumber(normalized);
    final rarity = _extractRarity(normalized);
    final supertype = _extractSupertype(normalized);
    final subtypes = _extractSubtypes(normalized);
    final abilities = _extractAbilities(lines);
    final attacks = _extractAttacks(lines);
    final weakness = _extractWeakness(normalized);
    final resistance = _extractResistance(normalized);
    final retreatCost = _extractRetreatCost(normalized);

    return PokemonCardData(
      name: name,
      hp: hp,
      cardNumber: cardNumber,
      rarity: rarity,
      supertype: supertype,
      subtypes: subtypes,
      attacks: attacks,
      abilities: abilities,
      weakness: weakness,
      resistance: resistance,
      retreatCost: retreatCost,
      rawText: rawText,
      scannedAt: DateTime.now(),
    );
  }

  static String _normalizeText(String text) {
    return text
        .replaceAll('\r', '\n')
        .replaceAll('é', 'e')
        .replaceAll('×', 'x')
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r'\n+'), '\n')
        .trim();
  }

  static List<String> _lines(String text) {
    return text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  static String _extractName(List<String> lines) {
    for (final line in lines.take(10)) {
      final cleaned = line.trim();
      final lower = cleaned.toLowerCase();

      if (_isNoiseLine(lower)) continue;
      if (RegExp(r'\b(hp|weakness|resistance|retreat)\b').hasMatch(lower)) {
        continue;
      }
      if (RegExp(r'^\d+/\d+$').hasMatch(cleaned)) continue;
      if (RegExp(r'^[0-9\s]+$').hasMatch(cleaned)) continue;

      final mostlyNameLike =
          RegExp(r"^[A-Za-z0-9\-\.\'\s♀♂]+$").hasMatch(cleaned);
      final reasonableLength = cleaned.length >= 2 && cleaned.length <= 28;
      final hasLetter = RegExp(r'[A-Za-z]').hasMatch(cleaned);

      if (mostlyNameLike && reasonableLength && hasLetter) {
        return cleaned;
      }
    }

    return 'Unknown';
  }

  static bool _isNoiseLine(String lower) {
    const blocked = [
      'pokemon',
      'pokémon',
      'trainer',
      'energy',
      'ability',
      'attacks',
      'weakness',
      'resistance',
      'retreat cost',
      'retreat',
      'rule',
      'basic',
      'stage 1',
      'stage 2',
    ];

    return blocked.any((e) => lower == e);
  }

  static String _extractHp(String text) {
    final match1 =
        RegExp(r'\bHP\s?(\d{2,4})\b', caseSensitive: false).firstMatch(text);
    if (match1 != null) return match1.group(1)!;

    final match2 =
        RegExp(r'\b(\d{2,4})\s?HP\b', caseSensitive: false).firstMatch(text);
    if (match2 != null) return match2.group(1)!;

    return 'Unknown';
  }

  static String _extractCardNumber(String text) {
    final patterns = [
      RegExp(r'\b(\d{1,3}/\d{1,3})\b'),
      RegExp(r'\b([A-Z]{2,6}\d{1,3})\b'),
      RegExp(r'\b([A-Z]{2,6}\s?\d{1,3})\b'),
      RegExp(r'\b(TG\d{1,2}/TG\d{1,2})\b', caseSensitive: false),
      RegExp(r'\b(GG\d{1,2}/GG\d{1,2})\b', caseSensitive: false),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        return match.group(1)!.replaceAll(' ', '');
      }
    }

    return 'Unknown';
  }

  static String _extractRarity(String text) {
    final lower = text.toLowerCase();

    for (final rarity in _knownRarities.reversed) {
      if (lower.contains(rarity.toLowerCase())) {
        return rarity;
      }
    }

    return 'Unknown';
  }

  static String _extractSupertype(String text) {
    final lower = text.toLowerCase();

    for (final type in _knownSupertypes) {
      if (lower.contains(type.toLowerCase())) {
        if (type.toLowerCase() == 'pokemon') return 'Pokémon';
        return type;
      }
    }

    if (RegExp(r'\bHP\s?\d+\b', caseSensitive: false).hasMatch(text)) {
      return 'Pokémon';
    }

    return 'Unknown';
  }

  static List<String> _extractSubtypes(String text) {
    final lower = text.toLowerCase();
    final found = <String>[];

    for (final subtype in _knownSubtypes) {
      if (lower.contains(subtype.toLowerCase())) {
        found.add(subtype);
      }
    }

    return found;
  }

  static List<String> _extractAbilities(List<String> lines) {
    final abilities = <String>[];

    for (int i = 0; i < lines.length; i++) {
      final current = lines[i].trim();

      if (current.toLowerCase() == 'ability') {
        final next = i + 1 < lines.length ? lines[i + 1].trim() : '';
        if (_isLikelyTitle(next) && !_containsDamage(next)) {
          if (!abilities.contains(next)) {
            abilities.add(next);
          }
        }
        continue;
      }

      final lower = current.toLowerCase();
      if (lower.startsWith('ability:')) {
        final abilityName = current.substring(8).trim();
        if (abilityName.isNotEmpty && !abilities.contains(abilityName)) {
          abilities.add(abilityName);
        }
      }
    }

    return abilities;
  }

  static List<String> _extractAttacks(List<String> lines) {
    final attacks = <String>[];

    for (int i = 0; i < lines.length; i++) {
      final current = lines[i].trim();
      final lower = current.toLowerCase();

      if (_isNoiseLine(lower)) continue;
      if (lower == 'ability') continue;
      if (!_isLikelyTitle(current)) continue;

      final next = i + 1 < lines.length ? lines[i + 1].trim() : '';
      final prev = i - 1 >= 0 ? lines[i - 1].trim() : '';

      final likelyAttack = _containsDamage(current) ||
          _containsDamage(next) ||
          _looksLikeAttackWord(current) ||
          _isEnergyCostLine(prev);

      if (likelyAttack && !_looksLikeRuleText(current)) {
        final attackName = _removeInlineDamage(current);
        if (attackName.isNotEmpty && !attacks.contains(attackName)) {
          attacks.add(attackName);
        }
      }
    }

    return attacks;
  }

  static bool _isLikelyTitle(String text) {
    if (text.isEmpty) return false;
    if (text.length > 42) return false;
    if (!RegExp(r'[A-Za-z]').hasMatch(text)) return false;
    if (!RegExp(r"^[A-Za-z0-9\-\',\.\s♀♂\+x]+$").hasMatch(text)) return false;
    if (RegExp(r'^\d+$').hasMatch(text)) return false;
    return true;
  }

  static bool _containsDamage(String text) {
    return RegExp(r'\b\d{1,3}(\+|x)?\b').hasMatch(text);
  }

  static bool _isEnergyCostLine(String text) {
    final lower = text.toLowerCase();
    return lower.contains('colorless') ||
        lower.contains('grass') ||
        lower.contains('fire') ||
        lower.contains('water') ||
        lower.contains('lightning') ||
        lower.contains('psychic') ||
        lower.contains('fighting') ||
        lower.contains('darkness') ||
        lower.contains('metal');
  }

  static bool _looksLikeAttackWord(String text) {
    final lower = text.toLowerCase();

    const words = [
      'slash',
      'punch',
      'kick',
      'beam',
      'claw',
      'fang',
      'blast',
      'shot',
      'strike',
      'tail',
      'whip',
      'tackle',
      'bite',
      'smash',
      'burn',
      'wave',
      'bolt',
      'cannon',
      'storm',
      'impact',
      'roar',
      'crush',
      'dance',
      'jab',
      'rush',
      'pulse',
    ];

    return words.any((word) => lower.contains(word));
  }

  static bool _looksLikeRuleText(String text) {
    final lower = text.toLowerCase();
    return lower.contains('during your next turn') ||
        lower.contains('you may') ||
        lower.contains('this attack does') ||
        lower.contains('discard') ||
        lower.contains('shuffle') ||
        lower.contains('search your deck');
  }

  static String _removeInlineDamage(String text) {
    return text.replaceAll(RegExp(r'\s+\d{1,3}(\+|x)?\b'), '').trim();
  }

  static String _extractWeakness(String text) {
    final match = RegExp(
      r'Weakness\s+([A-Za-z]+(?:\s?[A-Za-z]+)?(?:\s?[x\+\-]?\d+)?)',
      caseSensitive: false,
    ).firstMatch(text);

    if (match != null) {
      return match.group(1)!.trim();
    }

    return 'Unknown';
  }

  static String _extractResistance(String text) {
    final match = RegExp(
      r'Resistance\s+([A-Za-z]+(?:\s?[A-Za-z]+)?(?:\s?[\-\+]?\d+)?)',
      caseSensitive: false,
    ).firstMatch(text);

    if (match != null) {
      return match.group(1)!.trim();
    }

    return 'Unknown';
  }

  static String _extractRetreatCost(String text) {
    final retreatLine = RegExp(
      r'Retreat Cost\s+([A-Za-z0-9\s]+)',
      caseSensitive: false,
    ).firstMatch(text);

    if (retreatLine != null) {
      return retreatLine.group(1)!.trim();
    }

    final fallback = RegExp(
      r'Retreat\s+([A-Za-z0-9\s]+)',
      caseSensitive: false,
    ).firstMatch(text);

    if (fallback != null) {
      return fallback.group(1)!.trim();
    }

    return 'Unknown';
  }
}