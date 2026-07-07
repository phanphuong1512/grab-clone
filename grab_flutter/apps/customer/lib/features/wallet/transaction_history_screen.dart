import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_card.dart';

/// Transaction history screen with filters
class TransactionHistoryScreen extends ConsumerStatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  ConsumerState<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends ConsumerState<TransactionHistoryScreen> {
  String _filter = 'All';
  final _filters = ['All', 'Top Up', 'Payment', 'Refund', 'Transfer'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: Column(
        children: [
          // Filters
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = _filters[index];
                return FilterChip(
                  label: Text(filter),
                  selected: filter == _filter,
                  onSelected: (_) => setState(() => _filter = filter),
                  selectedColor: AppColors.grabGreen.withOpacity(0.2),
                  checkmarkColor: AppColors.grabGreen,
                );
              },
            ),
          ),

          // Transaction list
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {},
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: 15,
                itemBuilder: (context, index) {
                  final isCredit = index % 4 == 0;
                  final types = ['Ride Payment', 'Food Order', 'Top Up', 'Express Delivery', 'Mart Order'];
                  final typeIndex = index % types.length;
                  final amount = isCredit ? 200000.0 : -(30000 + index * 10000).toDouble();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (index == 0 || index == 5 || index == 10)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            index == 0 ? 'Today' : index == 5 ? 'Yesterday' : 'This Week',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppColors.grey600),
                          ),
                        ),
                      GrabCard(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: isCredit
                                  ? AppColors.success.withOpacity(0.1)
                                  : AppColors.grey100,
                              child: Icon(
                                isCredit ? Icons.arrow_downward : _getIcon(typeIndex),
                                color: isCredit ? AppColors.success : AppColors.grey600,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(types[typeIndex], style: const TextStyle(fontWeight: FontWeight.w600)),
                                  Text(
                                    '${12 + index}:${(index * 15) % 60}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${amount > 0 ? '+' : ''}${amount.round()} ₫',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: amount > 0 ? AppColors.success : AppColors.grey800,
                                  ),
                                ),
                                Text(
                                  'Completed',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.success, fontSize: 10),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIcon(int index) {
    switch (index) {
      case 0: return Icons.directions_car;
      case 1: return Icons.restaurant;
      case 2: return Icons.add;
      case 3: return Icons.local_shipping;
      case 4: return Icons.shopping_bag;
      default: return Icons.payment;
    }
  }
}
