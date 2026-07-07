import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_card.dart';

/// Mart store list screen
class StoreListScreen extends ConsumerWidget {
  const StoreListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GrabMart'),
        actions: [
          IconButton(icon: const Icon(Icons.shopping_cart), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          // Search
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search stores or products...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),

          // Category chips
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _CategoryChip(label: 'All', isSelected: true, onTap: () {}),
                _CategoryChip(label: 'Grocery', isSelected: false, onTap: () {}),
                _CategoryChip(label: 'Pharmacy', isSelected: false, onTap: () {}),
                _CategoryChip(label: 'Convenience', isSelected: false, onTap: () {}),
                _CategoryChip(label: 'Pet Shop', isSelected: false, onTap: () {}),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Store list
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {},
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: 8,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return GrabCard(
                    onTap: () => context.push('/mart/store/store-$index'),
                    padding: EdgeInsets.zero,
                    child: Row(
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: AppColors.grey200,
                            borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
                          ),
                          child: const Center(
                            child: Icon(Icons.store, size: 36, color: AppColors.grey400),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Store ${index + 1}', style: Theme.of(context).textTheme.titleMedium),
                                Text(
                                  'Grocery & Fresh',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.grey600),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.star, size: 14, color: AppColors.warning),
                                    const SizedBox(width: 4),
                                    Text('${4.0 + index * 0.1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                    const SizedBox(width: 12),
                                    const Icon(Icons.access_time, size: 14, color: AppColors.grey500),
                                    const SizedBox(width: 4),
                                    Text('${20 + index * 5} min', style: const TextStyle(fontSize: 12)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label, required this.isSelected, required this.onTap});

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.grabGreen.withOpacity(0.2),
        checkmarkColor: AppColors.grabGreen,
      ),
    );
  }
}
