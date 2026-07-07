import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _adminPrimary = Color(0xFF1A1A2E);
const _adminAccent = Color(0xFF0F3460);

class _UserDetail {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String status;
  final DateTime joinDate;
  final int totalOrders;
  final double rating;
  final double totalSpent;
  final List<_ActivityEntry> recentActivity;
  final List<_OrderEntry> recentOrders;

  const _UserDetail({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.status,
    required this.joinDate,
    required this.totalOrders,
    required this.rating,
    required this.totalSpent,
    required this.recentActivity,
    required this.recentOrders,
  });
}

class _ActivityEntry {
  final String action;
  final DateTime timestamp;
  final String details;

  const _ActivityEntry({
    required this.action,
    required this.timestamp,
    required this.details,
  });
}

class _OrderEntry {
  final String orderId;
  final String service;
  final double amount;
  final String status;
  final DateTime date;

  const _OrderEntry({
    required this.orderId,
    required this.service,
    required this.amount,
    required this.status,
    required this.date,
  });
}

final _userDetailProvider = Provider.family<_UserDetail, String>((ref, userId) {
  return _UserDetail(
    id: userId,
    name: 'Alice Johnson',
    email: 'alice@example.com',
    phone: '+60 12-345-6789',
    role: 'customer',
    status: 'active',
    joinDate: DateTime.now().subtract(const Duration(days: 365)),
    totalOrders: 147,
    rating: 4.8,
    totalSpent: 4250.75,
    recentActivity: [
      _ActivityEntry(action: 'Placed Order', timestamp: DateTime.now().subtract(const Duration(hours: 2)), details: 'Food order #FO-2847'),
      _ActivityEntry(action: 'Updated Profile', timestamp: DateTime.now().subtract(const Duration(days: 1)), details: 'Changed phone number'),
      _ActivityEntry(action: 'Placed Order', timestamp: DateTime.now().subtract(const Duration(days: 2)), details: 'Ride booking #RB-1023'),
      _ActivityEntry(action: 'Left Review', timestamp: DateTime.now().subtract(const Duration(days: 3)), details: '5-star rating for driver'),
      _ActivityEntry(action: 'Used Promo', timestamp: DateTime.now().subtract(const Duration(days: 5)), details: 'Code: SAVE20'),
    ],
    recentOrders: [
      _OrderEntry(orderId: 'FO-2847', service: 'Food', amount: 32.50, status: 'Delivered', date: DateTime.now().subtract(const Duration(hours: 2))),
      _OrderEntry(orderId: 'RB-1023', service: 'Ride', amount: 18.75, status: 'Completed', date: DateTime.now().subtract(const Duration(days: 2))),
      _OrderEntry(orderId: 'EX-0456', service: 'Express', amount: 12.00, status: 'Delivered', date: DateTime.now().subtract(const Duration(days: 4))),
      _OrderEntry(orderId: 'MT-0189', service: 'Mart', amount: 45.20, status: 'Delivered', date: DateTime.now().subtract(const Duration(days: 6))),
    ],
  );
});

class UserDetailScreen extends ConsumerWidget {
  const UserDetailScreen({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(_userDetailProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: Text(user.name),
        actions: [
          PopupMenuButton<String>(
            onSelected: (action) => _handleAction(context, action),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit User')),
              const PopupMenuItem(value: 'suspend', child: Text('Suspend Account')),
              const PopupMenuItem(value: 'ban', child: Text('Ban Account')),
              const PopupMenuItem(value: 'reactivate', child: Text('Reactivate Account')),
            ],
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ProfileCard(user: user),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: _ActivitySection(user: user)),
                const SizedBox(width: 24),
                Expanded(flex: 3, child: _OrdersSection(user: user)),
              ],
            ),
            const SizedBox(height: 24),
            _RatingsSection(user: user),
          ],
        ),
      ),
    );
  }

  void _handleAction(BuildContext context, String action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Action: $action')),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.user});
  final _UserDetail user;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: _adminAccent,
              child: Text(
                user.name[0],
                style: const TextStyle(fontSize: 28, color: Colors.white),
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 24,
                    runSpacing: 8,
                    children: [
                      _InfoItem(icon: Icons.email, text: user.email),
                      _InfoItem(icon: Icons.phone, text: user.phone),
                      _InfoItem(icon: Icons.calendar_today, text: 'Joined ${_formatDate(user.joinDate)}'),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              children: [
                _StatBox(label: 'Orders', value: '${user.totalOrders}'),
                const SizedBox(height: 8),
                _StatBox(label: 'Spent', value: '\$${user.totalSpent.toStringAsFixed(0)}'),
              ],
            ),
            const SizedBox(width: 16),
            Column(
              children: [
                _StatBox(label: 'Rating', value: user.rating.toStringAsFixed(1)),
                const SizedBox(height: 8),
                _StatBox(label: 'Status', value: user.status),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.grey[600]),
        const SizedBox(width: 6),
        Text(text, style: TextStyle(color: Colors.grey[700], fontSize: 13)),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6FA),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 11)),
        ],
      ),
    );
  }
}

class _ActivitySection extends StatelessWidget {
  const _ActivitySection({required this.user});
  final _UserDetail user;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Activity History',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ...user.recentActivity.map((entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(top: 5),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: _adminAccent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.action,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              entry.details,
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              _formatDateTime(entry.timestamp),
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _OrdersSection extends StatelessWidget {
  const _OrdersSection({required this.user});
  final _UserDetail user;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent Orders',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(1.5),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1),
                3: FlexColumnWidth(1),
                4: FlexColumnWidth(1.5),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  children: const [
                    _TableHeader('Order ID'),
                    _TableHeader('Service'),
                    _TableHeader('Amount'),
                    _TableHeader('Status'),
                    _TableHeader('Date'),
                  ],
                ),
                ...user.recentOrders.map((order) => TableRow(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(order.orderId, style: const TextStyle(fontWeight: FontWeight.w500)),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(order.service),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text('\$${order.amount.toStringAsFixed(2)}'),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: _OrderStatusBadge(status: order.status),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(_formatDate(order.date)),
                        ),
                      ],
                    )),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  const _TableHeader(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
    );
  }
}

class _OrderStatusBadge extends StatelessWidget {
  const _OrderStatusBadge({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'Delivered' => Colors.green,
      'Completed' => Colors.blue,
      'Cancelled' => Colors.red,
      _ => Colors.grey,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w500),
      ),
    );
  }
}

class _RatingsSection extends StatelessWidget {
  const _RatingsSection({required this.user});
  final _UserDetail user;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ratings Given',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  user.rating.toStringAsFixed(1),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(width: 12),
                Row(
                  children: List.generate(5, (i) {
                    return Icon(
                      i < user.rating.floor() ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 24,
                    );
                  }),
                ),
                const SizedBox(width: 12),
                Text(
                  'Average rating received from drivers',
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) {
  return '${date.day}/${date.month}/${date.year}';
}

String _formatDateTime(DateTime date) {
  return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
}
