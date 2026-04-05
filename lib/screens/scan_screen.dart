import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = false;
  String _errorMessage = '';
  List<PokemonCard> _cards = <PokemonCard>[];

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
        },
      );

      final http.Response response = await http.get(uri);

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
          .map((dynamic item) {
            return PokemonCard.fromJson(item as Map<String, dynamic>);
          })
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
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage.isNotEmpty) {
      return _buildEmptyState(_errorMessage);
    }

    if (_cards.isEmpty) {
      return _buildEmptyState('Search for a Pokémon card to see results.');
    }

    return RefreshIndicator(
      onRefresh: _refreshSearch,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        itemCount: _cards.length,
        itemBuilder: (BuildContext context, int index) {
          final PokemonCard card = _cards[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _PokemonCardTile(card: card),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        centerTitle: true,
      ),
      body: Column(
        children: <Widget>[
          _buildSearchBar(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }
}

class _PokemonCardTile extends StatelessWidget {
  const _PokemonCardTile({
    required this.card,
  });

  final PokemonCard card;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outlineVariant),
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
                            child: CircularProgressIndicator(strokeWidth: 2.5),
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
                          child: const Icon(
                            Icons.broken_image_outlined,
                            size: 34,
                          ),
                        );
                      },
                    )
                  : Container(
                      width: 96,
                      height: 134,
                      color: colorScheme.surfaceContainerHighest,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.image_not_supported_outlined,
                        size: 34,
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
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    card.setName,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (card.number.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 8),
                    Text(
                      'Card #: ${card.number}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  if (card.rarity.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 4),
                    Text(
                      'Rarity: ${card.rarity}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  if (card.types.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: card.types.map((String type) {
                        return Chip(
                          label: Text(type),
                          visualDensity: VisualDensity.compact,
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PokemonCard {
  const PokemonCard({
    required this.id,
    required this.name,
    required this.setName,
    required this.imageUrl,
    required this.number,
    required this.rarity,
    required this.types,
  });

  final String id;
  final String name;
  final String setName;
  final String imageUrl;
  final String number;
  final String rarity;
  final List<String> types;

  factory PokemonCard.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> setData =
        (json['set'] as Map<String, dynamic>?) ?? <String, dynamic>{};

    final Map<String, dynamic> imagesData =
        (json['images'] as Map<String, dynamic>?) ?? <String, dynamic>{};

    final List<dynamic> typesData =
        json['types'] as List<dynamic>? ?? <dynamic>[];

    return PokemonCard(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unknown',
      setName: setData['name']?.toString() ?? 'Unknown Set',
      imageUrl: imagesData['large']?.toString() ??
          imagesData['small']?.toString() ??
          '',
      number: json['number']?.toString() ?? '',
      rarity: json['rarity']?.toString() ?? '',
      types: typesData.map((dynamic type) => type.toString()).toList(),
    );
  }
}