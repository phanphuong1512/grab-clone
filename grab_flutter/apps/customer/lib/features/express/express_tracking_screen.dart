import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_card.dart';

/// Express delivery tracking screen
class ExpressTrackingScreen extends ConsumerWidget {
  const ExpressTrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Track Delivery')),
      body: Stack(
        children: [
          // Map placeholder
          Container(
            height: MediaQuery.of(context).size.height * 0.45,
            color: AppColors.grey200,
            child: const Center(
              child: Icon(Icons.map, size: 64, color: AppColors.grey400),
            ),
          ),

          // Info card
          Positioned(
            top: MediaQuery.of(context).size.height * 0.38,
            left: 0,
            right: 0,
            child: GrabCard(
              borderRadius: 20,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.local_shipping, color: AppColors.expressColor),
                      const SizedBox(width: 8),
                      Text(
                        'In Transit',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: AppColors.expressColor,
                            ),
                      ),
                      const Spacer(),
                      Text(
                        'Est. 15 min',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: AppColors.grey200,
                        child: Icon(Icons.person, color: AppColors.grey600),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Le Van D', style: Theme.of(context).textTheme.titleSmall),
                            Text('ABC-5678', style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.phone, color: AppColors.grabGreen),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.chat, color: AppColors.grabGreen),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _InfoRow(icon: Icons.circle, label: 'Pickup', value: '123 Nguyen Hue, District 1'),
                  const SizedBox(height: 8),
                  _InfoRow(icon: Icons.location_on, label: 'Dropoff', value: '456 Le Loi, District 3'),
                  const SizedBox(height: 8),
                  _InfoRow(icon: Icons.inventory_2, label: 'Item', value: 'Documents'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 12, color: AppColors.grey500),
        const SizedBox(width: 8),
        Text('$label: ', style: const TextStyle(color: AppColors.grey600)),
        Expanded(child: Text(value)),
      ],
    );
  }
}
