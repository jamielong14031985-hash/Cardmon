import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'pokemon_card_parser.dart';

class CardCollectionService {
  static const String _storageKey = 'pokemon_card_collection';

  Future<List<PokemonCardData>> getCards() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_storageKey) ?? [];

    final cards = rawList
        .map((item) => PokemonCardData.fromJson(jsonDecode(item)))
        .toList();

    cards.sort((a, b) => b.scannedAt.compareTo(a.scannedAt));
    return cards;
  }

  Future<bool> saveCard(PokemonCardData card) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await getCards();

    final alreadyExists = existing.any((e) => e.uniqueKey == card.uniqueKey);
    if (alreadyExists) {
      return false;
    }

    existing.insert(0, card);

    final encoded =
        existing.map((e) => jsonEncode(e.toJson())).toList(growable: false);

    await prefs.setStringList(_storageKey, encoded);
    return true;
  }

  Future<void> deleteCard(String uniqueKey) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await getCards();
    existing.removeWhere((e) => e.uniqueKey == uniqueKey);

    final encoded =
        existing.map((e) => jsonEncode(e.toJson())).toList(growable: false);

    await prefs.setStringList(_storageKey, encoded);
  }

  Future<void> clearCollection() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}