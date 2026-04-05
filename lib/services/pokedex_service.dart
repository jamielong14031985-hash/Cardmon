import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/pokedex_entry.dart';

class PokedexService {
  static const String _storageKey = 'pokedex_collection_v1';

  Future<List<PokedexEntry>> getCollection() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);

    if (raw == null || raw.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw);

      if (decoded is! List) {
        return [];
      }

      return decoded
          .map((item) => PokedexEntry.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> addCard(PokedexEntry card) async {
    final collection = await getCollection();

    final existingIndex = collection.indexWhere((c) => c.id == card.id);

    if (existingIndex >= 0) {
      final existing = collection[existingIndex];
      collection[existingIndex] = existing.copyWith(
        quantity: existing.quantity + card.quantity,
        rawMarketPrice: card.rawMarketPrice,
      );
    } else {
      collection.add(card);
    }

    await _saveCollection(collection);
  }

  Future<void> removeCard(String cardId) async {
    final collection = await getCollection();
    collection.removeWhere((card) => card.id == cardId);
    await _saveCollection(collection);
  }

  Future<void> updateQuantity(String cardId, int quantity) async {
    final collection = await getCollection();
    final index = collection.indexWhere((card) => card.id == cardId);

    if (index == -1) return;

    if (quantity <= 0) {
      collection.removeAt(index);
    } else {
      collection[index] = collection[index].copyWith(quantity: quantity);
    }

    await _saveCollection(collection);
  }

  Future<void> updateCardPrice(String cardId, double price) async {
    final collection = await getCollection();
    final index = collection.indexWhere((card) => card.id == cardId);

    if (index == -1) return;

    collection[index] = collection[index].copyWith(rawMarketPrice: price);

    await _saveCollection(collection);
  }

  Future<void> clearCollection() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  Future<void> _saveCollection(List<PokedexEntry> collection) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded =
        jsonEncode(collection.map((card) => card.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}