import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_card.dart';

/// Main home screen with service cards, search, and promo banners
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App bar with location
          SliverAppBar(
            floating: true,
            pinned: true,
            expandedHeight: 120,
            backgroundColor: AppColors.grabGreen,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: AppColors.grabGreen,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: AppColors.white),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Current Location',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: AppColors.white70),
                              ),
                              Text(
                                'Ho Chi Minh City, Vietnam',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(color: AppColors.white),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => context.push('/notifications'),
                          icon: const Icon(
                            Icons.notifications_outlined,
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Search bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: GestureDetector(
                onTap: () {
                  // Navigate to search
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.grey100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search, color: AppColors.grey500),
                      const SizedBox(width: 12),
                      Text(
                        'Where are you going?',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppColors.grey500,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Service cards grid
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1,
                children: [
                  _ServiceCard(
                    icon: Icons.directions_car,
                    label: 'Ride',
                    color: AppColors.rideColor,
                    onTap: () => context.push('/ride'),
                  ),
                  _ServiceCard(
                    icon: Icons.restaurant,
                    label: 'Food',
                    color: AppColors.foodColor,
                    onTap: () => context.push('/food'),
                  ),
                  _ServiceCard(
                    icon: Icons.local_shipping,
                    label: 'Express',
                    color: AppColors.expressColor,
                    onTap: () => context.push('/express'),
                  ),
                  _ServiceCard(
                    icon: Icons.shopping_bag,
                    label: 'Mart',
                    color: AppColors.martColor,
                    onTap: () => context.push('/mart'),
                  ),
                  _ServiceCard(
                    icon: Icons.hotel,
                    label: 'Hotel',
                    color: AppColors.hotelColor,
                    onTap: () => context.push('/hotel'),
                  ),
                  _ServiceCard(
                    icon: Icons.account_balance_wallet,
                    label: 'Pay',
                    color: AppColors.payColor,
                    onTap: () => context.push('/wallet'),
                  ),
                ],
              ),
            ),
          ),

          // Saved locations
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Text(
                'Saved Places',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _SavedLocationTile(
                    icon: Icons.home,
                    label: 'Home',
                    address: '123 Nguyen Hue, District 1',
                    onTap: () {},
                  ),
                  _SavedLocationTile(
                    icon: Icons.work,
                    label: 'Work',
                    address: '456 Le Loi, District 3',
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),

          // Promo banners
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Text(
                'Promotions',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 160,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: 3,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  return GrabCard(
                    width: 280,
                    padding: EdgeInsets.zero,
                    child: Container(
                      width: 280,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(
                          colors: [
                            AppColors.grabGreen,
                            AppColors.grabGreen.withOpacity(0.7),
                          ],
                        ),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '50% OFF your next ride',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(color: AppColors.white),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Use code: GRAB50',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppColors.white70),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SavedLocationTile extends StatelessWidget {
  const _SavedLocationTile({
    required this.icon,
    required this.label,
    required this.address,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String address;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: AppColors.grey100,
        child: Icon(icon, color: AppColors.grabGreen),
      ),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(address),
      contentPadding: EdgeInsets.zero,
    );
  }
}
