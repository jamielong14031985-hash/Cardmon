class PokemonCard {
  final String id;
  final String name;
  final String series;
  final String setName;
  final String number;
  final String rarity;
  final String imageUrl;
  final List<String> types;
  final bool isShiny;
  final bool isHolo;
  final double? marketPrice;

  const PokemonCard({
    required this.id,
    required this.name,
    required this.series,
    required this.setName,
    required this.number,
    required this.rarity,
    required this.imageUrl,
    required this.types,
    required this.isShiny,
    required this.isHolo,
    required this.marketPrice,
  });

  String get finishLabel {
    if (isShiny && isHolo) return 'Shiny • Holo';
    if (isShiny) return 'Shiny';
    if (isHolo) return 'Holo';
    return 'Standard';
  }

  static Map<String, dynamic> _asStringMap(dynamic value) {
    if (value is Map) {
      return value.map(
        (key, val) => MapEntry(key.toString(), val),
      );
    }
    return <String, dynamic>{};
  }

  static List<String> _asStringList(dynamic value) {
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    return <String>[];
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static double? _firstPriceFromMap(Map<String, dynamic> prices) {
    const preferredKeys = <String>[
      'holofoil',
      'reverseHolofoil',
      '1stEditionHolofoil',
      '1stEditionNormal',
      'normal',
    ];

    double? readEntry(dynamic entry) {
      final map = _asStringMap(entry);
      if (map.isEmpty) return null;

      return _toDouble(map['market']) ??
          _toDouble(map['mid']) ??
          _toDouble(map['low']) ??
          _toDouble(map['high']);
    }

    for (final key in preferredKeys) {
      final found = readEntry(prices[key]);
      if (found != null) return found;
    }

    for (final entry in prices.values) {
      final found = readEntry(entry);
      if (found != null) return found;
    }

    return null;
  }

  static double? _extractMarketPrice(Map<String, dynamic> json) {
    final tcgplayer = _asStringMap(json['tcgplayer']);
    final tcgplayerPrices = _asStringMap(tcgplayer['prices']);

    final tcgPrice = _firstPriceFromMap(tcgplayerPrices);
    if (tcgPrice != null) return tcgPrice;

    final cardmarket = _asStringMap(json['cardmarket']);
    final cardmarketPrices = _asStringMap(cardmarket['prices']);

    return _toDouble(cardmarketPrices['averageSellPrice']) ??
        _toDouble(cardmarketPrices['avg1']) ??
        _toDouble(cardmarketPrices['avg7']) ??
        _toDouble(cardmarketPrices['avg30']) ??
        _toDouble(cardmarketPrices['trendPrice']) ??
        _toDouble(cardmarketPrices['lowPrice']) ??
        _toDouble(cardmarketPrices['suggestedPrice']);
  }

  factory PokemonCard.fromJson(Map<String, dynamic> json) {
    final setData = _asStringMap(json['set']);
    final images = _asStringMap(json['images']);
    final tcgplayer = _asStringMap(json['tcgplayer']);
    final prices = _asStringMap(tcgplayer['prices']);

    final rarity = (json['rarity'] ?? '').toString();
    final subtypes = _asStringList(json['subtypes']);
    final types = _asStringList(json['types']);

    final shinyByRarity = rarity.toLowerCase().contains('shiny');
    final shinyBySubtype =
        subtypes.any((s) => s.toLowerCase().contains('shiny'));

    final holoByRarity = rarity.toLowerCase().contains('holo');
    final holoByPriceKey = prices.keys.any(
      (key) =>
          key.toLowerCase().contains('holo') ||
          key.toLowerCase().contains('reverseholo') ||
          key.toLowerCase().contains('1steditionholofoil'),
    );

    return PokemonCard(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      series: (setData['series'] ?? '').toString(),
      setName: (setData['name'] ?? '').toString(),
      number: (json['number'] ?? '').toString(),
      rarity: rarity,
      imageUrl: (images['small'] ?? images['large'] ?? '').toString(),
      types: types,
      isShiny: shinyByRarity || shinyBySubtype,
      isHolo: holoByRarity || holoByPriceKey,
      marketPrice: _extractMarketPrice(json),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'series': series,
      'setName': setName,
      'number': number,
      'rarity': rarity,
      'imageUrl': imageUrl,
      'types': types,
      'isShiny': isShiny,
      'isHolo': isHolo,
      'marketPrice': marketPrice,
    };
  }

  factory PokemonCard.fromMap(Map<String, dynamic> map) {
    return PokemonCard(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      series: (map['series'] ?? '').toString(),
      setName: (map['setName'] ?? '').toString(),
      number: (map['number'] ?? '').toString(),
      rarity: (map['rarity'] ?? '').toString(),
      imageUrl: (map['imageUrl'] ?? '').toString(),
      types: _asStringList(map['types']),
      isShiny: map['isShiny'] as bool? ?? false,
      isHolo: map['isHolo'] as bool? ?? false,
      marketPrice: _toDouble(map['marketPrice']),
    );
  }
}