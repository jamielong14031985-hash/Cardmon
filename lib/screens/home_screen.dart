import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _bg = Color(0xFFF4F7FB);
  static const _ink = Color(0xFF111827);
  static const _muted = Color(0xFF6B7280);
  static const _blue = Color(0xFF1E88E5);
  static const _red = Color(0xFFE53935);
  static const _yellow = Color(0xFFFFCA28);
  static const _green = Color(0xFF16A34A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
          children: const [
            _TopHeader(),
            SizedBox(height: 20),
            _HeroCard(),
            SizedBox(height: 20),
            _QuickActions(),
            SizedBox(height: 20),
            _SectionTitle(
              title: 'Trending collections',
              action: 'See all',
            ),
            SizedBox(height: 12),
            _TrendingRow(),
            SizedBox(height: 20),
            _SectionTitle(
              title: 'Biggest movers',
              action: 'View market',
            ),
            SizedBox(height: 12),
            _MoversList(),
            SizedBox(height: 20),
            _SectionTitle(
              title: 'Watchlist',
              action: 'Manage',
            ),
            SizedBox(height: 12),
            _WatchlistCard(),
          ],
        ),
      ),
    );
  }
}

class _TopHeader extends StatelessWidget {
  const _TopHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cardmon',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: HomeScreen._ink,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Catch price spikes before everyone else.',
                style: TextStyle(
                  fontSize: 15,
                  color: HomeScreen._muted,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.catching_pokemon_rounded,
            color: HomeScreen._red,
            size: 28,
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1E88E5),
            Color(0xFF42A5F5),
            Color(0xFFFFCA28),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(
            color: Color(0x261E88E5),
            blurRadius: 28,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Collector Score +18%',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Your collection is heating up.',
            style: TextStyle(
              fontSize: 27,
              height: 1.1,
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Search cards, scan cards, and track your favorite Pokemon picks.',
            style: TextStyle(
              fontSize: 14.5,
              height: 1.5,
              color: Colors.white.withValues(alpha: 0.92),
            ),
          ),
          const SizedBox(height: 20),
          const Row(
            children: [
              Expanded(
                child: _HeroStat(
                  label: 'Portfolio',
                  value: '\$12,480',
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _HeroStat(
                  label: 'Today',
                  value: '+\$324',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  final String label;
  final String value;

  const _HeroStat({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.88),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: _ActionTile(
            icon: Icons.search_rounded,
            label: 'Search',
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _ActionTile(
            icon: Icons.qr_code_scanner_rounded,
            label: 'Scan',
            highlighted: true,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _ActionTile(
            icon: Icons.favorite_rounded,
            label: 'Watchlist',
          ),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool highlighted;

  const _ActionTile({
    required this.icon,
    required this.label,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg = highlighted ? HomeScreen._red : Colors.white;
    final fg = highlighted ? Colors.white : HomeScreen._ink;
    final sub = highlighted ? Colors.white70 : HomeScreen._muted;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: fg, size: 28),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Open',
            style: TextStyle(
              color: sub,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String action;

  const _SectionTitle({
    required this.title,
    required this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: HomeScreen._ink,
            ),
          ),
        ),
        Text(
          action,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: HomeScreen._blue,
          ),
        ),
      ],
    );
  }
}

class _TrendingRow extends StatelessWidget {
  const _TrendingRow();

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _TrendCard(
            title: 'Base Set',
            subtitle: 'Vintage heat',
            icon: Icons.auto_awesome_rounded,
            color: Color(0xFFE53935),
          ),
          SizedBox(width: 12),
          _TrendCard(
            title: '151',
            subtitle: 'Modern favorite',
            icon: Icons.bolt_rounded,
            color: Color(0xFF1E88E5),
          ),
          SizedBox(width: 12),
          _TrendCard(
            title: 'Japanese Promos',
            subtitle: 'Low pop chase',
            icon: Icons.stars_rounded,
            color: Color(0xFFFFB300),
          ),
        ],
      ),
    );
  }
}

class _TrendCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _TrendCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 170,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: HomeScreen._ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(
              color: HomeScreen._muted,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'Trending now',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoversList extends StatelessWidget {
  const _MoversList();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _MoverTile(
          name: 'Charizard ex #199',
          set: 'Obsidian Flames',
          price: '\$184',
          change: '+12.4%',
          positive: true,
        ),
        SizedBox(height: 12),
        _MoverTile(
          name: 'Pikachu VMAX #TG17',
          set: 'Trainer Gallery',
          price: '\$96',
          change: '+8.1%',
          positive: true,
        ),
        SizedBox(height: 12),
        _MoverTile(
          name: 'Mewtwo GX #78',
          set: 'Hidden Fates',
          price: '\$72',
          change: '-3.2%',
          positive: false,
        ),
      ],
    );
  }
}

class _MoverTile extends StatelessWidget {
  final String name;
  final String set;
  final String price;
  final String change;
  final bool positive;

  const _MoverTile({
    required this.name,
    required this.set,
    required this.price,
    required this.change,
    required this.positive,
  });

  @override
  Widget build(BuildContext context) {
    final badgeColor = positive ? HomeScreen._green : HomeScreen._red;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                colors: positive
                    ? [
                        const Color(0x2216A34A),
                        const Color(0x1416A34A),
                      ]
                    : [
                        const Color(0x22E53935),
                        const Color(0x14E53935),
                      ],
              ),
            ),
            child: Icon(
              positive ? Icons.trending_up_rounded : Icons.trending_down_rounded,
              color: badgeColor,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: HomeScreen._ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  set,
                  style: const TextStyle(
                    fontSize: 13,
                    color: HomeScreen._muted,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                price,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: HomeScreen._ink,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  change,
                  style: TextStyle(
                    color: badgeColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WatchlistCard extends StatelessWidget {
  const _WatchlistCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: HomeScreen._yellow.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.visibility_rounded,
              color: HomeScreen._yellow,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '2 watchlist alerts ready',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Rayquaza V and Gengar alt art both moved into your target zone.',
                  style: TextStyle(
                    color: Color(0xFFD1D5DB),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
