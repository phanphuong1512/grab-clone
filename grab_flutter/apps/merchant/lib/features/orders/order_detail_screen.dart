import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

// Reuse models from order_list_screen
enum OrderStatus { newOrder, preparing, ready, delivering, completed, cancelled }

class OrderDetail {
  final String id;
  final String orderNumber;
  final String customerName;
  final String customerPhone;
  final String deliveryAddress;
  final List<OrderDetailItem> items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final OrderStatus status;
  final DateTime createdAt;
  final String? specialInstructions;

  const OrderDetail({
    required this.id,
    required this.orderNumber,
    required this.customerName,
    required this.customerPhone,
    required this.deliveryAddress,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.status,
    required this.createdAt,
    this.specialInstructions,
  });
}

class OrderDetailItem {
  final String name;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String? notes;
  final List<String> variants;

  const OrderDetailItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.notes,
    this.variants = const [],
  });
}

// Mock provider for a single order
final _orderDetailProvider = Provider.family<OrderDetail?, String>((ref, orderId) {
  final now = DateTime.now();
  if (orderId == 'o-1' || orderId.isEmpty) {
    return OrderDetail(
      id: 'o-1',
      orderNumber: '#1001',
      customerName: 'Alice Johnson',
      customerPhone: '+1 555-0101',
      deliveryAddress: '123 Main St, Apt 4B, New York, NY 10001',
      items: const [
        OrderDetailItem(
          name: 'Spring Rolls',
          quantity: 2,
          unitPrice: 8.99,
          totalPrice: 17.98,
        ),
        OrderDetailItem(
          name: 'Grilled Salmon',
          quantity: 1,
          unitPrice: 24.99,
          totalPrice: 24.99,
          notes: 'No onion please',
          variants: ['Medium (Base)'],
        ),
      ],
      subtotal: 42.97,
      deliveryFee: 3.99,
      total: 46.96,
      status: OrderStatus.newOrder,
      createdAt: now.subtract(const Duration(minutes: 5)),
      specialInstructions: 'Please add extra napkins and utensils',
    );
  }
  return null;
});

final _currentStatusProvider =
    StateProvider.family<OrderStatus, String>((ref, orderId) {
  return OrderStatus.newOrder;
});

class OrderDetailScreen extends ConsumerWidget {
  final String orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(_orderDetailProvider(orderId));

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order Details')),
        body: const Center(child: Text('Order not found')),
      );
    }

    final currentStatus = ref.watch(_currentStatusProvider(orderId));

    return Scaffold(
      appBar: AppBar(
        title: Text('Order ${order.orderNumber}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: () {
              // TODO: Print order ticket
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Print ticket coming soon')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _OrderStatusCard(status: currentStatus),
            const SizedBox(height: 16),
            _CustomerInfoCard(
              name: order.customerName,
              phone: order.customerPhone,
              address: order.deliveryAddress,
            ),
            const SizedBox(height: 16),
            _ItemsCard(items: order.items),
            const SizedBox(height: 16),
            if (order.specialInstructions != null)
              _SpecialInstructionsCard(
                instructions: order.specialInstructions!,
              ),
            if (order.specialInstructions != null)
              const SizedBox(height: 16),
            _OrderSummaryCard(
              subtotal: order.subtotal,
              deliveryFee: order.deliveryFee,
              total: order.total,
            ),
            const SizedBox(height: 24),
            _ActionButtons(
              status: currentStatus,
              onAccept: () => _updateStatus(
                context,
                ref,
                orderId,
                OrderStatus.preparing,
              ),
              onReject: () => _showRejectDialog(context, ref, orderId),
              onMarkReady: () => _updateStatus(
                context,
                ref,
                orderId,
                OrderStatus.ready,
              ),
              onMarkDelivering: () => _updateStatus(
                context,
                ref,
                orderId,
                OrderStatus.delivering,
              ),
              onMarkCompleted: () => _updateStatus(
                context,
                ref,
                orderId,
                OrderStatus.completed,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _updateStatus(
    BuildContext context,
    WidgetRef ref,
    String orderId,
    OrderStatus newStatus,
  ) {
    ref.read(_currentStatusProvider(orderId).notifier).state = newStatus;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Order status updated to ${newStatus.name}')),
    );
  }

  void _showRejectDialog(
    BuildContext context,
    WidgetRef ref,
    String orderId,
  ) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Order'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Please provide a reason for rejection:'),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Reason for rejection...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              _updateStatus(context, ref, orderId, OrderStatus.cancelled);
            },
            child: const Text('Reject Order'),
          ),
        ],
      ),
    );
  }
}

class _OrderStatusCard extends StatelessWidget {
  final OrderStatus status;

  const _OrderStatusCard({required this.status});

  @override
  Widget build(BuildContext context) {
    final (color, label, icon) = switch (status) {
      OrderStatus.newOrder => (Colors.orange, 'New Order', Icons.new_releases),
      OrderStatus.preparing => (Colors.blue, 'Preparing', Icons.restaurant),
      OrderStatus.ready => (Colors.green, 'Ready for Pickup', Icons.check_circle),
      OrderStatus.delivering => (Colors.purple, 'Out for Delivery', Icons.delivery_dining),
      OrderStatus.completed => (Colors.grey, 'Completed', Icons.done_all),
      OrderStatus.cancelled => (Colors.red, 'Cancelled', Icons.cancel),
    };

    return Card(
      color: color.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomerInfoCard extends StatelessWidget {
  final String name;
  final String phone;
  final String address;

  const _CustomerInfoCard({
    required this.name,
    required this.phone,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Customer Info',
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Divider(),
            _InfoTile(icon: Icons.person, label: 'Name', value: name),
            _InfoTile(icon: Icons.phone, label: 'Phone', value: phone),
            _InfoTile(icon: Icons.location_on, label: 'Address', value: address),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(fontSize: 11, color: Colors.grey)),
                Text(value),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemsCard extends StatelessWidget {
  final List<OrderDetailItem> items;

  const _ItemsCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Items (${items.length})',
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Divider(),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Center(
                        child: Text(
                          '${item.quantity}x',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          if (item.variants.isNotEmpty)
                            Text(
                              item.variants.join(', '),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          if (item.notes != null)
                            Text(
                              'Note: ${item.notes}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange[700],
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Text(
                      '\$${item.totalPrice.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpecialInstructionsCard extends StatelessWidget {
  final String instructions;

  const _SpecialInstructionsCard({required this.instructions});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.amber[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.note_alt, color: Colors.amber[800], size: 20),
                const SizedBox(width: 8),
                Text(
                  'Special Instructions',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.amber[900],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(instructions),
          ],
        ),
      ),
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  final double subtotal;
  final double deliveryFee;
  final double total;

  const _OrderSummaryCard({
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _SummaryRow(label: 'Subtotal', value: subtotal),
            _SummaryRow(label: 'Delivery Fee', value: deliveryFee),
            const Divider(),
            _SummaryRow(label: 'Total', value: total, isBold: true),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final double value;
  final bool isBold;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = isBold
        ? const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
        : null;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text('\$${value.toStringAsFixed(2)}', style: style),
        ],
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final OrderStatus status;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onMarkReady;
  final VoidCallback? onMarkDelivering;
  final VoidCallback? onMarkCompleted;

  const _ActionButtons({
    required this.status,
    this.onAccept,
    this.onReject,
    this.onMarkReady,
    this.onMarkDelivering,
    this.onMarkCompleted,
  });

  @override
  Widget build(BuildContext context) {
    if (status == OrderStatus.completed || status == OrderStatus.cancelled) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        if (status == OrderStatus.newOrder)
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onReject,
                  style:
                      OutlinedButton.styleFrom(foregroundColor: Colors.red),
                  child: const Text('Reject Order'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: onAccept,
                  child: const Text('Accept Order'),
                ),
              ),
            ],
          ),
        if (status == OrderStatus.preparing)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onMarkReady,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child: const Text('Mark as Ready'),
            ),
          ),
        if (status == OrderStatus.ready)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onMarkDelivering,
              style:
                  ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: const Text('Mark as Delivering'),
            ),
          ),
        if (status == OrderStatus.delivering)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onMarkCompleted,
              style:
                  ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('Mark as Completed'),
            ),
          ),
      ],
    );
  }
}
