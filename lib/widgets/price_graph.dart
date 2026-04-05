import 'dart:convert';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/price_history_service.dart';

class PriceGraph extends StatefulWidget {
  final String? cardId;
  final List<double>? prices;
  final List<DateTime>? dates;
  final double height;
  final String title;
  final String currencySymbol;

  const PriceGraph({
    super.key,
    this.cardId,
    this.prices,
    this.dates,
    this.height = 260,
    this.title = 'Price History',
    this.currencySymbol = r'$',
  });

  @override
  State<PriceGraph> createState() => _PriceGraphState();
}

class _PriceGraphState extends State<PriceGraph> {
  final PriceHistoryService _priceHistoryService = PriceHistoryService();

  List<double> _prices = [];
  List<DateTime?> _timestamps = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    if (widget.prices != null) {
      _prices = List<double>.from(widget.prices!);
      _timestamps = widget.dates?.map<DateTime?>((d) => d).toList() ??
          List<DateTime?>.filled(_prices.length, null);
    } else if (widget.cardId != null && widget.cardId!.isNotEmpty) {
      _loadPriceHistory();
    }
  }

  @override
  void didUpdateWidget(covariant PriceGraph oldWidget) {
    super.didUpdateWidget(oldWidget);

    final manualDataChanged =
        oldWidget.prices != widget.prices || oldWidget.dates != widget.dates;
    final cardChanged = oldWidget.cardId != widget.cardId;

    if (manualDataChanged) {
      if (widget.prices != null) {
        setState(() {
          _prices = List<double>.from(widget.prices!);
          _timestamps = widget.dates?.map<DateTime?>((d) => d).toList() ??
              List<DateTime?>.filled(_prices.length, null);
          _errorMessage = null;
          _isLoading = false;
        });
      } else {
        setState(() {
          _prices = [];
          _timestamps = [];
          _errorMessage = null;
          _isLoading = false;
        });
      }
    } else if (cardChanged &&
        widget.cardId != null &&
        widget.cardId!.isNotEmpty) {
      _loadPriceHistory();
    }
  }

  Future<void> _loadPriceHistory() async {
    final cardId = widget.cardId;
    if (cardId == null || cardId.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final points = await _readDetailedPriceHistory(cardId);

      if (!mounted) return;

      setState(() {
        _prices = points.map((e) => e.price).toList();
        _timestamps = points.map((e) => e.timestamp).toList();
        _isLoading = false;
      });
    } catch (_) {
      try {
        final fallbackPrices = await _priceHistoryService.getPriceHistory(cardId);

        if (!mounted) return;

        setState(() {
          _prices = fallbackPrices;
          _timestamps = List<DateTime?>.filled(fallbackPrices.length, null);
          _isLoading = false;
        });
      } catch (fallbackError) {
        if (!mounted) return;

        setState(() {
          _prices = [];
          _timestamps = [];
          _isLoading = false;
          _errorMessage = 'Failed to load price history: $fallbackError';
        });
      }
    }
  }

  Future<List<_PricePoint>> _readDetailedPriceHistory(String cardId) async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList('price_history_$cardId') ?? [];

    final List<_PricePoint> points = [];

    for (final item in stored) {
      try {
        final decoded = jsonDecode(item);

        if (decoded is Map<String, dynamic>) {
          final rawPrice = decoded['price'];
          final rawTimestamp = decoded['timestamp'];

          final price = rawPrice is num
              ? rawPrice.toDouble()
              : double.tryParse(rawPrice.toString());

          final timestamp = rawTimestamp == null
              ? null
              : DateTime.tryParse(rawTimestamp.toString());

          if (price != null && price >= 0) {
            points.add(_PricePoint(price: price, timestamp: timestamp));
          }
          continue;
        }

        if (decoded is num) {
          points.add(_PricePoint(price: decoded.toDouble(), timestamp: null));
          continue;
        }

        final parsed = double.tryParse(decoded.toString());
        if (parsed != null && parsed >= 0) {
          points.add(_PricePoint(price: parsed, timestamp: null));
        }
      } catch (_) {
        final parsed = double.tryParse(item);
        if (parsed != null && parsed >= 0) {
          points.add(_PricePoint(price: parsed, timestamp: null));
        }
      }
    }

    return points;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _PriceGraphCard(
        title: widget.title,
        height: widget.height,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_errorMessage != null) {
      return _PriceGraphCard(
        title: widget.title,
        height: widget.height,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              _errorMessage!,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    if (_prices.isEmpty) {
      return _PriceGraphCard(
        title: widget.title,
        height: widget.height,
        child: const Center(
          child: Text('No price history available.'),
        ),
      );
    }

    if (_prices.length == 1) {
      final dateText = (_timestamps.isNotEmpty && _timestamps.first != null)
          ? '\n${DateFormat('yyyy-MM-dd').format(_timestamps.first!)}'
          : '';

      return _PriceGraphCard(
        title: widget.title,
        height: widget.height,
        child: Center(
          child: Text(
            'Only one data point available:\n'
            '${widget.currencySymbol}${_prices.first.toStringAsFixed(2)}'
            '$dateText',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final minPrice = _prices.reduce((a, b) => a < b ? a : b);
    final maxPrice = _prices.reduce((a, b) => a > b ? a : b);
    final range = (maxPrice - minPrice).abs();
    final padding =
        range == 0 ? 1.0 : ((range * 0.15) < 1.0 ? 1.0 : (range * 0.15));
    final minY = ((minPrice - padding) < 0) ? 0.0 : (minPrice - padding);
    final maxY = maxPrice + padding;

    final spots = List.generate(
      _prices.length,
      (index) => FlSpot(index.toDouble(), _prices[index]),
    );

    return _PriceGraphCard(
      title: widget.title,
      height: widget.height,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: (_prices.length - 1).toDouble(),
          minY: minY,
          maxY: maxY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: _horizontalInterval(minY, maxY),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(color: Colors.grey.shade300),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 56,
                interval: _horizontalInterval(minY, maxY),
                getTitlesWidget: (value, meta) {
                  return Text(
                    '${widget.currencySymbol}${value.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 11),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 34,
                interval: _bottomInterval(_prices.length),
                getTitlesWidget: (value, meta) {
                  final index = value.round();
                  if (index < 0 || index >= _prices.length) {
                    return const SizedBox.shrink();
                  }

                  final date =
                      index < _timestamps.length ? _timestamps[index] : null;

                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      date != null
                          ? DateFormat('MM/dd').format(date)
                          : '${index + 1}',
                      style: const TextStyle(fontSize: 10),
                    ),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  final index = spot.x.toInt();
                  final date =
                      index < _timestamps.length ? _timestamps[index] : null;

                  final dateText = date != null
                      ? '\n${DateFormat('yyyy-MM-dd HH:mm').format(date)}'
                      : '';

                  return LineTooltipItem(
                    '${widget.currencySymbol}${spot.y.toStringAsFixed(2)}$dateText',
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }).toList();
              },
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.blue.withValues(alpha: 0.12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _horizontalInterval(double minY, double maxY) {
    final range = maxY - minY;
    if (range <= 5) return 1;
    if (range <= 10) return 2;
    if (range <= 25) return 5;
    if (range <= 50) return 10;
    if (range <= 100) return 20;
    return range / 5;
  }

  double _bottomInterval(int length) {
    if (length <= 6) return 1;
    if (length <= 12) return 2;
    if (length <= 20) return 4;
    if (length <= 40) return 8;
    return (length / 5).ceilToDouble();
  }
}

class _PriceGraphCard extends StatelessWidget {
  final String title;
  final double height;
  final Widget child;

  const _PriceGraphCard({
    required this.title,
    required this.height,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: height,
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

class _PricePoint {
  final double price;
  final DateTime? timestamp;

  const _PricePoint({
    required this.price,
    required this.timestamp,
  });
}
