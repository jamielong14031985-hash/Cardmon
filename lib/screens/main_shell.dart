import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:cardmon/models/pokedex_entry.dart';
import 'package:cardmon/models/pokemon_card.dart';
import 'package:cardmon/providers/collection_provider.dart';
import 'package:cardmon/screens/my_pokedex_screen.dart';
import 'package:cardmon/screens/search_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  Future<void> _addToPokedex(PokemonCard card) async {
    final provider = context.read<CollectionProvider>();
    final alreadyAdded =
        provider.collection.any((PokedexEntry item) => item.id == card.id);

    if (alreadyAdded) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${card.name} is already in your Pokédex.'),
        ),
      );
      return;
    }

    final entry = PokedexEntry(
      id: card.id,
      name: card.name,
      setName: card.setName,
      cardNumber: card.number,
      imageUrl: card.imageUrl,
      rawMarketPrice: card.marketPrice ?? 0.0,
      quantity: 1,
      dateAdded: DateTime.now(),
    );

    await provider.addCard(entry);

    if (!mounted) return;

    setState(() {
      _currentIndex = 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${card.name} added to your Pokédex.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CollectionProvider>();
    final pokedexIds =
        provider.collection.map((PokedexEntry card) => card.id).toSet();

    final List<Widget> pages = <Widget>[
      SearchScreen(
        onAddToPokedex: _addToPokedex,
        pokedexIds: pokedexIds,
      ),
      const MyPokedexScreen(),
    ];

    const List<String> titles = <String>[
      'Search',
      'My Pokédex',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_currentIndex]),
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFFE53935),
        unselectedItemColor: Colors.black.withValues(alpha: 0.54),
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        onTap: (int index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.search_rounded),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.catching_pokemon_rounded),
            label: 'Pokédex',
          ),
        ],
      ),
    );
  }
}