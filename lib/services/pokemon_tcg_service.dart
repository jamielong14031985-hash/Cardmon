import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/pokemon_card.dart';

class PokemonTcgService {
  final http.Client _client = http.Client();

  Future<List<PokemonCard>> searchCards({required String query}) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return [];

    final uri = Uri.https(
      'api.pokemontcg.io',
      '/v2/cards',
      {
        'q': 'name:$trimmed*',
        'pageSize': '20',
      },
    );

    debugPrint('Request URL: $uri');

    final response = await _client.get(
      uri,
      headers: const {
        'Accept': 'application/json',
      },
    );

    debugPrint('Status code: ${response.statusCode}');
    debugPrint('Body length: ${response.body.length}');

    if (response.statusCode != 200) {
      throw Exception('API error: ${response.statusCode}');
    }

    final Map<String, dynamic> decoded =
        jsonDecode(response.body) as Map<String, dynamic>;

    final List<dynamic> data = decoded['data'] as List<dynamic>? ?? [];

    return data
        .map((item) => PokemonCard.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  void dispose() {
    _client.close();
  }
}