import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum OrderStatus { newOrder, preparing, ready, delivering, completed, cancelled }

class Order {
  final String id;
  final String orderNumber;
  final String customerName;
  final List<OrderItem> items;
  final double total;
  final OrderStatus status;
  final DateTime createdAt;
  final String? specialInstructions;
  final String? deliveryAddress;
  final String? customerPhone;

  const Order({
    required this.id,
    required this.orderNumber,
    required this.customerName,
    required this.items,
    required this.total,
    required this.status,
    required this.createdAt,
    this.specialInstructions,
    this.deliveryAddress,
    this.customerPhone,
  });

  Order copyWith({
    String? id,
    String? orderNumber,
    String? customerName,
    List<OrderItem>? items,
    double? total,
    OrderStatus? status,
    DateTime? createdAt,
    String? specialInstructions,
    String? deliveryAddress,
    String? customerPhone,
  }) {
    return Order(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      customerName: customerName ?? this.customerName,
      items: items ?? this.items,
      total: total ?? this.total,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      customerPhone: customerPhone ?? this.customerPhone,
    );
  }
}

class OrderItem {
  final String name;
  final int quantity;
  final double price;
  final String? notes;

  const OrderItem({
    required this.name,
    required this.quantity,
    required this.price,
    this.notes,
  });
}

final _selectedTabProvider = StateProvider<int>((ref) => 0);

final _ordersProvider = StateProvider<List<Order>>((ref) {
  final now = DateTime.now();
  return [
    Order(
      id: 'o-1',
      orderNumber: '#1001',
      customerName: 'Alice Johnson',
      items: const [
        OrderItem(name: 'Spring Rolls', quantity: 2, price: 8.99),
        OrderItem(name: 'Grilled Salmon', quantity: 1, price: 24.99, notes: 'No onion'),
      ],
      total: 42.97,
      status: OrderStatus.newOrder,
      createdAt: now.subtract(const Duration(minutes: 3)),
      specialInstructions: 'Please add extra napkins',
      deliveryAddress: '123 Main St, Apt 4B',
      customerPhone: '+1 555-0101',
    ),
    Order(
      id: 'o-2',
      orderNumber: '#1002',
      customerName: 'Bob Williams',
      items: const [
        OrderItem(name: 'Pasta Carbonara', quantity: 1, price: 18.99),
        OrderItem(name: 'Chocolate Cake', quantity: 2, price: 9.99),
      ],
      total: 38.97,
      status: OrderStatus.newOrder,
      createdAt: now.subtract(const Duration(minutes: 1)),
      deliveryAddress: '456 Oak Ave',
      customerPhone: '+1 555-0102',
    ),
    Order(
      id: 'o-3',
      orderNumber: '#1003',
      customerName: 'Carol Davis',
      items: const [
        OrderItem(name: 'Chicken Wings', quantity: 3, price: 12.99),
      ],
      total: 38.97,
      status: OrderStatus.preparing,
      createdAt: now.subtract(const Duration(minutes: 15)),
      deliveryAddress: '789 Pine Rd',
      customerPhone: '+1 555-0103',
    ),
    Order(
      id: 'o-4',
      orderNumber: '#1004',
      customerName: 'David Lee',
      items: const [
        OrderItem(name: 'Grilled Salmon', quantity: 2, price: 24.99),
        OrderItem(name: 'Spring Rolls', quantity: 1, price: 8.99),
      ],
      total: 58.97,
      status: OrderStatus.ready,
      createdAt: now.subtract(const Duration(minutes: 25)),
      deliveryAddress: '321 Elm St',
    ),
    Order(
      id: 'o-5',
      orderNumber: '#1005',
      customerName: 'Eva Martinez',
      items: const [
        OrderItem(name: 'Pasta Carbonara', quantity: 2, price: 18.99),
      ],
      total: 37.98,
      status: OrderStatus.completed,
      createdAt: now.subtract(const Duration(hours: 2)),
      deliveryAddress: '654 Maple Dr',
    ),
    Order(
      id: 'o-6',
      orderNumber: '#1006',
      customerName: 'Frank Brown',
      items: const [
        OrderItem(name: 'Chicken Wings', quantity: 1, price: 12.99),
      ],
      total: 12.99,
      status: OrderStatus.cancelled,
      createdAt: now.subtract(const Duration(hours: 3)),
    ),
  ];
});

class OrderListScreen extends ConsumerStatefulWidget {
  const OrderListScreen({super.key});

  @override
  ConsumerState<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends ConsumerState<OrderListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(_ordersProvider);

    final newOrders =
        orders.where((o) => o.status == OrderStatus.newOrder).toList();
    final activeOrders = orders
        .where((o) =>
            o.status == OrderStatus.preparing ||
            o.status == OrderStatus.ready ||
            o.status == OrderStatus.delivering)
        .toList();
    final completedOrders =
        orders.where((o) => o.status == OrderStatus.completed).toList();
    final cancelledOrders =
        orders.where((o) => o.status == OrderStatus.cancelled).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'New (${newOrders.length})'),
            Tab(text: 'Active (${activeOrders.length})'),
            Tab(text: 'Completed (${completedOrders.length})'),
            Tab(text: 'Cancelled (${cancelledOrders.length})'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => context.push('/orders/history'),
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _OrderTabView(
            orders: newOrders,
            emptyMessage: 'No new orders',
            onAccept: (orderId) =>
                _updateOrderStatus(orderId, OrderStatus.preparing),
            onReject: (orderId) =>
                _updateOrderStatus(orderId, OrderStatus.cancelled),
          ),
          _OrderTabView(
            orders: activeOrders,
            emptyMessage: 'No active orders',
            onMarkReady: (orderId) =>
                _updateOrderStatus(orderId, OrderStatus.ready),
            onMarkDelivering: (orderId) =>
                _updateOrderStatus(orderId, OrderStatus.delivering),
            onMarkCompleted: (orderId) =>
                _updateOrderStatus(orderId, OrderStatus.completed),
          ),
          _OrderTabView(
            orders: completedOrders,
            emptyMessage: 'No completed orders',
          ),
          _OrderTabView(
            orders: cancelledOrders,
            emptyMessage: 'No cancelled orders',
          ),
        ],
      ),
    );
  }

  void _updateOrderStatus(String orderId, OrderStatus newStatus) {
    final orders = ref.read(_ordersProvider);
    ref.read(_ordersProvider.notifier).state = orders.map((o) {
      if (o.id != orderId) return o;
      return o.copyWith(status: newStatus);
    }).toList();
  }
}

class _OrderTabView extends StatelessWidget {
  final List<Order> orders;
  final String emptyMessage;
  final ValueChanged<String>? onAccept;
  final ValueChanged<String>? onReject;
  final ValueChanged<String>? onMarkReady;
  final ValueChanged<String>? onMarkDelivering;
  final ValueChanged<String>? onMarkCompleted;

  const _OrderTabView({
    required this.orders,
    required this.emptyMessage,
    this.onAccept,
    this.onReject,
    this.onMarkReady,
    this.onMarkDelivering,
    this.onMarkCompleted,
  });

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(emptyMessage, style: TextStyle(color: Colors.grey[500])),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return _OrderCard(
          order: order,
          onTap: () => context.push('/orders/${order.id}'),
          onAccept: onAccept != null ? () => onAccept!(order.id) : null,
          onReject: onReject != null ? () => onReject!(order.id) : null,
          onMarkReady:
              onMarkReady != null ? () => onMarkReady!(order.id) : null,
          onMarkDelivering:
              onMarkDelivering != null
                  ? () => onMarkDelivering!(order.id)
                  : null,
          onMarkCompleted:
              onMarkCompleted != null
                  ? () => onMarkCompleted!(order.id)
                  : null,
        );
      },
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback? onTap;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onMarkReady;
  final VoidCallback? onMarkDelivering;
  final VoidCallback? onMarkCompleted;

  const _OrderCard({
    required this.order,
    this.onTap,
    this.onAccept,
    this.onReject,
    this.onMarkReady,
    this.onMarkDelivering,
    this.onMarkCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final isNew = order.status == OrderStatus.newOrder;
    final minutesAgo =
        DateTime.now().difference(order.createdAt).inMinutes;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: isNew ? Colors.orange[50] : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.orderNumber,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(order.customerName),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '\$${order.total.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${minutesAgo}m ago',
                        style: TextStyle(
                          fontSize: 12,
                          color: isNew && minutesAgo < 5
                              ? Colors.red
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                order.items.map((i) => '${i.quantity}x ${i.name}').join(', '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
              if (order.specialInstructions != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.amber[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.note,
                          size: 16, color: Colors.amber[800]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          order.specialInstructions!,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.amber[900],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_hasActions) ...[
                const SizedBox(height: 12),
                _buildActionButtons(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  bool get _hasActions =>
      onAccept != null ||
      onReject != null ||
      onMarkReady != null ||
      onMarkDelivering != null ||
      onMarkCompleted != null;

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        if (onReject != null)
          Expanded(
            child: OutlinedButton(
              onPressed: onReject,
              style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Reject'),
            ),
          ),
        if (onReject != null && onAccept != null) const SizedBox(width: 8),
        if (onAccept != null)
          Expanded(
            child: ElevatedButton(
              onPressed: onAccept,
              child: const Text('Accept'),
            ),
          ),
        if (onMarkReady != null)
          Expanded(
            child: ElevatedButton(
              onPressed: onMarkReady,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child: const Text('Mark Ready'),
            ),
          ),
        if (onMarkDelivering != null) ...[
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton(
              onPressed: onMarkDelivering,
              style:
                  ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: const Text('Delivering'),
            ),
          ),
        ],
        if (onMarkCompleted != null) ...[
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton(
              onPressed: onMarkCompleted,
              style:
                  ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('Complete'),
            ),
          ),
        ],
      ],
    );
  }
}
