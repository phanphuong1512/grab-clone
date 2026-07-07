import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotificationSetting {
  final String id;
  final String title;
  final String description;
  final bool enabled;

  const NotificationSetting({
    required this.id,
    required this.title,
    required this.description,
    required this.enabled,
  });

  NotificationSetting copyWith({
    String? id,
    String? title,
    String? description,
    bool? enabled,
  }) {
    return NotificationSetting(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      enabled: enabled ?? this.enabled,
    );
  }
}

final _settingsProvider =
    StateProvider<List<NotificationSetting>>((ref) => [
          const NotificationSetting(
            id: 'new_order',
            title: 'New Orders',
            description: 'Receive notifications when a new order is placed',
            enabled: true,
          ),
          const NotificationSetting(
            id: 'order_cancelled',
            title: 'Order Cancellations',
            description: 'Receive notifications when an order is cancelled',
            enabled: true,
          ),
          const NotificationSetting(
            id: 'order_ready',
            title: 'Order Ready for Pickup',
            description:
                'Receive notifications when a delivery driver arrives',
            enabled: true,
          ),
          const NotificationSetting(
            id: 'new_review',
            title: 'New Reviews',
            description: 'Receive notifications when a customer leaves a review',
            enabled: true,
          ),
          const NotificationSetting(
            id: 'low_stock',
            title: 'Low Stock Alerts',
            description:
                'Receive notifications when product stock is running low',
            enabled: false,
          ),
          const NotificationSetting(
            id: 'daily_summary',
            title: 'Daily Summary',
            description:
                'Receive a daily summary of your store performance',
            enabled: true,
          ),
          const NotificationSetting(
            id: 'weekly_report',
            title: 'Weekly Report',
            description: 'Receive a weekly performance report',
            enabled: true,
          ),
          const NotificationSetting(
            id: 'promotions',
            title: 'Promotions & Tips',
            description:
                'Receive tips and promotional suggestions from Grab',
            enabled: false,
          ),
          const NotificationSetting(
            id: 'system_updates',
            title: 'System Updates',
            description:
                'Receive notifications about app updates and maintenance',
            enabled: true,
          ),
        ]);

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(_settingsProvider);

    // Group settings
    final orderSettings =
        settings.where((s) => s.id.startsWith('order') || s.id == 'new_order').toList();
    final businessSettings = settings
        .where((s) =>
            s.id == 'new_review' ||
            s.id == 'low_stock' ||
            s.id == 'daily_summary' ||
            s.id == 'weekly_report')
        .toList();
    final otherSettings = settings
        .where((s) => s.id == 'promotions' || s.id == 'system_updates')
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader(title: 'Order Notifications'),
          ...orderSettings.map(
            (setting) => _NotificationTile(
              setting: setting,
              onToggle: () => _toggleSetting(ref, setting.id),
            ),
          ),
          const SizedBox(height: 16),
          _SectionHeader(title: 'Business Notifications'),
          ...businessSettings.map(
            (setting) => _NotificationTile(
              setting: setting,
              onToggle: () => _toggleSetting(ref, setting.id),
            ),
          ),
          const SizedBox(height: 16),
          _SectionHeader(title: 'Other'),
          ...otherSettings.map(
            (setting) => _NotificationTile(
              setting: setting,
              onToggle: () => _toggleSetting(ref, setting.id),
            ),
          ),
        ],
      ),
    );
  }

  void _toggleSetting(WidgetRef ref, String settingId) {
    final settings = ref.read(_settingsProvider);
    ref.read(_settingsProvider.notifier).state = settings.map((s) {
      if (s.id != settingId) return s;
      return s.copyWith(enabled: !s.enabled);
    }).toList();
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationSetting setting;
  final VoidCallback onToggle;

  const _NotificationTile({
    required this.setting,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: SwitchListTile(
        title: Text(setting.title),
        subtitle: Text(
          setting.description,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        value: setting.enabled,
        onChanged: (_) => onToggle(),
        activeColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
