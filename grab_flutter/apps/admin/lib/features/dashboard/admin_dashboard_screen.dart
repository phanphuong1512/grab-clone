import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';

const _adminPrimary = Color(0xFF1A1A2E);
const _adminAccent = Color(0xFF0F3460);

// Service colors
const _rideColor = Color(0xFF00B14F);
const _foodColor = Color(0xFFFF6B35);
const _expressColor = Color(0xFF1E88E5);
const _martColor = Color(0xFF8E24AA);
const _hotelColor = Color(0xFFD4A017);

enum _RevenuePeriod { sevenDays, thirtyDays }

final _revenuePeriodProvider =
    StateProvider<_RevenuePeriod>((ref) => _RevenuePeriod.sevenDays);

// Mock data
final _metricsProvider = Provider<_PlatformMetrics>((ref) {
  return const _PlatformMetrics(
    activeUsers: 142850,
    onlineDrivers: 8432,
    activeOrders: 15623,
    todayRevenue: 2847500.00,
    rideOrders: 5230,
    foodOrders: 6890,
    expressOrders: 1840,
    martOrders: 1200,
    hotelBookings: 463,
  );
});

final _alertsProvider = Provider<List<_PlatformAlert>>((ref) {
  return const [
    _PlatformAlert(
      type: _AlertType.critical,
      message: 'Server response time >5s in Singapore region',
      timestamp: '5 min ago',
    ),
    _PlatformAlert(
      type: _AlertType.warning,
      message: 'Driver supply low in KL downtown area',
      timestamp: '12 min ago',
    ),
    _PlatformAlert(
      type: _AlertType.info,
      message: 'Promo campaign "Hari Raya" reached 80% budget',
      timestamp: '1 hour ago',
    ),
    _PlatformAlert(
      type: _AlertType.warning,
      message: 'Food delivery SLA breach rate increased to 8.2%',
      timestamp: '2 hours ago',
    ),
  ];
});

class _PlatformMetrics {
  final int activeUsers;
  final int onlineDrivers;
  final int activeOrders;
  final double todayRevenue;
  final int rideOrders;
  final int foodOrders;
  final int expressOrders;
  final int martOrders;
  final int hotelBookings;

  const _PlatformMetrics({
    required this.activeUsers,
    required this.onlineDrivers,
    required this.activeOrders,
    required this.todayRevenue,
    required this.rideOrders,
    required this.foodOrders,
    required this.expressOrders,
    required this.martOrders,
    required this.hotelBookings,
  });
}

enum _AlertType { critical, warning, info }

class _PlatformAlert {
  final _AlertType type;
  final String message;
  final String timestamp;

  const _PlatformAlert({
    required this.type,
    required this.message,
    required this.timestamp,
  });
}

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = ref.watch(_metricsProvider);
    final alerts = ref.watch(_alertsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Platform Dashboard'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
            tooltip: 'Alerts',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {},
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => Future.delayed(const Duration(seconds: 1)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Real-Time Overview',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: _adminPrimary,
                    ),
              ),
              const SizedBox(height: 16),
              _MetricsRow(metrics: metrics),
              const SizedBox(height: 24),
              _ServiceBreakdown(metrics: metrics),
              const SizedBox(height: 24),
              _RevenueTrendCard(),
              const SizedBox(height: 24),
              _AlertsSection(alerts: alerts),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Metrics Row ---

class _MetricsRow extends StatelessWidget {
  const _MetricsRow({required this.metrics});
  final _PlatformMetrics metrics;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MetricCard(
            icon: Icons.people,
            label: 'Active Users',
            value: _formatNumber(metrics.activeUsers),
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _MetricCard(
            icon: Icons.local_shipping,
            label: 'Online Drivers',
            value: _formatNumber(metrics.onlineDrivers),
            color: _rideColor,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _MetricCard(
            icon: Icons.receipt_long,
            label: 'Active Orders',
            value: _formatNumber(metrics.activeOrders),
            color: Colors.orange,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _MetricCard(
            icon: Icons.attach_money,
            label: "Today's Revenue",
            value: '\$${_formatNumber(metrics.todayRevenue.toInt())}',
            color: Colors.green,
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const Spacer(),
                Icon(Icons.trending_up, color: Colors.green[400], size: 16),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: _adminPrimary,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Service Breakdown ---

class _ServiceBreakdown extends StatelessWidget {
  const _ServiceBreakdown({required this.metrics});
  final _PlatformMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final total = metrics.rideOrders +
        metrics.foodOrders +
        metrics.expressOrders +
        metrics.martOrders +
        metrics.hotelBookings;

    final services = [
      _ServiceData('Ride', metrics.rideOrders, _rideColor, Icons.directions_car),
      _ServiceData('Food', metrics.foodOrders, _foodColor, Icons.restaurant),
      _ServiceData('Express', metrics.expressOrders, _expressColor, Icons.local_shipping),
      _ServiceData('Mart', metrics.martOrders, _martColor, Icons.shopping_bag),
      _ServiceData('Hotel', metrics.hotelBookings, _hotelColor, Icons.hotel),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Service Breakdown',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ...services.map((s) {
              final percent = total > 0 ? s.count / total : 0.0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Icon(s.icon, color: s.color, size: 18),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 80,
                      child: Text(
                        s.label,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: percent,
                          backgroundColor: Colors.grey[200],
                          color: s.color,
                          minHeight: 10,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 60,
                      child: Text(
                        '${(percent * 100).toStringAsFixed(1)}%',
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    SizedBox(
                      width: 70,
                      child: Text(
                        _formatNumber(s.count),
                        textAlign: TextAlign.right,
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _ServiceData {
  final String label;
  final int count;
  final Color color;
  final IconData icon;

  const _ServiceData(this.label, this.count, this.color, this.icon);
}

// --- Revenue Trend ---

class _RevenueTrendCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(_revenuePeriodProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Revenue Trend',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                SegmentedButton<_RevenuePeriod>(
                  segments: const [
                    ButtonSegment(
                      value: _RevenuePeriod.sevenDays,
                      label: Text('7D'),
                    ),
                    ButtonSegment(
                      value: _RevenuePeriod.thirtyDays,
                      label: Text('30D'),
                    ),
                  ],
                  selected: {period},
                  onSelectionChanged: (selected) => ref
                      .read(_revenuePeriodProvider.notifier)
                      .state = selected.first,
                  style: ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 250,
              child: LineChart(_buildChartData(period)),
            ),
          ],
        ),
      ),
    );
  }

  LineChartData _buildChartData(_RevenuePeriod period) {
    final spots = period == _RevenuePeriod.sevenDays
        ? const [
            FlSpot(0, 2100), FlSpot(1, 2400), FlSpot(2, 2250),
            FlSpot(3, 2800), FlSpot(4, 2600), FlSpot(5, 3100),
            FlSpot(6, 2850),
          ]
        : List.generate(
            30,
            (i) => FlSpot(i.toDouble(), 2000 + (i * 50) + (i % 7) * 200),
          );

    final labels = period == _RevenuePeriod.sevenDays
        ? ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
        : List.generate(30, (i) => '${i + 1}');

    return LineChartData(
      gridData: const FlGridData(show: true, drawVerticalLine: false),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 60,
            getTitlesWidget: (value, meta) {
              return Text(
                '\$${(value / 1000).toStringAsFixed(0)}k',
                style: const TextStyle(fontSize: 10),
              );
            },
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: period == _RevenuePeriod.thirtyDays ? 5 : 1,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index >= 0 && index < labels.length) {
                return Text(
                  labels[index],
                  style: const TextStyle(fontSize: 10),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: const Color(0xFF00B14F),
          barWidth: 3,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            color: const Color(0xFF00B14F).withOpacity(0.1),
          ),
        ),
      ],
    );
  }
}

// --- Alerts Section ---

class _AlertsSection extends StatelessWidget {
  const _AlertsSection({required this.alerts});
  final List<_PlatformAlert> alerts;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.warning_amber, color: Colors.orange, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Platform Alerts',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {},
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...alerts.map((alert) => _AlertTile(alert: alert)),
          ],
        ),
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({required this.alert});
  final _PlatformAlert alert;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (alert.type) {
      _AlertType.critical => (Icons.error, Colors.red),
      _AlertType.warning => (Icons.warning_amber, Colors.orange),
      _AlertType.info => (Icons.info_outline, Colors.blue),
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              alert.message,
              style: const TextStyle(fontSize: 13),
            ),
          ),
          Text(
            alert.timestamp,
            style: TextStyle(fontSize: 11, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}

// --- Helpers ---

String _formatNumber(int number) {
  if (number >= 1000000) {
    return '${(number / 1000000).toStringAsFixed(1)}M';
  }
  if (number >= 1000) {
    return '${(number / 1000).toStringAsFixed(1)}K';
  }
  return number.toString();
}
