import 'dart:async';

import 'alerts_service.dart';
import 'price_history_service.dart';
import 'tracked_cards_service.dart';

class AutoPriceTrackerService {
  AutoPriceTrackerService._();

  static final AutoPriceTrackerService instance = AutoPriceTrackerService._();

  final TrackedCardsService _trackedCardsService = TrackedCardsService();
  final PriceHistoryService _priceHistoryService = PriceHistoryService();
  final AlertsService _alertsService = AlertsService();

  Timer? _timer;
  bool _isChecking = false;

  bool get isRunning => _timer != null;

  void start({
    Duration interval = const Duration(minutes: 15),
  }) {
    stop();

    _timer = Timer.periodic(interval, (_) async {
      await checkPricesNow();
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> checkPricesNow() async {
    if (_isChecking) return;

    _isChecking = true;

    try {
      final trackedCards = await _getTrackedCardsSafe();

      for (final card in trackedCards) {
        final cardMap = Map<String, dynamic>.from(card);
        final cardId = (cardMap['id'] ?? '').toString();

        if (cardId.isEmpty) {
          continue;
        }

        final latestPrice = _extractPrice(cardMap);

        if (latestPrice == null || latestPrice < 0) {
          continue;
        }

        final history = await _getPriceHistorySafe(cardId);
        final shouldAdd = history.isEmpty ||
            (history.last - latestPrice).abs() > 0.0001;

        if (shouldAdd) {
          await _addPricePointSafe(cardId, latestPrice);
        }

        await _checkAlertsForCard(
          cardId: cardId,
          currentPrice: latestPrice,
        );
      }
    } catch (_) {
      // Keep silent so background checks do not crash the app.
    } finally {
      _isChecking = false;
    }
  }

  Future<List<Map<String, dynamic>>> _getTrackedCardsSafe() async {
    final dynamic service = _trackedCardsService;

    dynamic result;
    try {
      result = await service.getTrackedCards();
    } catch (_) {
      try {
        result = await service.fetchTrackedCards();
      } catch (_) {
        try {
          result = await service.loadTrackedCards();
        } catch (_) {
          try {
            result = await service.getAllTrackedCards();
          } catch (_) {
            return <Map<String, dynamic>>[];
          }
        }
      }
    }

    if (result is List<Map<String, dynamic>>) {
      return result;
    }

    if (result is List) {
      return result
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    return <Map<String, dynamic>>[];
  }

  Future<List<double>> _getPriceHistorySafe(String cardId) async {
    final dynamic service = _priceHistoryService;

    dynamic result;
    try {
      result = await service.getPriceHistory(cardId);
    } catch (_) {
      try {
        result = await service.fetchPriceHistory(cardId);
      } catch (_) {
        return <double>[];
      }
    }

    if (result is List<double>) {
      return result;
    }

    if (result is List) {
      return result.map((item) {
        if (item is num) return item.toDouble();
        return double.tryParse(item.toString()) ?? 0.0;
      }).toList();
    }

    return <double>[];
  }

  Future<void> _addPricePointSafe(String cardId, double price) async {
    final dynamic service = _priceHistoryService;

    try {
      await service.addPricePoint(cardId, price);
      return;
    } catch (_) {}

    try {
      await service.savePricePoint(cardId, price);
      return;
    } catch (_) {}

    try {
      await service.appendPrice(cardId, price);
      return;
    } catch (_) {}
  }

  Future<void> _checkAlertsForCard({
    required String cardId,
    required double currentPrice,
  }) async {
    final alerts = await _getAlertsForCardSafe(cardId);

    for (final alert in alerts) {
      final alertId = (alert['id'] ?? '').toString();
      final type = (alert['type'] ?? '').toString().toLowerCase();
      final targetPrice = _toDouble(alert['targetPrice']);

      if (alertId.isEmpty || targetPrice == null) {
        continue;
      }

      final isTriggered = (type == 'above' && currentPrice >= targetPrice) ||
          (type == 'below' && currentPrice <= targetPrice);

      if (isTriggered) {
        await _removeAlertSafe(alertId);
      }
    }
  }

  Future<List<Map<String, dynamic>>> _getAlertsForCardSafe(String cardId) async {
    final dynamic service = _alertsService;

    dynamic result;
    try {
      result = await service.getAlertsForCard(cardId);
    } catch (_) {
      try {
        final allAlerts = await service.getAlerts();
        if (allAlerts is List) {
          result = allAlerts.where((alert) {
            if (alert is! Map) return false;
            return (alert['cardId'] ?? '').toString() == cardId;
          }).toList();
        } else {
          result = <dynamic>[];
        }
      } catch (_) {
        return <Map<String, dynamic>>[];
      }
    }

    if (result is List<Map<String, dynamic>>) {
      return result;
    }

    if (result is List) {
      return result
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    return <Map<String, dynamic>>[];
  }

  Future<void> _removeAlertSafe(String alertId) async {
    final dynamic service = _alertsService;

    try {
      await service.removeAlert(alertId);
      return;
    } catch (_) {}

    try {
      await service.deleteAlert(alertId);
      return;
    } catch (_) {}
  }

  double? _extractPrice(Map<String, dynamic> card) {
    final directPriceKeys = [
      'price',
      'currentPrice',
      'marketPrice',
      'avgPrice',
      'latestPrice',
      'rawMarketPrice',
    ];

    for (final key in directPriceKeys) {
      final value = _toDouble(card[key]);
      if (value != null) {
        return value;
      }
    }

    final tcgplayer = card['tcgplayer'];
    if (tcgplayer is Map) {
      final prices = tcgplayer['prices'];
      if (prices is Map) {
        for (final entry in prices.entries) {
          final data = entry.value;
          if (data is Map) {
            final market = _toDouble(data['market']);
            if (market != null) return market;

            final mid = _toDouble(data['mid']);
            if (mid != null) return mid;

            final low = _toDouble(data['low']);
            if (low != null) return low;
          }
        }
      }
    }

    final cardmarket = card['cardmarket'];
    if (cardmarket is Map) {
      final prices = cardmarket['prices'];
      if (prices is Map) {
        final averageSellPrice = _toDouble(prices['averageSellPrice']);
        if (averageSellPrice != null) return averageSellPrice;

        final trendPrice = _toDouble(prices['trendPrice']);
        if (trendPrice != null) return trendPrice;

        final avg1 = _toDouble(prices['avg1']);
        if (avg1 != null) return avg1;

        final lowPrice = _toDouble(prices['lowPrice']);
        if (lowPrice != null) return lowPrice;
      }
    }

    return null;
  }

  double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}