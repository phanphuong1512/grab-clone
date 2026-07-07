import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_button.dart';

/// Hotel detail screen with amenities and rooms
class HotelDetailScreen extends ConsumerWidget {
  const HotelDetailScreen({super.key, required this.hotelId});

  final String hotelId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: AppColors.grey200,
                child: const Center(child: Icon(Icons.hotel, size: 64, color: AppColors.grey400)),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text('Grand Hotel', style: Theme.of(context).textTheme.headlineMedium)),
                      Row(
                        children: [
                          const Icon(Icons.star, color: AppColors.warning),
                          const SizedBox(width: 4),
                          Text('4.5', style: Theme.of(context).textTheme.titleLarge),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('District 1, Ho Chi Minh City', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.grey600)),
                  const SizedBox(height: 16),
                  // Amenities
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _AmenityChip(icon: Icons.wifi, label: 'WiFi'),
                      _AmenityChip(icon: Icons.pool, label: 'Pool'),
                      _AmenityChip(icon: Icons.local_parking, label: 'Parking'),
                      _AmenityChip(icon: Icons.fitness_center, label: 'Gym'),
                      _AmenityChip(icon: Icons.restaurant, label: 'Restaurant'),
                      _AmenityChip(icon: Icons.spa, label: 'Spa'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Description', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                    'Experience luxury at its finest at Grand Hotel. Located in the heart of District 1, our hotel offers world-class amenities, exceptional service, and stunning city views. Perfect for both business and leisure travelers.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  Text('Available Rooms', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  ...List.generate(3, (index) {
                    final rooms = ['Standard Room', 'Deluxe Room', 'Suite'];
                    final prices = [800000, 1200000, 2500000];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: AppColors.grey100,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.bed, size: 32, color: AppColors.grey400),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(rooms[index], style: Theme.of(context).textTheme.titleSmall),
                                  Text('1 King bed, City view', style: Theme.of(context).textTheme.bodySmall),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${prices[index]} ₫ / night',
                                    style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.hotelColor),
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () {},
                              child: const Text('Select'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmenityChip extends StatelessWidget {
  const _AmenityChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 16, color: AppColors.grabGreen),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      backgroundColor: AppColors.grabGreen.withOpacity(0.1),
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
