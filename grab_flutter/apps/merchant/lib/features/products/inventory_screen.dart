import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class InventoryItem {
  final String id;
  final String name;
  final String sku;
  final int stock;
  final bool isOutOfStock;

  const InventoryItem({
    required this.id,
    required this.name,
    required this.sku,
    required this.stock,
    this.isOutOfStock = false,
  });

  InventoryItem copyWith({
    String? id,
    String? name,
    String? sku,
    int? stock,
    bool? isOutOfStock,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      stock: stock ?? this.stock,
      isOutOfStock: isOutOfStock ?? this.isOutOfStock,
    );
  }
}

final _inventoryProvider =
    StateProvider<List<InventoryItem>>((ref) => [
          const InventoryItem(id: 'i-1', name: 'Organic Coffee Beans', sku: 'BEV-001', stock: 45),
          const InventoryItem(id: 'i-2', name: 'Green Tea', sku: 'BEV-002', stock: 8),
          const InventoryItem(id: 'i-3', name: 'Protein Bar', sku: 'SNK-001', stock: 120),
          const InventoryItem(id: 'i-4', name: 'Trail Mix', sku: 'SNK-002', stock: 0, isOutOfStock: true),
          const InventoryItem(id: 'i-5', name: 'Vitamin C', sku: 'HLT-001', stock: 30),
        ]);

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(_inventoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory Management'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final item = items[index];
          return _InventoryItemCard(
            item: item,
            onIncrement: () => _updateStock(ref, index, item.stock + 1),
            onDecrement: () => _updateStock(ref, index, item.stock - 1),
            onToggleOutOfStock: () => _toggleOutOfStock(ref, index),
          );
        },
      ),
    );
  }

  void _updateStock(WidgetRef ref, int index, int newStock) {
    if (newStock < 0) return;

    final items = ref.read(_inventoryProvider);
    final updated = List<InventoryItem>.from(items);
    updated[index] = updated[index].copyWith(
      stock: newStock,
      isOutOfStock: newStock == 0 ? true : updated[index].isOutOfStock,
    );
    ref.read(_inventoryProvider.notifier).state = updated;
  }

  void _toggleOutOfStock(WidgetRef ref, int index) {
    final items = ref.read(_inventoryProvider);
    final updated = List<InventoryItem>.from(items);
    final newOutOfStock = !updated[index].isOutOfStock;
    updated[index] = updated[index].copyWith(
      isOutOfStock: newOutOfStock,
      stock: newOutOfStock ? 0 : updated[index].stock,
    );
    ref.read(_inventoryProvider.notifier).state = updated;
  }
}

class _InventoryItemCard extends StatelessWidget {
  final InventoryItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onToggleOutOfStock;

  const _InventoryItemCard({
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onToggleOutOfStock,
  });

  @override
  Widget build(BuildContext context) {
    final isLowStock = !item.isOutOfStock && item.stock < 10;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'SKU: ${item.sku}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  if (item.isOutOfStock)
                    const _StatusChip(
                      label: 'Out of Stock',
                      color: Colors.red,
                    )
                  else if (isLowStock)
                    const _StatusChip(
                      label: 'Low Stock',
                      color: Colors.orange,
                    )
                  else
                    const _StatusChip(
                      label: 'In Stock',
                      color: Colors.green,
                    ),
                ],
              ),
            ),
            Column(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: item.isOutOfStock ? null : onDecrement,
                      color: Colors.red,
                    ),
                    SizedBox(
                      width: 48,
                      child: Text(
                        '${item.stock}',
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: onIncrement,
                      color: Colors.green,
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Out of Stock', style: TextStyle(fontSize: 11)),
                    Switch(
                      value: item.isOutOfStock,
                      onChanged: (_) => onToggleOutOfStock(),
                      activeColor: Colors.red,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
