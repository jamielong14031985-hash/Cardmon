import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class TrackedCard {
  final String cardId;
  final String name;
  final String? image;
  final bool isOwned;
  final double? purchasePrice;
  final double? targetPrice;
  final double? currentPrice;
  final int addedAt;

  TrackedCard({
    required this.cardId,
    required this.name,
    this.image,
    required this.isOwned,
    this.purchasePrice,
    this.targetPrice,
    this.currentPrice,
    required this.addedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'cardId': cardId,
      'name': name,
      'image': image,
      'isOwned': isOwned,
      'purchasePrice': purchasePrice,
      'targetPrice': targetPrice,
      'currentPrice': currentPrice,
      'addedAt': addedAt,
    };
  }

  factory TrackedCard.fromJson(Map<String, dynamic> json) {
    return TrackedCard(
      cardId: json['cardId'] as String,
      name: json['name'] as String,
      image: json['image'] as String?,
      isOwned: json['isOwned'] as bool,
      purchasePrice: (json['purchasePrice'] as num?)?.toDouble(),
      targetPrice: (json['targetPrice'] as num?)?.toDouble(),
      currentPrice: (json['currentPrice'] as num?)?.toDouble(),
      addedAt: json['addedAt'] as int,
    );
  }

  TrackedCard copyWith({
    String? cardId,
    String? name,
    String? image,
    bool? isOwned,
    double? purchasePrice,
    double? targetPrice,
    double? currentPrice,
    int? addedAt,
  }) {
    return TrackedCard(
      cardId: cardId ?? this.cardId,
      name: name ?? this.name,
      image: image ?? this.image,
      isOwned: isOwned ?? this.isOwned,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      targetPrice: targetPrice ?? this.targetPrice,
      currentPrice: currentPrice ?? this.currentPrice,
      addedAt: addedAt ?? this.addedAt,
    );
  }
}

class TrackedCardsService {
  static const String _storageKey = 'tracked_cards';

  Future<List<TrackedCard>> loadTrackedCards() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);

    if (raw == null || raw.isEmpty) {
      return [];
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => TrackedCard.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveTrackedCards(List<TrackedCard> cards) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(cards.map((card) => card.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  Future<void> clearTrackedCards() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}