import 'package:flutter/material.dart';

import '../services/card_collection_service.dart';
import '../services/pokemon_card_parser.dart';

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  final CardCollectionService _collectionService = CardCollectionService();

  List<PokemonCardData> _cards = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  String _cardKey(PokemonCardData card) {
    return '${card.name}|${card.cardNumber}|${card.hp}|${card.rarity}';
  }

  String _safe(String value) {
    if (value.trim().isEmpty) return 'Unknown';
    return value;
  }

  Future<void> _loadCards() async {
    try {
      final cards = await _collectionService.getCards();

      if (!mounted) return;

      setState(() {
        _cards = cards;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _cards = [];
        _loading = false;
        _error = 'Failed to load collection: $e';
      });
    }
  }

  Future<void> _deleteCard(PokemonCardData card) async {
    try {
      await _collectionService.deleteCard(_cardKey(card));
      await _loadCards();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${card.name} removed from collection.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Delete failed: $e'),
        ),
      );
    }
  }

  Future<void> _confirmDeleteCard(PokemonCardData card) async {
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Delete card'),
              content: Text('Remove ${card.name} from your collection?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Delete'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!confirmed) return;
    await _deleteCard(card);
  }

  Future<void> _clearAll() async {
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Clear collection'),
              content: const Text(
                'This will remove all scanned cards from your collection.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Clear All'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!confirmed) return;

    try {
      await _collectionService.clearCollection();
      await _loadCards();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Collection cleared.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Clear failed: $e'),
        ),
      );
    }
  }

  void _showCardDetails(PokemonCardData card) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ListView(
            shrinkWrap: true,
            children: [
              Text(
                card.name,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              _detailRow('HP', card.hp),
              _detailRow('Card Number', card.cardNumber),
              _detailRow('Rarity', card.rarity),
              _detailRow('Type', card.supertype),
              _detailRow(
                'Subtypes',
                card.subtypes.isEmpty ? 'None' : card.subtypes.join(', '),
              ),
              _detailRow(
                'Abilities',
                card.abilities.isEmpty ? 'None' : card.abilities.join(', '),
              ),
              _detailRow(
                'Attacks',
                card.attacks.isEmpty ? 'None' : card.attacks.join(', '),
              ),
              _detailRow('Weakness', card.weakness),
              _detailRow('Resistance', card.resistance),
              _detailRow('Retreat Cost', card.retreatCost),
              const SizedBox(height: 12),
              const Text(
                'Raw OCR Text',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              SelectableText(
                card.rawText.trim().isEmpty ? 'No raw text available.' : card.rawText,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text('$label: ${_safe(value)}'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Collection'),
        actions: [
          IconButton(
            onPressed: _loadCards,
            icon: const Icon(Icons.refresh),
          ),
          if (_cards.isNotEmpty)
            IconButton(
              onPressed: _clearAll,
              icon: const Icon(Icons.delete_sweep),
            ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, size: 48),
                        const SizedBox(height: 12),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _loadCards,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : _cards.isEmpty
                  ? const Center(
                      child: Text('No scanned cards yet.'),
                    )
                  : ListView.separated(
                      itemCount: _cards.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final card = _cards[index];

                        return ListTile(
                          title: Text(
                            card.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            'HP ${_safe(card.hp)} • #${_safe(card.cardNumber)} • ${_safe(card.rarity)}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: IconButton(
                            onPressed: () => _confirmDeleteCard(card),
                            icon: const Icon(Icons.delete_outline),
                          ),
                          onTap: () => _showCardDetails(card),
                        );
                      },
                    ),
    );
  }
}