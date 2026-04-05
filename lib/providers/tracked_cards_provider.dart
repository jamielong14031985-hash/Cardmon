import 'package:flutter/foundation.dart';
import '../services/tracked_cards_service.dart';

class TrackedCardsProvider extends ChangeNotifier {
  final TrackedCardsService _service = TrackedCardsService();

  List<TrackedCard> _trackedCards = [];
  bool _isLoading = false;

  List<TrackedCard> get trackedCards => List.unmodifiable(_trackedCards);
  bool get isLoading => _isLoading;

  List<TrackedCard> get ownedTrackedCards =>
      _trackedCards.where((card) => card.isOwned).toList();

  List<TrackedCard> get wishlistTrackedCards =>
      _trackedCards.where((card) => !card.isOwned).toList();

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    try {
      _trackedCards = await _service.loadTrackedCards();
    } catch (_) {
      _trackedCards = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  bool isTracked(String cardId) {
    return _trackedCards.any((card) => card.cardId == cardId);
  }

  TrackedCard? getTrackedCard(String cardId) {
    try {
      return _trackedCards.firstWhere((card) => card.cardId == cardId);
    } catch (_) {
      return null;
    }
  }

  Future<void> trackCard(TrackedCard card) async {
    if (isTracked(card.cardId)) return;

    _trackedCards.add(card);
    await _service.saveTrackedCards(_trackedCards);
    notifyListeners();
  }

  Future<void> untrackCard(String cardId) async {
    _trackedCards.removeWhere((card) => card.cardId == cardId);
    await _service.saveTrackedCards(_trackedCards);
    notifyListeners();
  }

  Future<void> updateTrackedCard(String cardId, TrackedCard updatedCard) async {
    final index = _trackedCards.indexWhere((card) => card.cardId == cardId);
    if (index == -1) return;

    _trackedCards[index] = updatedCard;
    await _service.saveTrackedCards(_trackedCards);
    notifyListeners();
  }

  Future<void> updateCurrentPrice(String cardId, double currentPrice) async {
    final index = _trackedCards.indexWhere((card) => card.cardId == cardId);
    if (index == -1) return;

    final existing = _trackedCards[index];
    _trackedCards[index] = existing.copyWith(currentPrice: currentPrice);

    await _service.saveTrackedCards(_trackedCards);
    notifyListeners();
  }

  Future<void> clearAllTrackedCards() async {
    _trackedCards = [];
    await _service.clearTrackedCards();
    notifyListeners();
  }
}