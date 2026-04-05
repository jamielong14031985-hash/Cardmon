import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CardTile extends StatelessWidget {
  final dynamic card;
  final VoidCallback? onAdd;
  final VoidCallback? onTap;
  final bool showAddButton;
  final NumberFormat? currencyFormat;

  const CardTile({
    super.key,
    required this.card,
    this.onAdd,
    this.onTap,
    this.showAddButton = false,
    this.currencyFormat,
  });

  String _readString(List<String?> values) {
    for (final value in values) {
      if (value != null && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return '';
  }

  double _readDouble(List<dynamic> values) {
    for (final value in values) {
      if (value == null) continue;
      if (value is num) return value.toDouble();
      final parsed = double.tryParse(value.toString());
      if (parsed != null) return parsed;
    }
    return 0;
  }

  bool _readBool(List<dynamic> values) {
    for (final value in values) {
      if (value is bool) return value;
      if (value == null) continue;
      final text = value.toString().toLowerCase().trim();
      if (text == 'true') return true;
      if (text == 'false') return false;
    }
    return false;
  }

  T? _tryRead<T>(T? Function() reader) {
    try {
      return reader();
    } catch (_) {
      return null;
    }
  }

  String get _id => _readString([
        _tryRead(() => card.id?.toString()),
        _tryRead(() => card.cardId?.toString()),
      ]);

  String get _name => _readString([
        _tryRead(() => card.name?.toString()),
      ]);

  String get _setName => _readString([
        _tryRead(() => card.setName?.toString()),
        _tryRead(() => card.set?.toString()),
        _tryRead(() => card.setId?.toString()),
      ]);

  String get _cardNumber => _readString([
        _tryRead(() => card.cardNumber?.toString()),
        _tryRead(() => card.number?.toString()),
      ]);

  String get _rarity => _readString([
        _tryRead(() => card.rarity?.toString()),
      ]);

  String get _bestImageUrl => _readString([
        _tryRead(() => card.bestImageUrl?.toString()),
        _tryRead(() => card.imageUrl?.toString()),
        _tryRead(() => card.smallImageUrl?.toString()),
        _tryRead(() => card.largeImageUrl?.toString()),
      ]);

  double get _marketPrice => _readDouble([
        _tryRead(() => card.marketPrice),
        _tryRead(() => card.price),
        _tryRead(() => card.avgPrice),
      ]);

  bool get _isOwned => _readBool([
        _tryRead(() => card.isOwned),
        _tryRead(() => card.owned),
      ]);

  bool get _isTracked => _readBool([
        _tryRead(() => card.isTracked),
        _tryRead(() => card.tracked),
      ]);

  bool get _isWanted => _readBool([
        _tryRead(() => card.isWanted),
        _tryRead(() => card.wanted),
      ]);

  @override
  Widget build(BuildContext context) {
    final currency = currencyFormat ?? NumberFormat.currency(symbol: r'$');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: 'card-${_id.isEmpty ? _name : _id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: _CardImage(imageUrl: _bestImageUrl),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _name.isEmpty ? 'Unknown Card' : _name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _buildSubtitle(),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (_rarity.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        _rarity,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey.shade700,
                            ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      _marketPrice > 0
                          ? 'Market Price: ${currency.format(_marketPrice)}'
                          : 'Market Price: N/A',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (_isOwned)
                          const _StatusChip(
                            label: 'Owned',
                            icon: Icons.inventory_2_outlined,
                          ),
                        if (_isTracked)
                          const _StatusChip(
                            label: 'Tracked',
                            icon: Icons.bookmark_outline,
                          ),
                        if (_isWanted)
                          const _StatusChip(
                            label: 'Wanted',
                            icon: Icons.favorite_border,
                          ),
                      ],
                    ),
                    if (showAddButton) ...[
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.icon(
                          onPressed: onAdd,
                          icon: const Icon(Icons.add),
                          label: const Text('Add'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _buildSubtitle() {
    final hasSet = _setName.isNotEmpty;
    final hasNumber = _cardNumber.isNotEmpty;

    if (hasSet && hasNumber) {
      return '$_setName • #$_cardNumber';
    }
    if (hasSet) return _setName;
    if (hasNumber) return '#$_cardNumber';
    return 'Card details unavailable';
  }
}

class _CardImage extends StatelessWidget {
  const _CardImage({
    required this.imageUrl,
  });

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.trim().isEmpty) {
      return Container(
        width: 80,
        height: 110,
        color: Colors.grey.shade300,
        alignment: Alignment.center,
        child: const Icon(Icons.image_not_supported),
      );
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: 80,
      height: 110,
      fit: BoxFit.cover,
      placeholder: (context, url) => const SizedBox(
        width: 80,
        height: 110,
        child: Center(child: CircularProgressIndicator()),
      ),
      errorWidget: (context, url, error) => Container(
        width: 80,
        height: 110,
        color: Colors.grey.shade300,
        alignment: Alignment.center,
        child: const Icon(Icons.broken_image_outlined),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final IconData icon;

  const _StatusChip({
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}