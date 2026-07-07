import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_card.dart';

/// Food order tracking screen with status timeline
class OrderTrackingScreen extends ConsumerWidget {
  const OrderTrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order Tracking')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order status header
            GrabCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Icon(Icons.check_circle, size: 64, color: AppColors.grabGreen),
                  const SizedBox(height: 12),
                  Text(
                    'Your order is being prepared!',
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Estimated delivery: 25 min',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.grey600),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Progress timeline
            GrabCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _TimelineStep(
                    title: 'Order Placed',
                    subtitle: '12:30 PM',
                    isCompleted: true,
                    isActive: false,
                  ),
                  _TimelineStep(
                    title: 'Order Confirmed',
                    subtitle: '12:32 PM',
                    isCompleted: true,
                    isActive: false,
                  ),
                  _TimelineStep(
                    title: 'Preparing Food',
                    subtitle: 'Estimated 15 min',
                    isCompleted: false,
                    isActive: true,
                  ),
                  _TimelineStep(
                    title: 'Out for Delivery',
                    subtitle: '',
                    isCompleted: false,
                    isActive: false,
                  ),
                  _TimelineStep(
                    title: 'Delivered',
                    subtitle: '',
                    isCompleted: false,
                    isActive: false,
                    isLast: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Driver info
            GrabCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.grey200,
                    child: Icon(Icons.person, color: AppColors.grey600),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Driver: Tran Van C', style: Theme.of(context).textTheme.titleSmall),
                        Text('Will pick up your order soon', style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.phone, color: AppColors.grabGreen),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Order summary
            Text('Order Summary', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            GrabCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _OrderItemRow(name: 'Pho Bo x1', price: '65,000 ₫'),
                  _OrderItemRow(name: 'Banh Mi x2', price: '60,000 ₫'),
                  _OrderItemRow(name: 'Iced Coffee x1', price: '20,000 ₫'),
                  const Divider(),
                  _OrderItemRow(name: 'Total', price: '140,000 ₫', isBold: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.title,
    required this.subtitle,
    required this.isCompleted,
    required this.isActive,
    this.isLast = false,
  });

  final String title;
  final String subtitle;
  final bool isCompleted;
  final bool isActive;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Icon(
                isCompleted
                    ? Icons.check_circle
                    : isActive
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                color: isCompleted || isActive ? AppColors.grabGreen : AppColors.grey300,
                size: 24,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isCompleted ? AppColors.grabGreen : AppColors.grey300,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isActive ? AppColors.grabGreen : AppColors.grey800,
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderItemRow extends StatelessWidget {
  const _OrderItemRow({required this.name, required this.price, this.isBold = false});

  final String name;
  final String price;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(price, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}
