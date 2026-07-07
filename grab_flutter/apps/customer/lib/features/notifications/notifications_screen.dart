import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_card.dart';

/// Notifications screen
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(onPressed: () {}, child: const Text('Mark all read')),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {},
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 10,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final isUnread = index < 3;
            final notifications = [
              _NotifData(icon: Icons.directions_car, title: 'Ride Completed', subtitle: 'Your ride from Nguyen Hue to Le Loi has been completed. Rate your driver!', time: '2 min ago'),
              _NotifData(icon: Icons.restaurant, title: 'Order Delivered', subtitle: 'Your order from Pho Hung has been delivered. Enjoy your meal!', time: '15 min ago'),
              _NotifData(icon: Icons.local_offer, title: 'Special Offer!', subtitle: 'Get 50% off your next food order. Use code: GRAB50', time: '1 hour ago'),
              _NotifData(icon: Icons.account_balance_wallet, title: 'Top Up Successful', subtitle: 'Your GrabPay wallet has been topped up with 200,000 ₫', time: '2 hours ago'),
              _NotifData(icon: Icons.local_shipping, title: 'Express Delivered', subtitle: 'Your package has been delivered to the recipient.', time: 'Yesterday'),
            ];
            final notif = notifications[index % notifications.length];

            return GrabCard(
              onTap: () {},
              padding: const EdgeInsets.all(12),
              color: isUnread ? AppColors.grabGreen.withOpacity(0.03) : null,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.grabGreen.withOpacity(0.1),
                    child: Icon(notif.icon, color: AppColors.grabGreen, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                notif.title,
                                style: TextStyle(
                                  fontWeight: isUnread ? FontWeight.bold : FontWeight.w600,
                                ),
                              ),
                            ),
                            if (isUnread)
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.grabGreen,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          notif.subtitle,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.grey600),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          notif.time,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.grey500, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NotifData {
  const _NotifData({required this.icon, required this.title, required this.subtitle, required this.time});

  final IconData icon;
  final String title;
  final String subtitle;
  final String time;
}
