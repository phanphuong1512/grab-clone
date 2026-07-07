import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';

enum ChartPeriod { daily, weekly, monthly }

final _chartPeriodProvider =
    StateProvider<ChartPeriod>((ref) => ChartPeriod.daily);
final _isStoreOpenProvider = StateProvider<bool>((ref) => true);

// Mock data providers
final _dashboardSummaryProvider = Provider<DashboardSummary>((ref) {
  return const DashboardSummary(
    ordersCount: 47,
    revenue: 2850.50,
    avgOrderValue: 60.65,
    rating: 4.7,
    activeOrders: 8,
    fiveStarCount: 120,
    fourStarCount: 45,
    threeStarCount: 12,
    twoStarCount: 3,
    oneStarCount: 1,
  );
});

class DashboardSummary {
  final int ordersCount;
  final double revenue;
  final double avgOrderValue;
  final double rating;
  final int activeOrders;
  final int fiveStarCount;
  final int fourStarCount;
  final int threeStarCount;
  final int twoStarCount;
  final int oneStarCount;

  const DashboardSummary({
    required this.ordersCount,
    required this.revenue,
    required this.avgOrderValue,
    required this.rating,
    required this.activeOrders,
    required this.fiveStarCount,
    required this.fourStarCount,
    required this.threeStarCount,
    required this.twoStarCount,
    required this.oneStarCount,
  });
}

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(_dashboardSummaryProvider);
    final isStoreOpen = ref.watch(_isStoreOpenProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // TODO: Refresh dashboard data
          await Future.delayed(const Duration(seconds: 1));
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StoreStatusCard(isOpen: isStoreOpen),
              const SizedBox(height: 16),
              _SummaryCards(summary: summary),
              const SizedBox(height: 16),
              _RevenueChart(),
              const SizedBox(height: 16),
              _QuickActions(),
              const SizedBox(height: 16),
              _RatingOverview(summary: summary),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoreStatusCard extends ConsumerWidget {
  final bool isOpen;

  const _StoreStatusCard({required this.isOpen});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              isOpen ? Icons.store : Icons.store_outlined,
              color: isOpen ? Colors.green : Colors.red,
              size: 32,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isOpen ? 'Store is Open' : 'Store is Closed',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    isOpen
                        ? 'You are accepting orders'
                        : 'Customers cannot place orders',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Switch(
              value: isOpen,
              onChanged: (value) =>
                  ref.read(_isStoreOpenProvider.notifier).state = value,
              activeColor: Colors.green,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCards extends StatelessWidget {
  final DashboardSummary summary;

  const _SummaryCards({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            icon: Icons.receipt_long,
            label: 'Orders',
            value: '${summary.ordersCount}',
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryCard(
            icon: Icons.attach_money,
            label: 'Revenue',
            value: '\$${summary.revenue.toStringAsFixed(2)}',
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryCard(
            icon: Icons.shopping_bag,
            label: 'Avg Order',
            value: '\$${summary.avgOrderValue.toStringAsFixed(2)}',
            color: Colors.orange,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryCard(
            icon: Icons.star,
            label: 'Rating',
            value: summary.rating.toStringAsFixed(1),
            color: Colors.amber,
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _SummaryCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _RevenueChart extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(_chartPeriodProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Revenue',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                SegmentedButton<ChartPeriod>(
                  segments: const [
                    ButtonSegment(value: ChartPeriod.daily, label: Text('Day')),
                    ButtonSegment(
                        value: ChartPeriod.weekly, label: Text('Week')),
                    ButtonSegment(
                        value: ChartPeriod.monthly, label: Text('Month')),
                  ],
                  selected: {period},
                  onSelectionChanged: (selected) => ref
                      .read(_chartPeriodProvider.notifier)
                      .state = selected.first,
                  style: ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                _buildChartData(period),
              ),
            ),
          ],
        ),
      ),
    );
  }

  LineChartData _buildChartData(ChartPeriod period) {
    return LineChartData(
      gridData: const FlGridData(show: false),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            getTitlesWidget: (value, meta) {
              return Text(
                '\$${value.toInt()}',
                style: const TextStyle(fontSize: 10),
              );
            },
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, meta) {
              final labels = _getBottomLabels(period);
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
        topTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: _getSpots(period),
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

  List<FlSpot> _getSpots(ChartPeriod period) {
    switch (period) {
      case ChartPeriod.daily:
        return const [
          FlSpot(0, 320), FlSpot(1, 450), FlSpot(2, 380),
          FlSpot(3, 520), FlSpot(4, 410), FlSpot(5, 680),
          FlSpot(6, 550), FlSpot(7, 720), FlSpot(8, 490),
          FlSpot(9, 610), FlSpot(10, 830), FlSpot(11, 750),
        ];
      case ChartPeriod.weekly:
        return const [
          FlSpot(0, 2200), FlSpot(1, 2800), FlSpot(2, 2500),
          FlSpot(3, 3100), FlSpot(4, 2900), FlSpot(5, 3400),
          FlSpot(6, 3200),
        ];
      case ChartPeriod.monthly:
        return const [
          FlSpot(0, 12000), FlSpot(1, 15000), FlSpot(2, 13500),
          FlSpot(3, 16000), FlSpot(4, 14500), FlSpot(5, 18000),
        ];
    }
  }

  List<String> _getBottomLabels(ChartPeriod period) {
    switch (period) {
      case ChartPeriod.daily:
        return ['9a', '10a', '11a', '12p', '1p', '2p',
                '3p', '4p', '5p', '6p', '7p', '8p'];
      case ChartPeriod.weekly:
        return ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      case ChartPeriod.monthly:
        return ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
    }
  }
}

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _QuickActionButton(
                    icon: Icons.restaurant_menu,
                    label: 'Manage Menu',
                    onTap: () => context.push('/menu'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _QuickActionButton(
                    icon: Icons.receipt_long,
                    label: 'View Orders',
                    onTap: () => context.push('/orders'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _QuickActionButton(
                    icon: Icons.bar_chart,
                    label: 'Reports',
                    onTap: () => context.push('/reports'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _RatingOverview extends StatelessWidget {
  final DashboardSummary summary;

  const _RatingOverview({required this.summary});

  @override
  Widget build(BuildContext context) {
    final total = summary.fiveStarCount +
        summary.fourStarCount +
        summary.threeStarCount +
        summary.twoStarCount +
        summary.oneStarCount;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Rating Overview',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Column(
                  children: [
                    Text(
                      summary.rating.toStringAsFixed(1),
                      style: Theme.of(context)
                          .textTheme
                          .headlineLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Row(
                      children: List.generate(5, (index) {
                        return Icon(
                          index < summary.rating.floor()
                              ? Icons.star
                              : Icons.star_border,
                          color: Colors.amber,
                          size: 20,
                        );
                      }),
                    ),
                    Text('$total reviews'),
                  ],
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    children: [
                      _StarRow(
                          stars: 5,
                          count: summary.fiveStarCount,
                          total: total),
                      _StarRow(
                          stars: 4,
                          count: summary.fourStarCount,
                          total: total),
                      _StarRow(
                          stars: 3,
                          count: summary.threeStarCount,
                          total: total),
                      _StarRow(
                          stars: 2,
                          count: summary.twoStarCount,
                          total: total),
                      _StarRow(
                          stars: 1,
                          count: summary.oneStarCount,
                          total: total),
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
}

class _StarRow extends StatelessWidget {
  final int stars;
  final int count;
  final int total;

  const _StarRow({
    required this.stars,
    required this.count,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final fraction = total > 0 ? count / total : 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 16,
            child: Text('$stars', textAlign: TextAlign.right),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.star, size: 14, color: Colors.amber),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: fraction,
                backgroundColor: Colors.grey[200],
                color: Colors.amber,
                minHeight: 8,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 32,
            child: Text('$count', style: const TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
