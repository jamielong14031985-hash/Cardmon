import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/pokedex_entry.dart';
import '../providers/collection_provider.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: '\$');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stats'),
        centerTitle: true,
      ),
      body: Consumer<CollectionProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.collection.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.collection.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No stats yet. Add some cards to your collection first.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              ),
            );
          }

          final collection = provider.collection;

          final totalValue = provider.totalValue;
          final totalCards = collection.fold<int>(
            0,
            (sum, card) => sum + card.quantity,
          );
          final uniqueCards = collection.length;
          final averagePrice = uniqueCards == 0 ? 0.0 : totalValue / uniqueCards;

          final highestValueCard = _getHighestValueCard(collection);
          final mostOwnedCard = _getMostOwnedCard(collection);

          return RefreshIndicator(
            onRefresh: provider.loadCollection,
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                _StatCard(
                  title: 'Total Collection Value',
                  value: currency.format(totalValue),
                  icon: Icons.attach_money,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _MiniStatCard(
                        title: 'Total Cards',
                        value: totalCards.toString(),
                        icon: Icons.style_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MiniStatCard(
                        title: 'Unique Cards',
                        value: uniqueCards.toString(),
                        icon: Icons.collections_bookmark_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _StatCard(
                  title: 'Average Value per Unique Card',
                  value: currency.format(averagePrice),
                  icon: Icons.analytics_outlined,
                ),
                const SizedBox(height: 16),
                if (highestValueCard != null)
                  _FeaturedCardStat(
                    title: 'Highest Value Card',
                    subtitle:
                        '${currency.format(highestValueCard.totalValue)} total • ${currency.format(highestValueCard.rawMarketPrice)} each',
                    card: highestValueCard,
                  ),
                if (highestValueCard != null) const SizedBox(height: 12),
                if (mostOwnedCard != null)
                  _FeaturedCardStat(
                    title: 'Most Owned Card',
                    subtitle:
                        '${mostOwnedCard.quantity} copies • ${currency.format(mostOwnedCard.totalValue)} total',
                    card: mostOwnedCard,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  PokedexEntry? _getHighestValueCard(List<PokedexEntry> cards) {
    if (cards.isEmpty) return null;

    PokedexEntry highest = cards.first;
    for (final card in cards) {
      if (card.totalValue > highest.totalValue) {
        highest = card;
      }
    }
    return highest;
  }

  PokedexEntry? _getMostOwnedCard(List<PokedexEntry> cards) {
    if (cards.isEmpty) return null;

    PokedexEntry mostOwned = cards.first;
    for (final card in cards) {
      if (card.quantity > mostOwned.quantity) {
        mostOwned = card;
      }
    }
    return mostOwned;
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              child: Icon(icon),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _MiniStatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 28),
            const SizedBox(height: 10),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedCardStat extends StatelessWidget {
  final String title;
  final String subtitle;
  final PokedexEntry card;

  const _FeaturedCardStat({
    required this.title,
    required this.subtitle,
    required this.card,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CachedNetworkImage(
                imageUrl: card.imageUrl,
                width: 72,
                height: 100,
                fit: BoxFit.cover,
                placeholder: (context, url) => const SizedBox(
                  width: 72,
                  height: 100,
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  width: 72,
                  height: 100,
                  color: Colors.grey.shade300,
                  alignment: Alignment.center,
                  child: const Icon(Icons.image_not_supported),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    card.name,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text('${card.setName} • #${card.cardNumber}'),
                  const SizedBox(height: 6),
                  Text(subtitle),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}