import 'package:flutter/material.dart';
import '../models/pokedex_entry.dart';
import '../services/pokedex_service.dart';

class CollectionProvider extends ChangeNotifier {
  final PokedexService _service = PokedexService();

  List<PokedexEntry> _collection = [];
  bool _isLoading = false;

  List<PokedexEntry> get collection => _collection;
  bool get isLoading => _isLoading;

  double get totalValue =>
      _collection.fold(0.0, (sum, card) => sum + card.totalValue);

  Future<void> loadCollection() async {
    _isLoading = true;
    notifyListeners();

    try {
      _collection = await _service.getCollection();
    } catch (e) {
      debugPrint('Failed to load collection: $e');
      _collection = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addCard(PokedexEntry card) async {
    await _service.addCard(card);
    await loadCollection();
  }

  Future<void> removeCard(String cardId) async {
    await _service.removeCard(cardId);
    await loadCollection();
  }

  Future<void> updateQuantity(String cardId, int quantity) async {
    await _service.updateQuantity(cardId, quantity);
    await loadCollection();
  }

  Future<void> updatePrice(String cardId, double price) async {
    await _service.updateCardPrice(cardId, price);
    await loadCollection();
  }

  Future<void> clearCollection() async {
    await _service.clearCollection();
    await loadCollection();
  }
}