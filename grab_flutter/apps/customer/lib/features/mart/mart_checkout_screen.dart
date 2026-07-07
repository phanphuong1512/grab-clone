import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_button.dart';
import 'package:shared/widgets/grab_card.dart';

/// Mart checkout screen
class MartCheckoutScreen extends ConsumerStatefulWidget {
  const MartCheckoutScreen({super.key});

  @override
  ConsumerState<MartCheckoutScreen> createState() => _MartCheckoutScreenState();
}

class _MartCheckoutScreenState extends ConsumerState<MartCheckoutScreen> {
  String _paymentMethod = 'grab_pay';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Delivery Address', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            GrabCard(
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
                        Text('123 Nguyen Hue, District 1', style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.grey400),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('Order Summary', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            GrabCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _SummaryRow(label: 'Subtotal', value: '225,000 ₫'),
                  _SummaryRow(label: 'Delivery Fee', value: '15,000 ₫'),
                  const Divider(),
                  _SummaryRow(label: 'Total', value: '240,000 ₫', isBold: true),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('Payment Method', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            RadioListTile<String>(
              value: 'grab_pay',
              groupValue: _paymentMethod,
              onChanged: (v) => setState(() => _paymentMethod = v!),
              activeColor: AppColors.grabGreen,
              title: const Text('GrabPay'),
              subtitle: const Text('Balance: 500,000 ₫'),
              secondary: const Icon(Icons.account_balance_wallet, color: AppColors.grabGreen),
            ),
            RadioListTile<String>(
              value: 'cash',
              groupValue: _paymentMethod,
              onChanged: (v) => setState(() => _paymentMethod = v!),
              activeColor: AppColors.grabGreen,
              title: const Text('Cash'),
              subtitle: const Text('Pay on delivery'),
              secondary: const Icon(Icons.money, color: AppColors.grabGreen),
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
          onPressed: () => Navigator.pop(context),
          text: 'Place Order - 240,000 ₫',
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value, this.isBold = false});

  final String label;
  final String value;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.w500)),
        ],
      ),
    );
  }
}
