import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _adminPrimary = Color(0xFF1A1A2E);
const _adminAccent = Color(0xFF0F3460);

class _OrderDetailData {
  final String id;
  final String orderId;
  final String service;
  final String status;
  final String customer;
  final String provider;
  final double amount;
  final double commission;
  final double discount;
  final DateTime createdAt;
  final List<_TimelineEntry> timeline;
  final String? disputeReason;

  const _OrderDetailData({
    required this.id,
    required this.orderId,
    required this.service,
    required this.status,
    required this.customer,
    required this.provider,
    required this.amount,
    required this.commission,
    required this.discount,
    required this.createdAt,
    required this.timeline,
    this.disputeReason,
  });
}

class _TimelineEntry {
  final String event;
  final String description;
  final DateTime timestamp;

  const _TimelineEntry({
    required this.event,
    required this.description,
    required this.timestamp,
  });
}

final _orderDetailProvider = Provider.family<_OrderDetailData, String>((ref, id) {
  return _OrderDetailData(
    id: id,
    orderId: '#10042',
    service: 'Food',
    status: 'disputed',
    customer: 'Alice Johnson',
    provider: 'Nasi Lemak House',
    amount: 32.50,
    commission: 3.25,
    discount: 5.00,
    createdAt: DateTime.now().subtract(const Duration(hours: 6)),
    timeline: [
      _TimelineEntry(event: 'Order Placed', description: 'Customer placed order via app', timestamp: DateTime.now().subtract(const Duration(hours: 6))),
      _TimelineEntry(event: 'Accepted', description: 'Merchant accepted the order', timestamp: DateTime.now().subtract(const Duration(hours: 5, minutes: 55))),
      _TimelineEntry(event: 'Preparing', description: 'Kitchen started preparation', timestamp: DateTime.now().subtract(const Duration(hours: 5, minutes: 40))),
      _TimelineEntry(event: 'Ready', description: 'Order ready for pickup', timestamp: DateTime.now().subtract(const Duration(hours: 5, minutes: 10))),
      _TimelineEntry(event: 'Picked Up', description: 'Driver picked up the order', timestamp: DateTime.now().subtract(const Duration(hours: 5))),
      _TimelineEntry(event: 'Delivered', description: 'Order delivered to customer', timestamp: DateTime.now().subtract(const Duration(hours: 4, minutes: 30))),
      _TimelineEntry(event: 'Dispute Filed', description: 'Customer reported missing items', timestamp: DateTime.now().subtract(const Duration(hours: 3))),
    ],
    disputeReason: 'Missing items: 2x Spring Rolls. Customer received partial order.',
  );
});

class AdminOrderDetailScreen extends ConsumerWidget {
  const AdminOrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(_orderDetailProvider(orderId));

    return Scaffold(
      appBar: AppBar(
        title: Text('Order ${order.orderId}'),
        actions: [
          OutlinedButton.icon(
            onPressed: () => _showRefundDialog(context),
            icon: const Icon(Icons.money_off, size: 16),
            label: const Text('Issue Refund'),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _OrderSummaryCard(order: order),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: _TimelineCard(order: order)),
                const SizedBox(width: 24),
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      _OrderInfoCard(order: order),
                      if (order.disputeReason != null) ...[
                        const SizedBox(height: 24),
                        _DisputeCard(order: order),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showRefundDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        final reasonController = TextEditingController();
        return AlertDialog(
          title: const Text('Issue Refund'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('This will refund the full order amount to the customer.'),
              const SizedBox(height: 16),
              TextField(
                controller: reasonController,
                decoration: const InputDecoration(labelText: 'Refund reason', border: OutlineInputBorder()),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Confirm Refund'),
            ),
          ],
        );
      },
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  const _OrderSummaryCard({required this.order});
  final _OrderDetailData order;

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (order.status) {
      'completed' => Colors.green,
      'disputed' => Colors.deepOrange,
      'cancelled' => Colors.red,
      'refunded' => Colors.red,
      _ => Colors.blue,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order ${order.orderId}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _TagChip(label: order.service, color: Colors.blue),
                    const SizedBox(width: 8),
                    _TagChip(label: order.status, color: statusColor),
                  ],
                ),
              ],
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${order.amount.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                if (order.discount > 0)
                  Text(
                    'Discount: -\$${order.discount.toStringAsFixed(2)}',
                    style: TextStyle(color: Colors.green[600], fontSize: 13),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w500, fontSize: 12)),
    );
  }
}

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({required this.order});
  final _OrderDetailData order;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Order Timeline', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...order.timeline.asMap().entries.map((entry) {
              final isLast = entry.key == order.timeline.length - 1;
              final e = entry.value;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isLast ? Colors.red : _adminAccent,
                        ),
                      ),
                      if (!isLast)
                        Container(width: 2, height: 40, color: Colors.grey[300]),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.event, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          Text(e.description, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                          Text(
                            '${e.timestamp.hour}:${e.timestamp.minute.toString().padLeft(2, '0')}',
                            style: TextStyle(color: Colors.grey[400], fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _OrderInfoCard extends StatelessWidget {
  const _OrderInfoCard({required this.order});
  final _OrderDetailData order;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Order Details', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _DetailRow(label: 'Customer', value: order.customer),
            _DetailRow(label: 'Provider', value: order.provider),
            _DetailRow(label: 'Service', value: order.service),
            _DetailRow(label: 'Amount', value: '\$${order.amount.toStringAsFixed(2)}'),
            _DetailRow(label: 'Commission', value: '\$${order.commission.toStringAsFixed(2)}'),
            _DetailRow(label: 'Discount', value: '-\$${order.discount.toStringAsFixed(2)}'),
            _DetailRow(label: 'Created', value: '${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year} ${order.createdAt.hour}:${order.createdAt.minute.toString().padLeft(2, '0')}'),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 100, child: Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 13))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
        ],
      ),
    );
  }
}

class _DisputeCard extends StatelessWidget {
  const _DisputeCard({required this.order});
  final _OrderDetailData order;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.report_problem, color: Colors.red, size: 20),
                const SizedBox(width: 8),
                Text('Dispute', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.red[800])),
              ],
            ),
            const SizedBox(height: 12),
            Text(order.disputeReason ?? '', style: TextStyle(color: Colors.red[900], fontSize: 13)),
            const SizedBox(height: 16),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  child: const Text('Resolve in Favor of Customer'),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () {},
                  child: const Text('Resolve in Favor of Provider'),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () {},
                  child: const Text('Escalate'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
