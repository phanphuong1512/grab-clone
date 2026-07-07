import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:data_table_2/data_table_2.dart';

const _adminPrimary = Color(0xFF1A1A2E);

enum ServiceType { ride, food, express, mart, hotel }
enum OrderStatus { pending, inProgress, completed, cancelled, refunded, disputed }

class _OrderRecord {
  final String id;
  final String orderId;
  final ServiceType service;
  final OrderStatus status;
  final String customer;
  final String provider;
  final double amount;
  final DateTime createdAt;

  const _OrderRecord({
    required this.id,
    required this.orderId,
    required this.service,
    required this.status,
    required this.customer,
    required this.provider,
    required this.amount,
    required this.createdAt,
  });
}

final _serviceFilterProvider = StateProvider<ServiceType?>((ref) => null);
final _statusFilterProvider = StateProvider<OrderStatus?>((ref) => null);
final _searchProvider = StateProvider<String>((ref) => '');
final _pageProvider = StateProvider<int>((ref) => 0);

final _ordersProvider = Provider<List<_OrderRecord>>((ref) {
  final customers = ['Alice J.', 'Bob W.', 'Carol D.', 'David L.', 'Eva M.', 'Frank B.', 'Grace K.', 'Henry T.'];
  final providers = ['Driver A', 'Nasi Lemak House', 'Express Co.', 'GrabMart', 'Hotel Majestic'];
  final services = ServiceType.values;
  final statuses = OrderStatus.values;

  return List.generate(80, (i) {
    final svc = services[i % services.length];
    return _OrderRecord(
      id: 'ord-${i + 1}',
      orderId: '#${(10000 + i).toString()}',
      service: svc,
      status: statuses[i % statuses.length],
      customer: customers[i % customers.length],
      provider: providers[i % providers.length],
      amount: 5.0 + (i * 7.3) % 150,
      createdAt: DateTime.now().subtract(Duration(hours: i)),
    );
  });
});

final _filteredOrdersProvider = Provider<List<_OrderRecord>>((ref) {
  final orders = ref.watch(_ordersProvider);
  final svc = ref.watch(_serviceFilterProvider);
  final status = ref.watch(_statusFilterProvider);
  final query = ref.watch(_searchProvider).toLowerCase();

  return orders.where((o) {
    if (query.isNotEmpty && !o.orderId.toLowerCase().contains(query) && !o.customer.toLowerCase().contains(query)) return false;
    if (svc != null && o.service != svc) return false;
    if (status != null && o.status != status) return false;
    return true;
  }).toList();
});

class AdminOrderListScreen extends ConsumerWidget {
  const AdminOrderListScreen({super.key});

  static const _rowsPerPage = 20;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = ref.watch(_filteredOrdersProvider);
    final currentPage = ref.watch(_pageProvider);
    final totalPages = (filtered.length / _rowsPerPage).ceil();
    final pageData = filtered.skip(currentPage * _rowsPerPage).take(_rowsPerPage).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Orders'), automaticallyImplyLeading: false),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search by order ID or customer...',
                      prefixIcon: Icon(Icons.search),
                      isDense: true,
                    ),
                    onChanged: (v) {
                      ref.read(_searchProvider.notifier).state = v;
                      ref.read(_pageProvider.notifier).state = 0;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 150,
                  child: DropdownButtonFormField<ServiceType?>(
                    value: ref.watch(_serviceFilterProvider),
                    decoration: const InputDecoration(labelText: 'Service', isDense: true),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All Services')),
                      ...ServiceType.values.map((s) => DropdownMenuItem(value: s, child: Text(s.name))),
                    ],
                    onChanged: (v) {
                      ref.read(_serviceFilterProvider.notifier).state = v;
                      ref.read(_pageProvider.notifier).state = 0;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 150,
                  child: DropdownButtonFormField<OrderStatus?>(
                    value: ref.watch(_statusFilterProvider),
                    decoration: const InputDecoration(labelText: 'Status', isDense: true),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All Statuses')),
                      ...OrderStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(s.name))),
                    ],
                    onChanged: (v) {
                      ref.read(_statusFilterProvider.notifier).state = v;
                      ref.read(_pageProvider.notifier).state = 0;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: DataTable2(
                  columnSpacing: 16,
                  horizontalMargin: 16,
                  minWidth: 1000,
                  headingRowHeight: 48,
                  dataRowHeight: 52,
                  columns: const [
                    DataColumn2(label: Text('Order ID'), size: ColumnSize.S),
                    DataColumn(label: Text('Service')),
                    DataColumn(label: Text('Status')),
                    DataColumn2(label: Text('Customer'), size: ColumnSize.L),
                    DataColumn2(label: Text('Provider'), size: ColumnSize.L),
                    DataColumn(label: Text('Amount'), numeric: true),
                    DataColumn(label: Text('Date')),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: pageData.map((o) {
                    return DataRow2(
                      onTap: () => context.push('/orders/${o.id}'),
                      cells: [
                        DataCell(Text(o.orderId, style: const TextStyle(fontWeight: FontWeight.w600))),
                        DataCell(_ServiceChip(service: o.service)),
                        DataCell(_OrderStatusChip(status: o.status)),
                        DataCell(Text(o.customer)),
                        DataCell(Text(o.provider, style: const TextStyle(fontSize: 12))),
                        DataCell(Text('\$${o.amount.toStringAsFixed(2)}')),
                        DataCell(Text(
                          '${o.createdAt.day}/${o.createdAt.month} ${o.createdAt.hour}:${o.createdAt.minute.toString().padLeft(2, '0')}',
                          style: const TextStyle(fontSize: 12),
                        )),
                        DataCell(IconButton(
                          icon: const Icon(Icons.visibility, size: 18),
                          onPressed: () => context.push('/orders/${o.id}'),
                        )),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${filtered.length} orders', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: currentPage > 0
                            ? () => ref.read(_pageProvider.notifier).state = currentPage - 1
                            : null,
                      ),
                      Text('Page ${currentPage + 1} of ${totalPages.clamp(1, 999)}'),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: currentPage < totalPages - 1
                            ? () => ref.read(_pageProvider.notifier).state = currentPage + 1
                            : null,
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

class _ServiceChip extends StatelessWidget {
  const _ServiceChip({required this.service});
  final ServiceType service;

  @override
  Widget build(BuildContext context) {
    final color = switch (service) {
      ServiceType.ride => Colors.green,
      ServiceType.food => Colors.orange,
      ServiceType.express => Colors.blue,
      ServiceType.mart => Colors.purple,
      ServiceType.hotel => Colors.indigo,
    };
    return Chip(
      label: Text(service.name, style: const TextStyle(fontSize: 11)),
      backgroundColor: color.withOpacity(0.1),
      side: BorderSide(color: color.withOpacity(0.3)),
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

class _OrderStatusChip extends StatelessWidget {
  const _OrderStatusChip({required this.status});
  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      OrderStatus.pending => Colors.orange,
      OrderStatus.inProgress => Colors.blue,
      OrderStatus.completed => Colors.green,
      OrderStatus.cancelled => Colors.grey,
      OrderStatus.refunded => Colors.red,
      OrderStatus.disputed => Colors.deepOrange,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(status.name, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w500)),
    );
  }
}
