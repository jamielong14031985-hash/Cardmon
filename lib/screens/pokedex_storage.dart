import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class PokedexStorage {
  static const String _key = 'saved_pokedex';

  static Future<void> saveCardIds(List<String> cardIds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(cardIds));
  }

  static Future<List<String>> loadCardIds() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);

    if (raw == null || raw.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  static Future<void> addCardId(String cardId) async {
    final current = await loadCardIds();
    if (!current.contains(cardId)) {
      current.add(cardId);
      await saveCardIds(current);
    }
  }

  static Future<void> removeCardId(String cardId) async {
    final current = await loadCardIds();
    current.remove(cardId);
    await saveCardIds(current);
  }

  static Future<bool> containsCardId(String cardId) async {
    final current = await loadCardIds();
    return current.contains(cardId);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}