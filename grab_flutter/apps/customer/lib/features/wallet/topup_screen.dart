import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_button.dart';
import 'package:shared/widgets/grab_card.dart';

/// Wallet top-up screen
class TopUpScreen extends ConsumerStatefulWidget {
  const TopUpScreen({super.key});

  @override
  ConsumerState<TopUpScreen> createState() => _TopUpScreenState();
}

class _TopUpScreenState extends ConsumerState<TopUpScreen> {
  double _selectedAmount = 100000;
  final _customController = TextEditingController();
  String _paymentMethod = 'card';

  final _presetAmounts = [50000.0, 100000.0, 200000.0, 500000.0, 1000000.0];

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Top Up')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select Amount', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _presetAmounts.map((amount) {
                final isSelected = _selectedAmount == amount;
                return GestureDetector(
                  onTap: () => setState(() => _selectedAmount = amount),
                  child: Container(
                    width: (MediaQuery.of(context).size.width - 56) / 3,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.grabGreen.withOpacity(0.1) : AppColors.grey50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? AppColors.grabGreen : AppColors.grey300,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Text(
                      '${amount.round()} ₫',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isSelected ? AppColors.grabGreen : AppColors.grey800,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _customController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Custom amount',
                hintText: 'Enter amount',
                prefixText: '₫ ',
              ),
              onChanged: (value) {
                final amount = double.tryParse(value);
                if (amount != null) setState(() => _selectedAmount = amount);
              },
            ),
            const SizedBox(height: 24),
            Text('Payment Method', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            RadioListTile<String>(
              value: 'card',
              groupValue: _paymentMethod,
              onChanged: (v) => setState(() => _paymentMethod = v!),
              activeColor: AppColors.grabGreen,
              title: const Text('Credit/Debit Card'),
              subtitle: const Text('**** **** **** 1234'),
              secondary: const Icon(Icons.credit_card, color: AppColors.grabGreen),
            ),
            RadioListTile<String>(
              value: 'bank',
              groupValue: _paymentMethod,
              onChanged: (v) => setState(() => _paymentMethod = v!),
              activeColor: AppColors.grabGreen,
              title: const Text('Bank Transfer'),
              subtitle: const Text('Link your bank account'),
              secondary: const Icon(Icons.account_balance, color: AppColors.grabGreen),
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
          text: 'Top Up ${_selectedAmount.round()} ₫',
        ),
      ),
    );
  }
}
