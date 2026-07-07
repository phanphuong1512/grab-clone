import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _adminPrimary = Color(0xFF1A1A2E);
const _adminAccent = Color(0xFF0F3460);

final _rideEnabledProvider = StateProvider<bool>((ref) => true);
final _foodEnabledProvider = StateProvider<bool>((ref) => true);
final _expressEnabledProvider = StateProvider<bool>((ref) => true);
final _martEnabledProvider = StateProvider<bool>((ref) => true);
final _hotelEnabledProvider = StateProvider<bool>((ref) => true);

class PlatformSettingsScreen extends ConsumerWidget {
  const PlatformSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Platform Settings'), automaticallyImplyLeading: false),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Fee Structure
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Fee Structure', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    _SettingsRow(
                      label: 'Base Platform Fee',
                      value: '15%',
                      onEdit: () => _showEditDialog(context, 'Base Platform Fee', '15'),
                    ),
                    _SettingsRow(
                      label: 'Ride Commission',
                      value: '20%',
                      onEdit: () => _showEditDialog(context, 'Ride Commission', '20'),
                    ),
                    _SettingsRow(
                      label: 'Food Commission',
                      value: '15%',
                      onEdit: () => _showEditDialog(context, 'Food Commission', '15'),
                    ),
                    _SettingsRow(
                      label: 'Express Commission',
                      value: '18%',
                      onEdit: () => _showEditDialog(context, 'Express Commission', '18'),
                    ),
                    _SettingsRow(
                      label: 'Mart Commission',
                      value: '12%',
                      onEdit: () => _showEditDialog(context, 'Mart Commission', '12'),
                    ),
                    _SettingsRow(
                      label: 'Hotel Commission',
                      value: '10%',
                      onEdit: () => _showEditDialog(context, 'Hotel Commission', '10'),
                    ),
                    _SettingsRow(
                      label: 'Surge Multiplier Cap',
                      value: '3.0x',
                      onEdit: () => _showEditDialog(context, 'Surge Multiplier Cap', '3.0'),
                    ),
                    _SettingsRow(
                      label: 'Cancellation Fee',
                      value: '\$5.00',
                      onEdit: () => _showEditDialog(context, 'Cancellation Fee', '5.00'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Service Toggles
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Service Toggles', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Enable or disable services platform-wide', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                    const SizedBox(height: 16),
                    _ServiceToggle(
                      icon: Icons.directions_car,
                      label: 'Ride Service',
                      subtitle: 'GrabCar, GrabBike',
                      color: Colors.green,
                      value: ref.watch(_rideEnabledProvider),
                      onChanged: (v) => ref.read(_rideEnabledProvider.notifier).state = v,
                    ),
                    _ServiceToggle(
                      icon: Icons.restaurant,
                      label: 'Food Delivery',
                      subtitle: 'GrabFood',
                      color: Colors.orange,
                      value: ref.watch(_foodEnabledProvider),
                      onChanged: (v) => ref.read(_foodEnabledProvider.notifier).state = v,
                    ),
                    _ServiceToggle(
                      icon: Icons.local_shipping,
                      label: 'Express Delivery',
                      subtitle: 'GrabExpress',
                      color: Colors.blue,
                      value: ref.watch(_expressEnabledProvider),
                      onChanged: (v) => ref.read(_expressEnabledProvider.notifier).state = v,
                    ),
                    _ServiceToggle(
                      icon: Icons.shopping_bag,
                      label: 'Mart Service',
                      subtitle: 'GrabMart',
                      color: Colors.purple,
                      value: ref.watch(_martEnabledProvider),
                      onChanged: (v) => ref.read(_martEnabledProvider.notifier).state = v,
                    ),
                    _ServiceToggle(
                      icon: Icons.hotel,
                      label: 'Hotel Booking',
                      subtitle: 'GrabHotels',
                      color: Colors.indigo,
                      value: ref.watch(_hotelEnabledProvider),
                      onChanged: (v) => ref.read(_hotelEnabledProvider.notifier).state = v,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Other settings
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Other Settings', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    _SettingsRow(label: 'Max Order Value', value: '\$500.00', onEdit: () {}),
                    _SettingsRow(label: 'Min Order for Free Delivery', value: '\$25.00', onEdit: () {}),
                    _SettingsRow(label: 'Driver Payout Frequency', value: 'Weekly', onEdit: () {}),
                    _SettingsRow(label: 'Merchant Payout Frequency', value: 'Bi-weekly', onEdit: () {}),
                    _SettingsRow(label: 'Support Email', value: 'support@grab.com', onEdit: () {}),
                    _SettingsRow(label: 'Maintenance Mode', value: 'Disabled', onEdit: () {}),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context, String label, String currentValue) {
    final controller = TextEditingController(text: currentValue);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit $label'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Save')),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({required this.label, required this.value, required this.onEdit});

  final String label;
  final String value;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 14))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(width: 16),
          IconButton(
            icon: const Icon(Icons.edit, size: 16),
            onPressed: onEdit,
            tooltip: 'Edit',
          ),
        ],
      ),
    );
  }
}

class _ServiceToggle extends StatelessWidget {
  const _ServiceToggle({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: color,
          ),
        ],
      ),
    );
  }
}
