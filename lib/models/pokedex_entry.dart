class PokedexEntry {
  final String id;
  final String name;
  final String setName;
  final String cardNumber;
  final String imageUrl;
  final double rawMarketPrice;
  final int quantity;
  final DateTime dateAdded;

  const PokedexEntry({
    required this.id,
    required this.name,
    required this.setName,
    required this.cardNumber,
    required this.imageUrl,
    required this.rawMarketPrice,
    required this.quantity,
    required this.dateAdded,
  });

  double get totalValue => rawMarketPrice * quantity;

  PokedexEntry copyWith({
    String? id,
    String? name,
    String? setName,
    String? cardNumber,
    String? imageUrl,
    double? rawMarketPrice,
    int? quantity,
    DateTime? dateAdded,
  }) {
    return PokedexEntry(
      id: id ?? this.id,
      name: name ?? this.name,
      setName: setName ?? this.setName,
      cardNumber: cardNumber ?? this.cardNumber,
      imageUrl: imageUrl ?? this.imageUrl,
      rawMarketPrice: rawMarketPrice ?? this.rawMarketPrice,
      quantity: quantity ?? this.quantity,
      dateAdded: dateAdded ?? this.dateAdded,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'setName': setName,
      'cardNumber': cardNumber,
      'imageUrl': imageUrl,
      'rawMarketPrice': rawMarketPrice,
      'quantity': quantity,
      'dateAdded': dateAdded.toIso8601String(),
    };
  }

  factory PokedexEntry.fromMap(Map<String, dynamic> map) {
    return PokedexEntry(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      setName: map['setName'] as String? ?? '',
      cardNumber: map['cardNumber'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      rawMarketPrice: (map['rawMarketPrice'] as num?)?.toDouble() ?? 0.0,
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      dateAdded:
          DateTime.tryParse(map['dateAdded'] as String? ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => toMap();

  factory PokedexEntry.fromJson(Map<String, dynamic> json) {
    return PokedexEntry.fromMap(json);
  }
}