import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_card.dart';

/// Saved addresses screen
class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Addresses'),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.add)),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 4,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final addresses = [
            _AddressData(icon: Icons.home, label: 'Home', address: '123 Nguyen Hue, District 1, Ho Chi Minh City'),
            _AddressData(icon: Icons.work, label: 'Work', address: '456 Le Loi, District 3, Ho Chi Minh City'),
            _AddressData(icon: Icons.school, label: 'University', address: '789 Vo Van Tan, District 3, Ho Chi Minh City'),
            _AddressData(icon: Icons.location_on, label: 'Gym', address: '321 Hai Ba Trung, District 1, Ho Chi Minh City'),
          ];
          final addr = addresses[index];

          return GrabCard(
            onTap: () {},
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.grabGreen.withOpacity(0.1),
                  child: Icon(addr.icon, color: AppColors.grabGreen),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(addr.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text(
                        addr.address,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.grey600),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                PopupMenuButton(
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    const PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                  icon: const Icon(Icons.more_vert, color: AppColors.grey500),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AddressData {
  const _AddressData({required this.icon, required this.label, required this.address});

  final IconData icon;
  final String label;
  final String address;
}
