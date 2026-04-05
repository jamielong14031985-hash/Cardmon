import 'package:flutter/foundation.dart';

import 'collection_service.dart';

class CardMatchService {
  final CollectionService _service = CollectionService();

  Future<dynamic> findExactCard({
    required String name,
    required String number,
    String? setCode,
  }) async {
    try {
      final cleanedName = _normalizeName(name);
      final cleanedNumber = _normalizeNumber(number);
      final cleanedSetCode = _normalizeSetCode(setCode);

      if (cleanedName.isEmpty && cleanedNumber.isEmpty) {
        return null;
      }

      final triedQueries = <String>{};

      Future<List<dynamic>> runQuery(String query) async {
        if (query.trim().isEmpty || triedQueries.contains(query)) {
          return <dynamic>[];
        }
        triedQueries.add(query);
        return await _service.searchCards(query: query);
      }

      if (cleanedNumber.isNotEmpty && cleanedSetCode != null) {
        final results = await runQuery(
          'number:$cleanedNumber set.id:$cleanedSetCode',
        );

        final best = _pickBestMatch(
          results,
          targetName: cleanedName,
          targetNumber: cleanedNumber,
          targetSetCode: cleanedSetCode,
        );

        if (best != null) return best;
      }

      if (cleanedName.isNotEmpty && cleanedNumber.isNotEmpty) {
        final results = await runQuery(
          'name:"$cleanedName" number:$cleanedNumber',
        );

        final best = _pickBestMatch(
          results,
          targetName: cleanedName,
          targetNumber: cleanedNumber,
          targetSetCode: cleanedSetCode,
        );

        if (best != null) return best;
      }

      if (cleanedName.isNotEmpty && cleanedNumber.isNotEmpty) {
        final results = await runQuery(
          'name:$cleanedName number:$cleanedNumber',
        );

        final best = _pickBestMatch(
          results,
          targetName: cleanedName,
          targetNumber: cleanedNumber,
          targetSetCode: cleanedSetCode,
        );

        if (best != null) return best;
      }

      if (cleanedName.isNotEmpty && cleanedSetCode != null) {
        final results = await runQuery(
          'name:"$cleanedName" set.id:$cleanedSetCode',
        );

        final best = _pickBestMatch(
          results,
          targetName: cleanedName,
          targetNumber: cleanedNumber,
          targetSetCode: cleanedSetCode,
        );

        if (best != null) return best;
      }

      final numberVariants = _numberVariants(cleanedNumber);
      for (final variant in numberVariants) {
        if (cleanedName.isEmpty || variant.isEmpty) continue;

        final results = await runQuery(
          'name:"$cleanedName" number:$variant',
        );

        final best = _pickBestMatch(
          results,
          targetName: cleanedName,
          targetNumber: variant,
          targetSetCode: cleanedSetCode,
        );

        if (best != null) return best;
      }

      if (cleanedName.isNotEmpty) {
        final results = await runQuery('name:"$cleanedName"');

        final best = _pickBestMatch(
          results,
          targetName: cleanedName,
          targetNumber: cleanedNumber,
          targetSetCode: cleanedSetCode,
        );

        if (best != null) return best;
      }

      return null;
    } catch (e) {
      debugPrint('CardMatchService error: $e');
      return null;
    }
  }

  dynamic _pickBestMatch(
    List<dynamic> results, {
    required String targetName,
    required String targetNumber,
    required String? targetSetCode,
  }) {
    if (results.isEmpty) return null;

    dynamic bestCard;
    int bestScore = -1;

    for (final card in results) {
      if (card is! Map<String, dynamic>) continue;

      final score = _scoreCard(
        card,
        targetName: targetName,
        targetNumber: targetNumber,
        targetSetCode: targetSetCode,
      );

      if (score > bestScore) {
        bestScore = score;
        bestCard = card;
      }
    }

    return bestCard;
  }

  int _scoreCard(
    Map<String, dynamic> card, {
    required String targetName,
    required String targetNumber,
    required String? targetSetCode,
  }) {
    int score = 0;

    final cardName = _normalizeName((card['name'] ?? '').toString());
    final cardNumber = _normalizeNumber((card['number'] ?? '').toString());
    final setMap = card['set'] is Map<String, dynamic>
        ? card['set'] as Map<String, dynamic>
        : null;

    final setId = _normalizeSetCode(setMap?['id']?.toString());
    final setPtcgo = _normalizeSetCode(setMap?['ptcgoCode']?.toString());

    if (targetName.isNotEmpty) {
      if (cardName == targetName) {
        score += 100;
      } else if (cardName.contains(targetName) ||
          targetName.contains(cardName)) {
        score += 60;
      } else if (_removeSpaces(cardName) == _removeSpaces(targetName)) {
        score += 80;
      }
    }

    if (targetNumber.isNotEmpty) {
      if (cardNumber == targetNumber) {
        score += 120;
      } else if (_numberVariants(targetNumber).contains(cardNumber)) {
        score += 90;
      }
    }

    if (targetSetCode != null && targetSetCode.isNotEmpty) {
      if (setId == targetSetCode) {
        score += 120;
      } else if (setPtcgo == targetSetCode) {
        score += 100;
      }
    }

    return score;
  }

  String _normalizeName(String input) {
    return input
        .trim()
        .toLowerCase()
        .replaceAll('é', 'e')
        .replaceAll(RegExp(r'[^\w\s\-\.♀♂]'), '')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  String _normalizeNumber(String input) {
    return input.trim().toUpperCase().replaceAll(' ', '');
  }

  String? _normalizeSetCode(String? input) {
    if (input == null) return null;
    final value = input.trim().toLowerCase();
    if (value.isEmpty || value == 'unknown') return null;
    return value;
  }

  List<String> _numberVariants(String input) {
    if (input.isEmpty) return const [];

    final variants = <String>{input};

    if (input.contains('/')) {
      variants.add(input.split('/').first);
    }

    final prefixMatch = RegExp(r'^([A-Z]+)(\d+)$').firstMatch(input);
    if (prefixMatch != null) {
      variants.add('${prefixMatch.group(1)}${prefixMatch.group(2)}');
      variants.add(prefixMatch.group(2)!);
    }

    final digitsOnly = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isNotEmpty) {
      variants.add(digitsOnly);
    }

    return variants.toList();
  }

  String _removeSpaces(String input) {
    return input.replaceAll(' ', '');
  }
}