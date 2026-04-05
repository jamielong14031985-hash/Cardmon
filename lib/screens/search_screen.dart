import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import 'package:cardmon/models/pokemon_card.dart';
import 'package:cardmon/screens/card_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.onAddToPokedex,
    required this.pokedexIds,
  });

  final void Function(PokemonCard card) onAddToPokedex;
  final Set<String> pokedexIds;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final NumberFormat _currency = NumberFormat.currency(symbol: r'$');

  bool _isLoading = false;
  String _errorMessage = '';
  List<PokemonCard> _cards = <PokemonCard>[];

  @override
  void initState() {
    super.initState();
    _searchController.text = 'Pikachu';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchCards();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchCards() async {
    final String query = _searchController.text.trim();

    if (query.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter a Pokémon name.';
        _cards = <PokemonCard>[];
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final Uri uri = Uri.https(
        'api.pokemontcg.io',
        '/v2/cards',
        <String, String>{
          'q': 'name:$query*',
          'pageSize': '20',
          'orderBy': 'set.releaseDate,number',
        },
      );

      final http.Response response = await http.get(
        uri,
        headers: const <String, String>{
          'Accept': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        if (!mounted) return;
        setState(() {
          _errorMessage =
              'Failed to load cards. Status code: ${response.statusCode}';
          _cards = <PokemonCard>[];
          _isLoading = false;
        });
        return;
      }

      final Map<String, dynamic> decoded =
          jsonDecode(response.body) as Map<String, dynamic>;

      final List<dynamic> data =
          decoded['data'] as List<dynamic>? ?? <dynamic>[];

      final List<PokemonCard> fetchedCards = data
          .map(
            (dynamic item) =>
                PokemonCard.fromJson(item as Map<String, dynamic>),
          )
          .toList();

      if (!mounted) return;

      setState(() {
        _cards = fetchedCards;
        _errorMessage =
            fetchedCards.isEmpty ? 'No cards found for "$query".' : '';
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Something went wrong: $e';
        _cards = <PokemonCard>[];
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshSearch() async {
    if (_searchController.text.trim().isEmpty) return;
    await _searchCards();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _cards = <PokemonCard>[];
      _errorMessage = '';
    });
  }

  Future<void> _openDetails(PokemonCard card) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => CardDetailsScreen(card: card),
      ),
    );
  }

  void _handleAddCard(PokemonCard card) {
    widget.onAddToPokedex(card);
    setState(() {});
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: <Widget>[
          Expanded(
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _searchCards(),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search Pokémon cards',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSearch,
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: _isLoading ? null : _searchCards,
              child: const Text('Search'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage.isNotEmpty) {
      return _buildEmptyState(_errorMessage);
    }

    if (_cards.isEmpty) {
      return _buildEmptyState(
        'Search for a Pokémon like Pikachu, Charizard, or Eevee.',
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshSearch,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        itemCount: _cards.length,
        itemBuilder: (BuildContext context, int index) {
          final PokemonCard card = _cards[index];
          final bool isAdded = widget.pokedexIds.contains(card.id);

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _PokemonCardTile(
              card: card,
              isAdded: isAdded,
              currency: _currency,
              onImageTap: () => _openDetails(card),
              onAdd: () => _handleAddCard(card),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        _buildSearchBar(),
        Expanded(child: _buildBody()),
      ],
    );
  }
}

class _PokemonCardTile extends StatelessWidget {
  const _PokemonCardTile({
    required this.card,
    required this.isAdded,
    required this.currency,
    required this.onImageTap,
    required this.onAdd,
  });

  final PokemonCard card;
  final bool isAdded;
  final NumberFormat currency;
  final VoidCallback onImageTap;
  final VoidCallback onAdd;

  Color _finishColor() {
    if (card.isShiny && card.isHolo) return const Color(0xFF8E24AA);
    if (card.isShiny) return const Color(0xFFFFB300);
    if (card.isHolo) return const Color(0xFF1E88E5);
    return const Color(0xFF757575);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final String priceText = card.marketPrice != null
        ? currency.format(card.marketPrice)
        : 'No price';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: onImageTap,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: card.imageUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: card.imageUrl,
                          width: 96,
                          height: 134,
                          fit: BoxFit.cover,
                          placeholder: (BuildContext context, String url) {
                            return Container(
                              width: 96,
                              height: 134,
                              color: colorScheme.surfaceContainerHighest,
                              alignment: Alignment.center,
                              child: const SizedBox(
                                width: 28,
                                height: 28,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                ),
                              ),
                            );
                          },
                          errorWidget: (
                            BuildContext context,
                            String url,
                            Object error,
                          ) {
                            return Container(
                              width: 96,
                              height: 134,
                              color: colorScheme.surfaceContainerHighest,
                              alignment: Alignment.center,
                              child: const Icon(Icons.broken_image_outlined),
                            );
                          },
                        )
                      : Container(
                          width: 96,
                          height: 134,
                          color: colorScheme.surfaceContainerHighest,
                          alignment: Alignment.center,
                          child: const Icon(Icons.image_not_supported_outlined),
                        ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    card.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text('Series: ${card.series}'),
                  const SizedBox(height: 4),
                  Text('Set: ${card.setName}'),
                  if (card.number.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 4),
                    Text('Card #: ${card.number}'),
                  ],
                  if (card.rarity.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 4),
                    Text('Rarity: ${card.rarity}'),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    'Market Price: $priceText',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _finishColor().withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          card.finishLabel,
                          style: TextStyle(
                            color: _finishColor(),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      ...card.types.map((String type) {
                        return Chip(
                          label: Text(type),
                          visualDensity: VisualDensity.compact,
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: isAdded ? null : onAdd,
                      icon: Icon(
                        isAdded ? Icons.check_rounded : Icons.add_rounded,
                      ),
                      label: Text(
                        isAdded ? 'In Pokédex' : 'Add to Pokédex',
                      ),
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