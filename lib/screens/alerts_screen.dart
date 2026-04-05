import 'package:flutter/material.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  bool _priceAlertsEnabled = true;
  bool _collectionAlertsEnabled = true;
  bool _marketAlertsEnabled = false;
  bool _pushNotificationsEnabled = true;

  final List<_AlertItem> _recentAlerts = [
    const _AlertItem(
      title: 'Price drop detected',
      message: 'Charizard ex dropped below your target price.',
      time: '2h ago',
      icon: Icons.trending_down,
    ),
    const _AlertItem(
      title: 'Collection update',
      message: 'A new card was added to your collection.',
      time: '5h ago',
      icon: Icons.collections_bookmark,
    ),
    const _AlertItem(
      title: 'Market movement',
      message: 'Pikachu cards are trending upward today.',
      time: '1d ago',
      icon: Icons.show_chart,
    ),
  ];

  void _clearAlerts() {
    setState(() {
      _recentAlerts.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Alerts cleared'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts'),
        actions: [
          IconButton(
            onPressed: _recentAlerts.isEmpty ? null : _clearAlerts,
            icon: const Icon(Icons.delete_sweep),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: _pushNotificationsEnabled,
                  onChanged: (value) {
                    setState(() {
                      _pushNotificationsEnabled = value;
                    });
                  },
                  title: const Text('Push notifications'),
                  subtitle: const Text('Enable app notifications'),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: _priceAlertsEnabled,
                  onChanged: (value) {
                    setState(() {
                      _priceAlertsEnabled = value;
                    });
                  },
                  title: const Text('Price alerts'),
                  subtitle: const Text('Notify when card prices change'),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: _collectionAlertsEnabled,
                  onChanged: (value) {
                    setState(() {
                      _collectionAlertsEnabled = value;
                    });
                  },
                  title: const Text('Collection alerts'),
                  subtitle: const Text('Notify when collection changes'),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: _marketAlertsEnabled,
                  onChanged: (value) {
                    setState(() {
                      _marketAlertsEnabled = value;
                    });
                  },
                  title: const Text('Market alerts'),
                  subtitle: const Text('Notify on major market movement'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Recent Alerts',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          if (_recentAlerts.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No alerts right now.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            ..._recentAlerts.map(
              (alert) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Icon(alert.icon),
                  ),
                  title: Text(alert.title),
                  subtitle: Text(alert.message),
                  trailing: Text(
                    alert.time,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AlertItem {
  final String title;
  final String message;
  final String time;
  final IconData icon;

  const _AlertItem({
    required this.title,
    required this.message,
    required this.time,
    required this.icon,
  });
}