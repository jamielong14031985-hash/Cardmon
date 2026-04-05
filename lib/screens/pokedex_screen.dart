import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:cardmon/models/pokemon_card.dart';

class PokedexScreen extends StatelessWidget {
  const PokedexScreen({
    super.key,
    required this.cards,
    required this.onRemove,
  });

  final List<PokemonCard> cards;
  final void Function(PokemonCard card) onRemove;

  Color _finishColor(PokemonCard card) {
    if (card.isShiny && card.isHolo) return const Color(0xFF8E24AA);
    if (card.isShiny) return const Color(0xFFFFB300);
    if (card.isHolo) return const Color(0xFF1E88E5);
    return const Color(0xFF757575);
  }

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Your Pokédex is empty.\nSearch for Pokémon cards and add them here.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: cards.length,
      itemBuilder: (BuildContext context, int index) {
        final PokemonCard card = cards[index];
        final Color finishColor = _finishColor(card);

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: card.imageUrl.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: card.imageUrl,
                            width: 84,
                            height: 118,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: 84,
                            height: 118,
                            color: Colors.grey.shade200,
                            alignment: Alignment.center,
                            child: const Icon(Icons.image_not_supported_outlined),
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          card.name,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                        const SizedBox(height: 6),
                        Text('Series: ${card.series}'),
                        const SizedBox(height: 4),
                        Text('Set: ${card.setName}'),
                        const SizedBox(height: 4),
                        Text('Finish: ${card.finishLabel}'),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: finishColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            card.finishLabel,
                            style: TextStyle(
                              color: finishColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () => onRemove(card),
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('Remove'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
