import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class PriceHistoryService {
  static const String _storagePrefix = 'price_history_';

  Future<List<double>> getPriceHistory(String cardId) async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList('$_storagePrefix$cardId') ?? [];

    return stored
        .map((item) {
          try {
            final decoded = jsonDecode(item);

            if (decoded is Map<String, dynamic>) {
              final price = decoded['price'];
              if (price is num) return price.toDouble();
              return double.tryParse(price.toString()) ?? 0.0;
            }

            if (decoded is num) return decoded.toDouble();
            return double.tryParse(decoded.toString()) ?? 0.0;
          } catch (_) {
            return double.tryParse(item) ?? 0.0;
          }
        })
        .where((price) => price >= 0)
        .toList();
  }

  Future<void> addPricePoint(String cardId, double price) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_storagePrefix$cardId';
    final stored = prefs.getStringList(key) ?? [];

    stored.add(jsonEncode({
      'price': price,
      'timestamp': DateTime.now().toIso8601String(),
    }));

    await prefs.setStringList(key, stored);
  }

  Future<void> savePriceHistory(String cardId, List<double> prices) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_storagePrefix$cardId';

    final encoded = prices
        .map(
          (price) => jsonEncode({
            'price': price,
            'timestamp': DateTime.now().toIso8601String(),
          }),
        )
        .toList();

    await prefs.setStringList(key, encoded);
  }

  Future<void> clearPriceHistory(String cardId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_storagePrefix$cardId');
  }

  Future<Map<String, dynamic>?> getLatestPricePoint(String cardId) async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList('$_storagePrefix$cardId') ?? [];

    if (stored.isEmpty) return null;

    try {
      final decoded = jsonDecode(stored.last);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {
      final price = double.tryParse(stored.last);
      if (price != null) {
        return {
          'price': price,
          'timestamp': null,
        };
      }
    }

    return null;
  }
}