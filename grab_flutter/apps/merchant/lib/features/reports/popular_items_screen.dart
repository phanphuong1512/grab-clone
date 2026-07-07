import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PopularItem {
  final String id;
  final String name;
  final int orderCount;
  final double revenue;
  final double avgRating;
  final String category;

  const PopularItem({
    required this.id,
    required this.name,
    required this.orderCount,
    required this.revenue,
    required this.avgRating,
    required this.category,
  });
}

final _popularItemsProvider = Provider<List<PopularItem>>((ref) {
  return const [
    PopularItem(
      id: 'pi-1',
      name: 'Grilled Salmon',
      orderCount: 156,
      revenue: 3898.44,
      avgRating: 4.8,
      category: 'Main Course',
    ),
    PopularItem(
      id: 'pi-2',
      name: 'Chicken Wings',
      orderCount: 142,
      revenue: 1844.58,
      avgRating: 4.6,
      category: 'Appetizers',
    ),
    PopularItem(
      id: 'pi-3',
      name: 'Pasta Carbonara',
      orderCount: 128,
      revenue: 2430.72,
      avgRating: 4.7,
      category: 'Main Course',
    ),
    PopularItem(
      id: 'pi-4',
      name: 'Spring Rolls',
      orderCount: 115,
      revenue: 1033.85,
      avgRating: 4.5,
      category: 'Appetizers',
    ),
    PopularItem(
      id: 'pi-5',
      name: 'Chocolate Cake',
      orderCount: 98,
      revenue: 979.02,
      avgRating: 4.9,
      category: 'Desserts',
    ),
    PopularItem(
      id: 'pi-6',
      name: 'Caesar Salad',
      orderCount: 87,
      revenue: 956.13,
      avgRating: 4.4,
      category: 'Appetizers',
    ),
    PopularItem(
      id: 'pi-7',
      name: 'Fish Tacos',
      orderCount: 76,
      revenue: 1063.24,
      avgRating: 4.6,
      category: 'Main Course',
    ),
    PopularItem(
      id: 'pi-8',
      name: 'Tiramisu',
      orderCount: 65,
      revenue: 649.35,
      avgRating: 4.8,
      category: 'Desserts',
    ),
  ];
});

class PopularItemsScreen extends ConsumerWidget {
  const PopularItemsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(_popularItemsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Popular Items'),
      ),
      body: Column(
        children: [
          // Top 3 highlight
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
            child: Row(
              children: [
                Expanded(child: _TopItemCard(item: items[0], rank: 1)),
                const SizedBox(width: 8),
                Expanded(child: _TopItemCard(item: items[1], rank: 2)),
                const SizedBox(width: 8),
                Expanded(child: _TopItemCard(item: items[2], rank: 3)),
              ],
            ),
          ),
          const Divider(height: 1),
          // Full list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return _PopularItemCard(
                  item: item,
                  rank: index + 1,
                  maxOrderCount: items.first.orderCount,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TopItemCard extends StatelessWidget {
  final PopularItem item;
  final int rank;

  const _TopItemCard({required this.item, required this.rank});

  @override
  Widget build(BuildContext context) {
    final medalColor = rank == 1
        ? Colors.amber
        : rank == 2
            ? Colors.grey[400]
            : Colors.brown[300];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Icon(Icons.restaurant, size: 32, color: Colors.grey[300]),
                Positioned(
                  top: 0,
                  right: 0,
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: medalColor,
                    child: Text(
                      '$rank',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              '${item.orderCount} orders',
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.star, size: 14, color: Colors.amber),
                Text(
                  item.avgRating.toStringAsFixed(1),
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PopularItemCard extends StatelessWidget {
  final PopularItem item;
  final int rank;
  final int maxOrderCount;

  const _PopularItemCard({
    required this.item,
    required this.rank,
    required this.maxOrderCount,
  });

  @override
  Widget build(BuildContext context) {
    final progress = maxOrderCount > 0 ? item.orderCount / maxOrderCount : 0.0;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            SizedBox(
              width: 32,
              child: Text(
                '#$rank',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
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
                          item.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .primary
                              .withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          item.category,
                          style: TextStyle(
                            fontSize: 10,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.grey[200],
                      color: Theme.of(context).colorScheme.primary,
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '${item.orderCount} orders',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '\$${item.revenue.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.green[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                      Text(
                        item.avgRating.toStringAsFixed(1),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
