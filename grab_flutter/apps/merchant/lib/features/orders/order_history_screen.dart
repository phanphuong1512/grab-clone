import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

enum OrderStatus { completed, cancelled }

class HistoricalOrder {
  final String id;
  final String orderNumber;
  final String customerName;
  final double total;
  final OrderStatus status;
  final DateTime completedAt;
  final int itemCount;

  const HistoricalOrder({
    required this.id,
    required this.orderNumber,
    required this.customerName,
    required this.total,
    required this.status,
    required this.completedAt,
    required this.itemCount,
  });
}

final _searchQueryProvider = StateProvider<String>((ref) => '');
final _statusFilterProvider = StateProvider<OrderStatus?>((ref) => null);

final _historyProvider = Provider<List<HistoricalOrder>>((ref) {
  final now = DateTime.now();
  return [
    HistoricalOrder(
      id: 'h-1',
      orderNumber: '#0985',
      customerName: 'Alice Johnson',
      total: 42.97,
      status: OrderStatus.completed,
      completedAt: now.subtract(const Duration(hours: 1)),
      itemCount: 3,
    ),
    HistoricalOrder(
      id: 'h-2',
      orderNumber: '#0984',
      customerName: 'Bob Williams',
      total: 28.99,
      status: OrderStatus.completed,
      completedAt: now.subtract(const Duration(hours: 3)),
      itemCount: 2,
    ),
    HistoricalOrder(
      id: 'h-3',
      orderNumber: '#0983',
      customerName: 'Carol Davis',
      total: 55.96,
      status: OrderStatus.cancelled,
      completedAt: now.subtract(const Duration(hours: 4)),
      itemCount: 4,
    ),
    HistoricalOrder(
      id: 'h-4',
      orderNumber: '#0982',
      customerName: 'David Lee',
      total: 33.98,
      status: OrderStatus.completed,
      completedAt: now.subtract(const Duration(hours: 5)),
      itemCount: 2,
    ),
    HistoricalOrder(
      id: 'h-5',
      orderNumber: '#0981',
      customerName: 'Eva Martinez',
      total: 67.95,
      status: OrderStatus.completed,
      completedAt: now.subtract(const Duration(days: 1)),
      itemCount: 5,
    ),
    HistoricalOrder(
      id: 'h-6',
      orderNumber: '#0980',
      customerName: 'Frank Brown',
      total: 12.99,
      status: OrderStatus.cancelled,
      completedAt: now.subtract(const Duration(days: 1, hours: 2)),
      itemCount: 1,
    ),
    HistoricalOrder(
      id: 'h-7',
      orderNumber: '#0979',
      customerName: 'Grace Kim',
      total: 89.94,
      status: OrderStatus.completed,
      completedAt: now.subtract(const Duration(days: 2)),
      itemCount: 6,
    ),
  ];
});

final _filteredHistoryProvider = Provider<List<HistoricalOrder>>((ref) {
  final history = ref.watch(_historyProvider);
  final query = ref.watch(_searchQueryProvider).toLowerCase();
  final statusFilter = ref.watch(_statusFilterProvider);

  return history.where((order) {
    final matchesQuery = query.isEmpty ||
        order.customerName.toLowerCase().contains(query) ||
        order.orderNumber.toLowerCase().contains(query);

    final matchesStatus =
        statusFilter == null || order.status == statusFilter;

    return matchesQuery && matchesStatus;
  }).toList();
});

class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredOrders = ref.watch(_filteredHistoryProvider);
    final statusFilter = ref.watch(_statusFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order History'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (v) =>
                  ref.read(_searchQueryProvider.notifier).state = v,
              decoration: InputDecoration(
                hintText: 'Search by name or order number...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () =>
                      ref.read(_searchQueryProvider.notifier).state = '',
                ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: statusFilter == null,
                  onSelected: (_) =>
                      ref.read(_statusFilterProvider.notifier).state = null,
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Completed'),
                  selected: statusFilter == OrderStatus.completed,
                  onSelected: (_) => ref
                      .read(_statusFilterProvider.notifier)
                      .state = OrderStatus.completed,
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Cancelled'),
                  selected: statusFilter == OrderStatus.cancelled,
                  onSelected: (_) => ref
                      .read(_statusFilterProvider.notifier)
                      .state = OrderStatus.cancelled,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filteredOrders.isEmpty
                ? const Center(child: Text('No orders found'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredOrders.length,
                    itemBuilder: (context, index) {
                      final order = filteredOrders[index];
                      return _HistoryOrderCard(
                        order: order,
                        onTap: () => context.push('/orders/${order.id}'),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _HistoryOrderCard extends StatelessWidget {
  final HistoricalOrder order;
  final VoidCallback onTap;

  const _HistoryOrderCard({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isCancelled = order.status == OrderStatus.cancelled;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: isCancelled ? Colors.red[100] : Colors.green[100],
          child: Icon(
            isCancelled ? Icons.cancel : Icons.check,
            color: isCancelled ? Colors.red : Colors.green,
          ),
        ),
        title: Text('${order.orderNumber} - ${order.customerName}'),
        subtitle: Text(
          '${order.itemCount} items | ${DateFormat('MMM d, h:mm a').format(order.completedAt)}',
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '\$${order.total.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              isCancelled ? 'Cancelled' : 'Completed',
              style: TextStyle(
                fontSize: 11,
                color: isCancelled ? Colors.red : Colors.green,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
