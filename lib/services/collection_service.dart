import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class CollectionService {
  CollectionService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String _baseUrl = 'https://api.pokemontcg.io/v2';

  Future<List<Map<String, dynamic>>> searchCards({
    String? query,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final String q = (query != null && query.trim().isNotEmpty)
          ? 'name:${query.trim()}*'
          : '*';

      final uri = Uri.parse(
        '$_baseUrl/cards?q=${Uri.encodeQueryComponent(q)}&page=$page&pageSize=$pageSize',
      );

      final response = await _client.get(uri);

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to load cards (${response.statusCode}): ${response.body}',
        );
      }

      final Map<String, dynamic> jsonBody =
          json.decode(response.body) as Map<String, dynamic>;

      final List<dynamic> data = (jsonBody['data'] as List<dynamic>? ?? []);

      return data
          .whereType<Map>()
          .map((card) => Map<String, dynamic>.from(card))
          .toList();
    } catch (e) {
      debugPrint('searchCards error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getCardById(String cardId) async {
    try {
      final uri = Uri.parse('$_baseUrl/cards/$cardId');
      final response = await _client.get(uri);

      if (response.statusCode == 404) {
        return null;
      }

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to load card (${response.statusCode}): ${response.body}',
        );
      }

      final Map<String, dynamic> jsonBody =
          json.decode(response.body) as Map<String, dynamic>;

      final dynamic data = jsonBody['data'];
      if (data is Map<String, dynamic>) {
        return data;
      }

      if (data is Map) {
        return Map<String, dynamic>.from(data);
      }

      return null;
    } catch (e) {
      debugPrint('getCardById error: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> searchCardsByName(String name) async {
    return searchCards(query: name);
  }

  Future<List<Map<String, dynamic>>> getCardsBySet(String setId) async {
    try {
      final q = 'set.id:$setId';
      final uri = Uri.parse(
        '$_baseUrl/cards?q=${Uri.encodeQueryComponent(q)}&page=1&pageSize=250',
      );

      final response = await _client.get(uri);

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to load set cards (${response.statusCode}): ${response.body}',
        );
      }

      final Map<String, dynamic> jsonBody =
          json.decode(response.body) as Map<String, dynamic>;

      final List<dynamic> data = (jsonBody['data'] as List<dynamic>? ?? []);

      return data
          .whereType<Map>()
          .map((card) => Map<String, dynamic>.from(card))
          .toList();
    } catch (e) {
      debugPrint('getCardsBySet error: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getSampleCards() async {
    try {
      const q = 'supertype:Pokémon';
      final uri = Uri.parse(
        '$_baseUrl/cards?q=${Uri.encodeQueryComponent(q)}&page=1&pageSize=20',
      );

      final response = await _client.get(uri);

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to load sample cards (${response.statusCode}): ${response.body}',
        );
      }

      final Map<String, dynamic> jsonBody =
          json.decode(response.body) as Map<String, dynamic>;

      final List<dynamic> data = (jsonBody['data'] as List<dynamic>? ?? []);

      return data
          .whereType<Map>()
          .map((card) => Map<String, dynamic>.from(card))
          .toList();
    } catch (e) {
      debugPrint('getSampleCards error: $e');
      rethrow;
    }
  }

  void dispose() {
    _client.close();
  }
}