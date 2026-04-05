import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/tracked_cards_provider.dart';
import '../services/tracked_cards_service.dart';

class TrackedScreen extends StatelessWidget {
  const TrackedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TrackedCardsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tracked Cards'),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.trackedCards.isEmpty
              ? const Center(
                  child: Text(
                    'No tracked cards yet.\nTrack cards from the card detail screen.',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildSection(
                      context,
                      title: 'Owned',
                      cards: provider.ownedTrackedCards,
                    ),
                    const SizedBox(height: 24),
                    _buildSection(
                      context,
                      title: 'Watchlist',
                      cards: provider.wishlistTrackedCards,
                    ),
                  ],
                ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<TrackedCard> cards,
  }) {
    if (cards.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text('Nothing here yet.'),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...cards.map((card) => _TrackedCardTile(card: card)),
      ],
    );
  }
}

class _TrackedCardTile extends StatelessWidget {
  final TrackedCard card;

  const _TrackedCardTile({required this.card});

  double? _getDelta() {
    if (card.currentPrice == null) return null;

    if (card.isOwned && card.purchasePrice != null) {
      return card.currentPrice! - card.purchasePrice!;
    }

    if (!card.isOwned && card.targetPrice != null) {
      return card.currentPrice! - card.targetPrice!;
    }

    return null;
  }

  String _formatCurrency(double? value) {
    if (value == null) return '-';
    return '£${value.toStringAsFixed(2)}';
  }

  String _formatDelta(double? value) {
    if (value == null) return '-';
    final sign = value > 0 ? '+' : '';
    return '$sign£${value.toStringAsFixed(2)}';
  }

  Color _deltaColor(BuildContext context, double? value) {
    if (value == null) return Theme.of(context).textTheme.bodyMedium?.color ?? Colors.black;
    if (value > 0) return Colors.green;
    if (value < 0) return Colors.red;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TrackedCardsProvider>();
    final delta = _getDelta();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (card.image != null && card.image!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  card.image!,
                  width: 60,
                  height: 84,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) {
                    return Container(
                      width: 60,
                      height: 84,
                      color: Colors.grey.shade300,
                      alignment: Alignment.center,
                      child: const Icon(Icons.image_not_supported),
                    );
                  },
                ),
              )
            else
              Container(
                width: 60,
                height: 84,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.style),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    card.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('Current: ${_formatCurrency(card.currentPrice)}'),
                  const SizedBox(height: 4),
                  if (card.isOwned)
                    Text('Paid: ${_formatCurrency(card.purchasePrice)}')
                  else
                    Text('Target: ${_formatCurrency(card.targetPrice)}'),
                  const SizedBox(height: 4),
                  Text(
                    'Delta: ${_formatDelta(delta)}',
                    style: TextStyle(
                      color: _deltaColor(context, delta),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Untrack',
              onPressed: () async {
                await provider.untrackCard(card.cardId);
              },
            ),
          ],
        ),
      ),
    );
  }
}