import 'package:flutter/material.dart';

class TopMoversScreen extends StatefulWidget {
  const TopMoversScreen({super.key});

  @override
  State<TopMoversScreen> createState() => _TopMoversScreenState();
}

class _TopMoversScreenState extends State<TopMoversScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  final List<MoverStock> _gainers = <MoverStock>[
    const MoverStock(
      symbol: 'NVDA',
      companyName: 'NVIDIA Corp.',
      price: 982.45,
      change: 41.62,
      changePercent: 4.42,
      volume: '48.2M',
      marketCap: '2.41T',
    ),
    const MoverStock(
      symbol: 'TSLA',
      companyName: 'Tesla Inc.',
      price: 211.38,
      change: 10.44,
      changePercent: 5.20,
      volume: '92.8M',
      marketCap: '672B',
    ),
    const MoverStock(
      symbol: 'AMD',
      companyName: 'Advanced Micro Devices',
      price: 183.16,
      change: 8.73,
      changePercent: 5.01,
      volume: '61.7M',
      marketCap: '295B',
    ),
    const MoverStock(
      symbol: 'PLTR',
      companyName: 'Palantir Technologies',
      price: 29.84,
      change: 1.95,
      changePercent: 6.99,
      volume: '75.9M',
      marketCap: '66B',
    ),
    const MoverStock(
      symbol: 'SHOP',
      companyName: 'Shopify Inc.',
      price: 77.32,
      change: 3.18,
      changePercent: 4.29,
      volume: '14.3M',
      marketCap: '99B',
    ),
  ];

  final List<MoverStock> _losers = <MoverStock>[
    const MoverStock(
      symbol: 'AAPL',
      companyName: 'Apple Inc.',
      price: 176.11,
      change: -6.81,
      changePercent: -3.72,
      volume: '57.4M',
      marketCap: '2.72T',
    ),
    const MoverStock(
      symbol: 'META',
      companyName: 'Meta Platforms',
      price: 471.26,
      change: -14.52,
      changePercent: -2.99,
      volume: '20.8M',
      marketCap: '1.20T',
    ),
    const MoverStock(
      symbol: 'NFLX',
      companyName: 'Netflix Inc.',
      price: 603.44,
      change: -21.18,
      changePercent: -3.39,
      volume: '8.4M',
      marketCap: '260B',
    ),
    const MoverStock(
      symbol: 'BABA',
      companyName: 'Alibaba Group',
      price: 70.92,
      change: -3.86,
      changePercent: -5.16,
      volume: '26.1M',
      marketCap: '180B',
    ),
    const MoverStock(
      symbol: 'PYPL',
      companyName: 'PayPal Holdings',
      price: 58.37,
      change: -2.14,
      changePercent: -3.54,
      volume: '12.7M',
      marketCap: '61B',
    ),
  ];

  final List<MoverStock> _mostActive = <MoverStock>[
    const MoverStock(
      symbol: 'AMC',
      companyName: 'AMC Entertainment',
      price: 5.42,
      change: 0.18,
      changePercent: 3.44,
      volume: '126.3M',
      marketCap: '1.8B',
    ),
    const MoverStock(
      symbol: 'SOFI',
      companyName: 'SoFi Technologies',
      price: 7.84,
      change: 0.21,
      changePercent: 2.75,
      volume: '102.6M',
      marketCap: '8.4B',
    ),
    const MoverStock(
      symbol: 'F',
      companyName: 'Ford Motor Co.',
      price: 12.37,
      change: -0.11,
      changePercent: -0.88,
      volume: '94.1M',
      marketCap: '49B',
    ),
    const MoverStock(
      symbol: 'INTC',
      companyName: 'Intel Corp.',
      price: 31.29,
      change: 0.64,
      changePercent: 2.09,
      volume: '89.4M',
      marketCap: '133B',
    ),
    const MoverStock(
      symbol: 'AAL',
      companyName: 'American Airlines',
      price: 13.55,
      change: -0.32,
      changePercent: -2.31,
      volume: '81.7M',
      marketCap: '8.9B',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _formatPrice(double value) {
    return '\$${value.toStringAsFixed(2)}';
  }

  String _formatChange(double value) {
    final String sign = value >= 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(2)}';
  }

  String _formatChangePercent(double value) {
    final String sign = value >= 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(2)}%';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Top Movers'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: const <Widget>[
            Tab(text: 'Gainers'),
            Tab(text: 'Losers'),
            Tab(text: 'Active'),
          ],
        ),
      ),
      body: Column(
        children: <Widget>[
          _TopMoversHeader(
            gainersCount: _gainers.length,
            losersCount: _losers.length,
            activeCount: _mostActive.length,
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: <Widget>[
                _TopMoversList(
                  stocks: _gainers,
                  formatPrice: _formatPrice,
                  formatChange: _formatChange,
                  formatChangePercent: _formatChangePercent,
                ),
                _TopMoversList(
                  stocks: _losers,
                  formatPrice: _formatPrice,
                  formatChange: _formatChange,
                  formatChangePercent: _formatChangePercent,
                ),
                _TopMoversList(
                  stocks: _mostActive,
                  formatPrice: _formatPrice,
                  formatChange: _formatChange,
                  formatChangePercent: _formatChangePercent,
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            color: theme.scaffoldBackgroundColor,
            child: Text(
              'Demo data only. Replace the list with live API data later.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _TopMoversHeader extends StatelessWidget {
  const _TopMoversHeader({
    required this.gainersCount,
    required this.losersCount,
    required this.activeCount,
  });

  final int gainersCount;
  final int losersCount;
  final int activeCount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _HeaderStatCard(
              title: 'Gainers',
              value: '$gainersCount',
              icon: Icons.trending_up_rounded,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _HeaderStatCard(
              title: 'Losers',
              value: '$losersCount',
              icon: Icons.trending_down_rounded,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _HeaderStatCard(
              title: 'Most Active',
              value: '$activeCount',
              icon: Icons.bar_chart_rounded,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderStatCard extends StatelessWidget {
  const _HeaderStatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: <Widget>[
          Icon(icon),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _TopMoversList extends StatelessWidget {
  const _TopMoversList({
    required this.stocks,
    required this.formatPrice,
    required this.formatChange,
    required this.formatChangePercent,
  });

  final List<MoverStock> stocks;
  final String Function(double value) formatPrice;
  final String Function(double value) formatChange;
  final String Function(double value) formatChangePercent;

  @override
  Widget build(BuildContext context) {
    if (stocks.isEmpty) {
      return const Center(
        child: Text('No data available'),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: stocks.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (BuildContext context, int index) {
        final MoverStock stock = stocks[index];
        return _MoverCard(
          stock: stock,
          rank: index + 1,
          formatPrice: formatPrice,
          formatChange: formatChange,
          formatChangePercent: formatChangePercent,
        );
      },
    );
  }
}

class _MoverCard extends StatelessWidget {
  const _MoverCard({
    required this.stock,
    required this.rank,
    required this.formatPrice,
    required this.formatChange,
    required this.formatChangePercent,
  });

  final MoverStock stock;
  final int rank;
  final String Function(double value) formatPrice;
  final String Function(double value) formatChange;
  final String Function(double value) formatChangePercent;

  @override
  Widget build(BuildContext context) {
    final bool isPositive = stock.change >= 0;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              CircleAvatar(
                radius: 18,
                child: Text(
                  '$rank',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      stock.symbol,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      stock.companyName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    formatPrice(stock.price),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isPositive
                          ? Colors.green.withValues(alpha: 0.12)
                          : Colors.red.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${formatChange(stock.change)} (${formatChangePercent(stock.changePercent)})',
                      style: TextStyle(
                        color: isPositive ? Colors.green : Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: _InfoTile(
                  label: 'Volume',
                  value: stock.volume,
                  icon: Icons.swap_vert_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _InfoTile(
                  label: 'Market Cap',
                  value: stock.marketCap,
                  icon: Icons.account_balance_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MoverStock {
  const MoverStock({
    required this.symbol,
    required this.companyName,
    required this.price,
    required this.change,
    required this.changePercent,
    required this.volume,
    required this.marketCap,
  });

  final String symbol;
  final String companyName;
  final double price;
  final double change;
  final double changePercent;
  final String volume;
  final String marketCap;
}
