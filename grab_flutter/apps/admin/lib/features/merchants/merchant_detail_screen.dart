import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

const _adminPrimary = Color(0xFF1A1A2E);
const _adminAccent = Color(0xFF0F3460);

class _MerchantDetail {
  final String id;
  final String name;
  final String type;
  final String status;
  final String email;
  final String phone;
  final String address;
  final double rating;
  final int totalOrders;
  final double revenue;
  final double commission;
  final DateTime joinDate;
  final List<_MenuItem> menuItems;
  final List<_MerchantOrder> recentOrders;

  const _MerchantDetail({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    required this.email,
    required this.phone,
    required this.address,
    required this.rating,
    required this.totalOrders,
    required this.revenue,
    required this.commission,
    required this.joinDate,
    required this.menuItems,
    required this.recentOrders,
  });
}

class _MenuItem {
  final String name;
  final double price;
  final int orders;
  final bool isAvailable;

  const _MenuItem({
    required this.name,
    required this.price,
    required this.orders,
    required this.isAvailable,
  });
}

class _MerchantOrder {
  final String orderId;
  final double amount;
  final String status;
  final DateTime date;

  const _MerchantOrder({
    required this.orderId,
    required this.amount,
    required this.status,
    required this.date,
  });
}

final _merchantDetailProvider =
    Provider.family<_MerchantDetail, String>((ref, id) {
  return _MerchantDetail(
    id: id,
    name: 'Nasi Lemak House',
    type: 'restaurant',
    status: 'active',
    email: 'contact@nasilemak.com',
    phone: '+60 3-2345-6789',
    address: '123 Jalan Bukit Bintang, KL',
    rating: 4.6,
    totalOrders: 8432,
    revenue: 245600.00,
    commission: 24560.00,
    joinDate: DateTime.now().subtract(const Duration(days: 540)),
    menuItems: const [
      _MenuItem(name: 'Nasi Lemak Special', price: 12.90, orders: 2340, isAvailable: true),
      _MenuItem(name: 'Rendang Chicken', price: 15.90, orders: 1890, isAvailable: true),
      _MenuItem(name: 'Satay (10 sticks)', price: 18.00, orders: 1456, isAvailable: true),
      _MenuItem(name: 'Teh Tarik', price: 4.50, orders: 3200, isAvailable: true),
      _MenuItem(name: 'Cendol', price: 6.90, orders: 980, isAvailable: false),
    ],
    recentOrders: [
      _MerchantOrder(orderId: 'ORD-8847', amount: 32.50, status: 'Delivered', date: DateTime.now().subtract(const Duration(hours: 1))),
      _MerchantOrder(orderId: 'ORD-8846', amount: 45.80, status: 'Delivered', date: DateTime.now().subtract(const Duration(hours: 2))),
      _MerchantOrder(orderId: 'ORD-8845', amount: 28.70, status: 'Cancelled', date: DateTime.now().subtract(const Duration(hours: 3))),
      _MerchantOrder(orderId: 'ORD-8844', amount: 55.00, status: 'Delivered', date: DateTime.now().subtract(const Duration(hours: 4))),
    ],
  );
});

class MerchantDetailScreen extends ConsumerWidget {
  const MerchantDetailScreen({super.key, required this.merchantId});

  final String merchantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final merchant = ref.watch(_merchantDetailProvider(merchantId));

    return Scaffold(
      appBar: AppBar(
        title: Text(merchant.name),
        actions: [
          ElevatedButton.icon(
            onPressed: () => _showApprovalDialog(context, true),
            icon: const Icon(Icons.check, size: 16),
            label: const Text('Approve'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: () => _showApprovalDialog(context, false),
            icon: const Icon(Icons.close, size: 16),
            label: const Text('Reject'),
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
            _MerchantProfileCard(merchant: merchant),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: _MenuSection(merchant: merchant)),
                const SizedBox(width: 24),
                Expanded(flex: 3, child: _OrdersSection(merchant: merchant)),
              ],
            ),
            const SizedBox(height: 24),
            _RevenueChartCard(merchant: merchant),
            const SizedBox(height: 24),
            _RatingsCard(merchant: merchant),
          ],
        ),
      ),
    );
  }

  void _showApprovalDialog(BuildContext context, bool isApprove) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isApprove ? 'Approve Merchant' : 'Reject Merchant'),
        content: Text(
          isApprove
              ? 'This will approve the merchant and allow them to operate on the platform.'
              : 'This will reject the merchant application.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: isApprove ? Colors.green : Colors.red,
            ),
            child: Text(isApprove ? 'Approve' : 'Reject'),
          ),
        ],
      ),
    );
  }
}

class _MerchantProfileCard extends StatelessWidget {
  const _MerchantProfileCard({required this.merchant});
  final _MerchantDetail merchant;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.store, size: 36, color: Colors.orange),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    merchant.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 24,
                    runSpacing: 8,
                    children: [
                      _InfoItem(icon: Icons.email, text: merchant.email),
                      _InfoItem(icon: Icons.phone, text: merchant.phone),
                      _InfoItem(icon: Icons.location_on, text: merchant.address),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              children: [
                Row(
                  children: [
                    _StatBox(label: 'Orders', value: '${merchant.totalOrders}'),
                    const SizedBox(width: 8),
                    _StatBox(label: 'Revenue', value: '\$${(merchant.revenue / 1000).toStringAsFixed(1)}K'),
                    const SizedBox(width: 8),
                    _StatBox(label: 'Commission', value: '\$${(merchant.commission / 1000).toStringAsFixed(1)}K'),
                    const SizedBox(width: 8),
                    _StatBox(label: 'Rating', value: merchant.rating.toStringAsFixed(1)),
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
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 11)),
        ],
      ),
    );
  }
}

class _MenuSection extends StatelessWidget {
  const _MenuSection({required this.merchant});
  final _MerchantDetail merchant;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Menu / Products', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...merchant.menuItems.map((item) => ListTile(
                  dense: true,
                  leading: Icon(
                    item.isAvailable ? Icons.check_circle : Icons.cancel,
                    color: item.isAvailable ? Colors.green : Colors.grey,
                    size: 20,
                  ),
                  title: Text(item.name, style: const TextStyle(fontSize: 13)),
                  subtitle: Text('${item.orders} orders', style: const TextStyle(fontSize: 11)),
                  trailing: Text('\$${item.price.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                )),
          ],
        ),
      ),
    );
  }
}

class _OrdersSection extends StatelessWidget {
  const _OrdersSection({required this.merchant});
  final _MerchantDetail merchant;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Recent Orders', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(1.5),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1),
                3: FlexColumnWidth(1.5),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(color: Colors.grey[100]),
                  children: const [
                    _TableHeader('Order ID'),
                    _TableHeader('Amount'),
                    _TableHeader('Status'),
                    _TableHeader('Date'),
                  ],
                ),
                ...merchant.recentOrders.map((o) => TableRow(children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(o.orderId, style: const TextStyle(fontWeight: FontWeight.w500)),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text('\$${o.amount.toStringAsFixed(2)}'),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: _OrderStatusBadge(status: o.status),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text('${o.date.day}/${o.date.month}/${o.date.year}'),
                      ),
                    ])),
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
      child: Text(status, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w500)),
    );
  }
}

class _RevenueChartCard extends StatelessWidget {
  const _RevenueChartCard({required this.merchant});
  final _MerchantDetail merchant;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Revenue Trend', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                          final idx = value.toInt();
                          if (idx >= 0 && idx < labels.length) {
                            return Text(labels[idx], style: const TextStyle(fontSize: 10));
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                  barGroups: List.generate(7, (i) {
                    final values = [2800, 3200, 2900, 3800, 4200, 5100, 4500];
                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: values[i].toDouble(),
                          color: Colors.orange.withOpacity(0.8),
                          width: 24,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RatingsCard extends StatelessWidget {
  const _RatingsCard({required this.merchant});
  final _MerchantDetail merchant;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ratings & Reviews', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  merchant.rating.toStringAsFixed(1),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 12),
                Row(
                  children: List.generate(5, (i) => Icon(
                    i < merchant.rating.floor() ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 24,
                  )),
                ),
                const SizedBox(width: 12),
                Text('Based on ${merchant.totalOrders} orders', style: TextStyle(color: Colors.grey[600])),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
