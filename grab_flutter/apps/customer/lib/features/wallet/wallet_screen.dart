import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_card.dart';

/// Wallet screen showing balance and quick actions
class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GrabPay Wallet'),
        actions: [
          IconButton(icon: const Icon(Icons.history), onPressed: () => context.push('/wallet/transactions')),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Balance card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.grabGreen, AppColors.grabGreenDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Available Balance', style: TextStyle(color: AppColors.white.withOpacity(0.8), fontSize: 14)),
                  const SizedBox(height: 8),
                  const Text(
                    '500,000 ₫',
                    style: TextStyle(color: AppColors.white, fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _WalletAction(icon: Icons.add, label: 'Top Up', onTap: () => context.push('/wallet/topup')),
                      const SizedBox(width: 16),
                      _WalletAction(icon: Icons.send, label: 'Transfer', onTap: () {}),
                      const SizedBox(width: 16),
                      _WalletAction(icon: Icons.qr_code, label: 'QR Pay', onTap: () {}),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Recent transactions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Recent Transactions', style: Theme.of(context).textTheme.titleLarge),
                TextButton(
                  onPressed: () => context.push('/wallet/transactions'),
                  child: const Text('See All'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...List.generate(5, (index) {
              final isCredit = index % 3 == 0;
              final types = ['Ride Payment', 'Food Order', 'Top Up', 'Express', 'Mart Order'];
              final amounts = [-45000, -65000, 200000, -35000, -120000];
              return GrabCard(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: isCredit ? AppColors.success.withOpacity(0.1) : AppColors.error.withOpacity(0.1),
                      child: Icon(
                        isCredit ? Icons.add : Icons.remove,
                        color: isCredit ? AppColors.success : AppColors.error,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(types[index], style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text(
                            'Today, ${12 + index}:${index * 10}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${amounts[index] > 0 ? '+' : ''}${amounts[index]} ₫',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: amounts[index] > 0 ? AppColors.success : AppColors.grey800,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _WalletAction extends StatelessWidget {
  const _WalletAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.white.withOpacity(0.2),
            child: Icon(icon, color: AppColors.white),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: AppColors.white, fontSize: 12)),
        ],
      ),
    );
  }
}
