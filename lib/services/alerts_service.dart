import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class AlertsService {
  static const String _storageKey = 'price_alerts';

  Future<List<Map<String, dynamic>>> getAlerts() async {
    final prefs = await SharedPreferences.getInstance();
    final storedAlerts = prefs.getStringList(_storageKey) ?? [];

    return storedAlerts.map((alertJson) {
      final decoded = jsonDecode(alertJson);
      return Map<String, dynamic>.from(decoded as Map);
    }).toList();
  }

  Future<void> addAlert({
    required String cardId,
    required double targetPrice,
    required String type,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final alerts = await getAlerts();

    final normalizedCardId = cardId.trim();
    final normalizedType = type.trim().toLowerCase();

    if (normalizedCardId.isEmpty) {
      throw Exception('Card id is required');
    }

    if (targetPrice < 0) {
      throw Exception('Target price must be 0 or higher');
    }

    if (normalizedType != 'above' && normalizedType != 'below') {
      throw Exception('Alert type must be "above" or "below"');
    }

    alerts.add({
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'cardId': normalizedCardId,
      'targetPrice': targetPrice,
      'type': normalizedType,
      'createdAt': DateTime.now().toIso8601String(),
    });

    await prefs.setStringList(
      _storageKey,
      alerts.map((alert) => jsonEncode(alert)).toList(),
    );
  }

  Future<void> removeAlert(String alertId) async {
    final prefs = await SharedPreferences.getInstance();
    final alerts = await getAlerts();

    alerts.removeWhere(
      (alert) => (alert['id'] ?? '').toString() == alertId,
    );

    await prefs.setStringList(
      _storageKey,
      alerts.map((alert) => jsonEncode(alert)).toList(),
    );
  }

  Future<List<Map<String, dynamic>>> getAlertsForCard(String cardId) async {
    final alerts = await getAlerts();

    return alerts.where((alert) {
      return (alert['cardId'] ?? '').toString() == cardId;
    }).toList();
  }

  Future<bool> hasAlertsForCard(String cardId) async {
    final alerts = await getAlertsForCard(cardId);
    return alerts.isNotEmpty;
  }

  Future<void> clearAlerts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}