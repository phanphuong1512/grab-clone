import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_button.dart';

/// Restaurant detail screen with menu items
class RestaurantDetailScreen extends ConsumerWidget {
  const RestaurantDetailScreen({super.key, required this.restaurantId});

  final String restaurantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: AppColors.grey200,
                child: const Center(
                  child: Icon(Icons.restaurant, size: 64, color: AppColors.grey400),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Restaurant Details',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 18, color: AppColors.warning),
                      const SizedBox(width: 4),
                      const Text('4.5 (200+)', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(width: 16),
                      const Icon(Icons.access_time, size: 18, color: AppColors.grey500),
                      const SizedBox(width: 4),
                      const Text('20-30 min'),
                      const SizedBox(width: 16),
                      const Icon(Icons.delivery_dining, size: 18, color: AppColors.grabGreen),
                      const SizedBox(width: 4),
                      Text('Free delivery', style: TextStyle(color: AppColors.grabGreen, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '123 Nguyen Hue, District 1, Ho Chi Minh City',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.grey600),
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: Divider()),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text('Menu', style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return ListTile(
                  leading: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.grey200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.fastfood, color: AppColors.grey400),
                  ),
                  title: Text('Menu Item ${index + 1}'),
                  subtitle: Text(
                    'Delicious item description',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${(index + 1) * 25000} ₫',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.grabGreen.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '+ Add',
                          style: TextStyle(color: AppColors.grabGreen, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  onTap: () {},
                );
              },
              childCount: 15,
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppColors.white,
          boxShadow: [BoxShadow(color: AppColors.grey200, blurRadius: 8, offset: Offset(0, -2))],
        ),
        child: GrabButton(
          onPressed: () {},
          text: 'View Cart (3 items) - 85,000 ₫',
          icon: Icons.shopping_cart,
        ),
      ),
    );
  }
}
