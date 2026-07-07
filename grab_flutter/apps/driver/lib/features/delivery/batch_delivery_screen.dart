import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class BatchDeliveryScreen extends StatefulWidget {
  const BatchDeliveryScreen({super.key});

  @override
  State<BatchDeliveryScreen> createState() => _BatchDeliveryScreenState();
}

class _BatchDeliveryScreenState extends State<BatchDeliveryScreen> {
  late List<_BatchDeliveryItem> _deliveries;

  @override
  void initState() {
    super.initState();
    _deliveries = [
      _BatchDeliveryItem(
        id: 'GRB-001',
        storeName: 'Nasi Lemak Sentral',
        storeAddress: '45 Jalan Alor, Bukit Bintang',
        customerName: 'John Tan',
        dropoffAddress: '88 Residence Tower A, KLCC',
        status: _DeliveryItemStatus.pickup,
        earnings: 12.50,
        itemCount: 3,
      ),
      _BatchDeliveryItem(
        id: 'GRB-002',
        storeName: 'Teh Tarik Station',
        storeAddress: '12 Jalan Sultan, KL',
        customerName: 'Lisa Wong',
        dropoffAddress: 'Mont Kiara Residence, Block B',
        status: _DeliveryItemStatus.pickup,
        earnings: 8.80,
        itemCount: 2,
      ),
      _BatchDeliveryItem(
        id: 'GRB-003',
        storeName: 'Roti Canai King',
        storeAddress: '78 Jalan Pudu, KL',
        customerName: 'Ahmad Ibrahim',
        dropoffAddress: 'Bangsar South, The Vertical',
        status: _DeliveryItemStatus.pickup,
        earnings: 10.20,
        itemCount: 4,
      ),
    ];
  }

  double get _totalEarnings =>
      _deliveries.fold(0, (sum, d) => sum + d.earnings);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Batch Deliveries'),
        actions: [
          TextButton.icon(
            onPressed: () => context.go('/'),
            icon: const Icon(Icons.home),
            label: const Text('Home'),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSummaryCard(),
          Expanded(
            child: ReorderableListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _deliveries.length,
              onReorder: _handleReorder,
              itemBuilder: (context, index) {
                return _buildDeliveryCard(index);
              },
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  void _handleReorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex--;
      final item = _deliveries.removeAt(oldIndex);
      _deliveries = [
        ..._deliveries.sublist(0, newIndex),
        item,
        ..._deliveries.sublist(newIndex),
      ];
    });
  }

  Widget _buildSummaryCard() {
    final completed =
        _deliveries.where((d) => d.status == _DeliveryItemStatus.delivered).length;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00B14F), Color(0xFF008C3E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildSummaryStat(
            label: 'Deliveries',
            value: '${_deliveries.length}',
            subtitle: '$completed done',
          ),
          Container(width: 1, height: 40, color: Colors.white24),
          _buildSummaryStat(
            label: 'Total Earnings',
            value: '\$${_totalEarnings.toStringAsFixed(2)}',
            subtitle: 'estimated',
          ),
          Container(width: 1, height: 40, color: Colors.white24),
          _buildSummaryStat(
            label: 'Stops',
            value: '${_deliveries.length * 2}',
            subtitle: 'pickup+dropoff',
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStat({
    required String label,
    required String value,
    required String subtitle,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          subtitle,
          style: const TextStyle(
            color: Colors.white60,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryCard(int index) {
    final delivery = _deliveries[index];
    final statusColor = switch (delivery.status) {
      _DeliveryItemStatus.pickup => Colors.orange,
      _DeliveryItemStatus.pickedUp => Colors.blue,
      _DeliveryItemStatus.delivering => Colors.purple,
      _DeliveryItemStatus.delivered => const Color(0xFF00B14F),
    };

    return Card(
      key: ValueKey(delivery.id),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha(30),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: statusColor,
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
                        delivery.storeName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        '${delivery.itemCount} items',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '\$${delivery.earnings.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF00B14F),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withAlpha(30),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        delivery.status.label,
                        style: TextStyle(
                          fontSize: 10,
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 4),
                const Icon(Icons.drag_handle, color: Colors.grey),
              ],
            ),
            const Divider(),
            _buildDeliveryRoute(delivery),
            const SizedBox(height: 8),
            _buildDeliveryActions(delivery, index),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryRoute(_BatchDeliveryItem delivery) {
    return Row(
      children: [
        Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.store, size: 14, color: Colors.orange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      delivery.storeAddress,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade400,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.location_on, size: 14, color: Colors.red),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      delivery.dropoffAddress,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade400,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryActions(_BatchDeliveryItem delivery, int index) {
    return switch (delivery.status) {
      _DeliveryItemStatus.pickup => SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _updateStatus(
              index,
              _DeliveryItemStatus.pickedUp,
            ),
            icon: const Icon(Icons.shopping_bag, size: 16),
            label: const Text('Mark Picked Up'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.orange,
              side: const BorderSide(color: Colors.orange),
            ),
          ),
        ),
      _DeliveryItemStatus.pickedUp => SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _updateStatus(
              index,
              _DeliveryItemStatus.delivering,
            ),
            icon: const Icon(Icons.delivery_dining, size: 16),
            label: const Text('Start Delivery'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.blue,
              side: const BorderSide(color: Colors.blue),
            ),
          ),
        ),
      _DeliveryItemStatus.delivering => Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  // TODO: Open camera for photo proof
                },
                icon: const Icon(Icons.camera_alt, size: 16),
                label: const Text('Photo'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.purple,
                  side: const BorderSide(color: Colors.purple),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _updateStatus(
                  index,
                  _DeliveryItemStatus.delivered,
                ),
                icon: const Icon(Icons.check, size: 16),
                label: const Text('Delivered'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00B14F),
                ),
              ),
            ),
          ],
        ),
      _DeliveryItemStatus.delivered => const SizedBox.shrink(),
    };
  }

  void _updateStatus(int index, _DeliveryItemStatus newStatus) {
    setState(() {
      final delivery = _deliveries[index];
      _deliveries = [
        ..._deliveries.sublist(0, index),
        delivery.copyWith(status: newStatus),
        ..._deliveries.sublist(index + 1),
      ];
    });
  }

  Widget _buildBottomBar() {
    final allDelivered =
        _deliveries.every((d) => d.status == _DeliveryItemStatus.delivered);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: allDelivered ? () => context.go('/') : null,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor:
                allDelivered ? const Color(0xFF00B14F) : Colors.grey.shade700,
          ),
          child: Text(
            allDelivered
                ? 'All Deliveries Complete!'
                : 'Complete all deliveries to continue',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

enum _DeliveryItemStatus {
  pickup('Pickup'),
  pickedUp('Picked Up'),
  delivering('Delivering'),
  delivered('Delivered');

  final String label;
  const _DeliveryItemStatus(this.label);
}

class _BatchDeliveryItem {
  final String id;
  final String storeName;
  final String storeAddress;
  final String customerName;
  final String dropoffAddress;
  final _DeliveryItemStatus status;
  final double earnings;
  final int itemCount;

  const _BatchDeliveryItem({
    required this.id,
    required this.storeName,
    required this.storeAddress,
    required this.customerName,
    required this.dropoffAddress,
    required this.status,
    required this.earnings,
    required this.itemCount,
  });

  _BatchDeliveryItem copyWith({
    _DeliveryItemStatus? status,
  }) {
    return _BatchDeliveryItem(
      id: id,
      storeName: storeName,
      storeAddress: storeAddress,
      customerName: customerName,
      dropoffAddress: dropoffAddress,
      status: status ?? this.status,
      earnings: earnings,
      itemCount: itemCount,
    );
  }
}
