import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_button.dart';
import 'package:shared/widgets/grab_card.dart';

/// Food order checkout screen
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  String _paymentMethod = 'grab_pay';
  bool _isPlacingOrder = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Delivery address
            Text('Delivery Address', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            GrabCard(
              onTap: () {},
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.location_on, color: AppColors.grabGreen),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Home', style: Theme.of(context).textTheme.titleSmall),
                        Text(
                          '123 Nguyen Hue, District 1, Ho Chi Minh City',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.grey600),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.grey400),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Delivery time
            Text('Delivery Time', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            GrabCard(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.access_time, color: AppColors.grabGreen),
                  const SizedBox(width: 12),
                  Text('Estimated: 25-35 min'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Payment method
            Text('Payment Method', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            _PaymentOption(
              icon: Icons.account_balance_wallet,
              title: 'GrabPay',
              subtitle: 'Balance: 500,000 ₫',
              value: 'grab_pay',
              groupValue: _paymentMethod,
              onChanged: (v) => setState(() => _paymentMethod = v!),
            ),
            _PaymentOption(
              icon: Icons.money,
              title: 'Cash',
              subtitle: 'Pay when you receive',
              value: 'cash',
              groupValue: _paymentMethod,
              onChanged: (v) => setState(() => _paymentMethod = v!),
            ),
            const SizedBox(height: 20),

            // Delivery note
            Text('Delivery Note', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            TextField(
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'E.g., Ring the doorbell, leave at door...',
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppColors.white,
          boxShadow: [BoxShadow(color: AppColors.grey200, blurRadius: 8, offset: Offset(0, -2))],
        ),
        child: GrabButton(
          onPressed: () async {
            setState(() => _isPlacingOrder = true);
            await Future.delayed(const Duration(seconds: 2));
            if (mounted) {
              setState(() => _isPlacingOrder = false);
              context.push('/food/tracking');
            }
          },
          text: 'Place Order - 140,000 ₫',
          isLoading: _isPlacingOrder,
        ),
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  const _PaymentOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String value;
  final String groupValue;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return RadioListTile<String>(
      value: value,
      groupValue: groupValue,
      onChanged: onChanged,
      activeColor: AppColors.grabGreen,
      secondary: Icon(icon, color: AppColors.grabGreen),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: value == groupValue ? AppColors.grabGreen : AppColors.grey200,
        ),
      ),
    );
  }
}
