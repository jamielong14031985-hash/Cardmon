import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:cardmon/models/pokemon_card.dart';

class CardDetailsScreen extends StatelessWidget {
  const CardDetailsScreen({
    super.key,
    required this.card,
  });

  final PokemonCard card;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(card.name),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: card.imageUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: card.imageUrl,
                        width: 260,
                        fit: BoxFit.cover,
                        placeholder: (BuildContext context, String url) {
                          return Container(
                            width: 260,
                            height: 360,
                            color: colorScheme.surfaceContainerHighest,
                            alignment: Alignment.center,
                            child: const CircularProgressIndicator(),
                          );
                        },
                        errorWidget:
                            (BuildContext context, String url, Object error) {
                          return Container(
                            width: 260,
                            height: 360,
                            color: colorScheme.surfaceContainerHighest,
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.broken_image_outlined,
                              size: 40,
                            ),
                          );
                        },
                      )
                    : Container(
                        width: 260,
                        height: 360,
                        color: colorScheme.surfaceContainerHighest,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.image_not_supported_outlined,
                          size: 40,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              card.name,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _DetailCard(
              child: Column(
                children: <Widget>[
                  _DetailRow(label: 'Set', value: card.setName),
                  _DetailRow(label: 'Series', value: card.series),
                  _DetailRow(label: 'Number', value: card.number),
                  _DetailRow(label: 'Rarity', value: card.rarity),
                  _DetailRow(
                    label: 'Finish',
                    value: card.finishLabel,
                  ),
                  _DetailRow(
                    label: 'Types',
                    value: card.types.isEmpty ? 'None' : card.types.join(', '),
                  ),
                  _DetailRow(label: 'ID', value: card.id),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: child,
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    if (value.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}