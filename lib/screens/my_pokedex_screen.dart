import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/pokedex_entry.dart';
import '../providers/collection_provider.dart';

class MyPokedexScreen extends StatefulWidget {
  const MyPokedexScreen({super.key});

  @override
  State<MyPokedexScreen> createState() => _MyPokedexScreenState();
}

class _MyPokedexScreenState extends State<MyPokedexScreen> {
  final NumberFormat _currency = NumberFormat.currency(symbol: r'$');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CollectionProvider>().loadCollection();
    });
  }

  Future<void> _refresh() async {
    await context.read<CollectionProvider>().loadCollection();
  }

  Future<void> _clearCollection(BuildContext context) async {
    final provider = context.read<CollectionProvider>();

    final shouldClear = await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Clear Collection'),
              content: const Text(
                'Are you sure you want to remove all cards from your Pokédex?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Clear'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!shouldClear) return;

    await provider.clearCollection();

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Collection cleared'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CollectionProvider>();
    final collection = provider.collection;
    final isLoading = provider.isLoading;
    final totalCards =
        collection.fold<int>(0, (sum, card) => sum + card.quantity);
    final totalValue = provider.totalValue;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Pokédex'),
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
          if (collection.isNotEmpty)
            IconButton(
              onPressed: () => _clearCollection(context),
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : collection.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(24),
                    children: const [
                      SizedBox(height: 120),
                      Icon(
                        Icons.collections_bookmark_outlined,
                        size: 72,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Your Pokédex is empty.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Add cards from Search to build your collection.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  )
                : ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      _PokedexSummaryCard(
                        totalCards: totalCards,
                        totalValue: totalValue,
                        currency: _currency,
                      ),
                      const SizedBox(height: 16),
                      ...collection.map(
                        (card) => _PokedexCardTile(
                          card: card,
                          currency: _currency,
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}

class _PokedexSummaryCard extends StatelessWidget {
  final int totalCards;
  final double totalValue;
  final NumberFormat currency;

  const _PokedexSummaryCard({
    required this.totalCards,
    required this.totalValue,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: _SummaryItem(
                label: 'Total Cards',
                value: '$totalCards',
              ),
            ),
            Expanded(
              child: _SummaryItem(
                label: 'Total Value',
                value: currency.format(totalValue),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryItem({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _PokedexCardTile extends StatelessWidget {
  final PokedexEntry card;
  final NumberFormat currency;

  const _PokedexCardTile({
    required this.card,
    required this.currency,
  });

  Future<void> _confirmRemoveCard(BuildContext context) async {
    final provider = context.read<CollectionProvider>();

    final shouldDelete = await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Remove Card'),
              content: Text('Remove ${card.name} from your Pokédex?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Remove'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!shouldDelete) return;

    await provider.removeCard(card.id);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${card.name} removed')),
    );
  }

  Future<void> _decreaseQuantity(BuildContext context) async {
    final provider = context.read<CollectionProvider>();
    final newQuantity = card.quantity - 1;

    await provider.updateQuantity(card.id, newQuantity);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          newQuantity <= 0
              ? '${card.name} removed'
              : '${card.name} quantity updated',
        ),
      ),
    );
  }

  Future<void> _increaseQuantity(BuildContext context) async {
    final provider = context.read<CollectionProvider>();

    await provider.updateQuantity(card.id, card.quantity + 1);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${card.name} quantity updated')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MyPokedexCardDetailScreen(card: card),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: card.imageUrl,
                  width: 80,
                  height: 110,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const SizedBox(
                    width: 80,
                    height: 110,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    width: 80,
                    height: 110,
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
                      card.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text('${card.setName} • #${card.cardNumber}'),
                    const SizedBox(height: 8),
                    Text('Market Price: ${currency.format(card.rawMarketPrice)}'),
                    Text('Total Value: ${currency.format(card.totalValue)}'),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => _decreaseQuantity(context),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text(
                          '${card.quantity}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        IconButton(
                          onPressed: () => _increaseQuantity(context),
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => _confirmRemoveCard(context),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MyPokedexCardDetailScreen extends StatelessWidget {
  final PokedexEntry card;

  const MyPokedexCardDetailScreen({
    super.key,
    required this.card,
  });

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: r'$');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Card Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: card.imageUrl,
                height: 300,
                fit: BoxFit.cover,
                placeholder: (context, url) => const SizedBox(
                  height: 300,
                  child: Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => Container(
                  height: 300,
                  width: 220,
                  color: Colors.grey.shade300,
                  alignment: Alignment.center,
                  child: const Icon(Icons.image_not_supported, size: 40),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              card.name,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              card.setName,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _DetailRow(label: 'Card ID', value: card.id),
                    _DetailRow(label: 'Card Number', value: card.cardNumber),
                    _DetailRow(
                      label: 'Market Price',
                      value: currency.format(card.rawMarketPrice),
                    ),
                    _DetailRow(
                      label: 'Quantity',
                      value: '${card.quantity}',
                    ),
                    _DetailRow(
                      label: 'Total Value',
                      value: currency.format(card.totalValue),
                    ),
                    _DetailRow(
                      label: 'Date Added',
                      value:
                          '${card.dateAdded.year}-${card.dateAdded.month.toString().padLeft(2, '0')}-${card.dateAdded.day.toString().padLeft(2, '0')}',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}