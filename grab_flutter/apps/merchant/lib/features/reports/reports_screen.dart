import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

enum DateRange { today, thisWeek, thisMonth, custom }

final _dateRangeProvider = StateProvider<DateRange>((ref) => DateRange.thisWeek);
final _startDateProvider = StateProvider<DateTime>((ref) {
  return DateTime.now().subtract(const Duration(days: 7));
});
final _endDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

// Mock report data
class ReportData {
  final double totalRevenue;
  final int totalOrders;
  final double avgOrderValue;
  final double revenueGrowth;
  final double orderGrowth;
  final List<DailyRevenue> dailyRevenue;
  final List<DailyOrders> dailyOrders;

  const ReportData({
    required this.totalRevenue,
    required this.totalOrders,
    required this.avgOrderValue,
    required this.revenueGrowth,
    required this.orderGrowth,
    required this.dailyRevenue,
    required this.dailyOrders,
  });
}

class DailyRevenue {
  final String label;
  final double amount;

  const DailyRevenue({required this.label, required this.amount});
}

class DailyOrders {
  final String label;
  final int count;

  const DailyOrders({required this.label, required this.count});
}

final _reportDataProvider = Provider<ReportData>((ref) {
  return const ReportData(
    totalRevenue: 12850.50,
    totalOrders: 214,
    avgOrderValue: 60.05,
    revenueGrowth: 12.5,
    orderGrowth: 8.3,
    dailyRevenue: [
      DailyRevenue(label: 'Mon', amount: 1850),
      DailyRevenue(label: 'Tue', amount: 2200),
      DailyRevenue(label: 'Wed', amount: 1950),
      DailyRevenue(label: 'Thu', amount: 2400),
      DailyRevenue(label: 'Fri', amount: 2800),
      DailyRevenue(label: 'Sat', amount: 3100),
      DailyRevenue(label: 'Sun', amount: 2550),
    ],
    dailyOrders: [
      DailyOrders(label: 'Mon', count: 28),
      DailyOrders(label: 'Tue', count: 35),
      DailyOrders(label: 'Wed', count: 32),
      DailyOrders(label: 'Thu', count: 38),
      DailyOrders(label: 'Fri', count: 45),
      DailyOrders(label: 'Sat', count: 52),
      DailyOrders(label: 'Sun', count: 40),
    ],
  );
});

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(_reportDataProvider);
    final dateRange = ref.watch(_dateRangeProvider);
    final startDate = ref.watch(_startDateProvider);
    final endDate = ref.watch(_endDateProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.star, color: Colors.white),
            label: const Text('Popular Items',
                style: TextStyle(color: Colors.white)),
            onPressed: () => context.push('/reports/popular-items'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DateRangeSelector(
              selected: dateRange,
              startDate: startDate,
              endDate: endDate,
            ),
            const SizedBox(height: 16),
            _MetricsGrid(report: report),
            const SizedBox(height: 16),
            _RevenueChart(report: report),
            const SizedBox(height: 16),
            _OrderCountChart(report: report),
          ],
        ),
      ),
    );
  }
}

class _DateRangeSelector extends ConsumerWidget {
  final DateRange selected;
  final DateTime startDate;
  final DateTime endDate;

  const _DateRangeSelector({
    required this.selected,
    required this.startDate,
    required this.endDate,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            SegmentedButton<DateRange>(
              segments: const [
                ButtonSegment(value: DateRange.today, label: Text('Today')),
                ButtonSegment(value: DateRange.thisWeek, label: Text('Week')),
                ButtonSegment(value: DateRange.thisMonth, label: Text('Month')),
                ButtonSegment(value: DateRange.custom, label: Text('Custom')),
              ],
              selected: {selected},
              onSelectionChanged: (selected) {
                ref.read(_dateRangeProvider.notifier).state = selected.first;
              },
            ),
            if (selected == DateRange.custom) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: Text(DateFormat('MMM d, yyyy').format(startDate)),
                      onPressed: () => _selectDate(context, ref, isStart: true),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text('to'),
                  ),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: Text(DateFormat('MMM d, yyyy').format(endDate)),
                      onPressed: () => _selectDate(context, ref, isStart: false),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(
    BuildContext context,
    WidgetRef ref, {
    required bool isStart,
  }) async {
    final date = await showDatePicker(
      context: context,
      initialDate: isStart ? startDate : endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (date != null) {
      if (isStart) {
        ref.read(_startDateProvider.notifier).state = date;
      } else {
        ref.read(_endDateProvider.notifier).state = date;
      }
    }
  }
}

class _MetricsGrid extends StatelessWidget {
  final ReportData report;

  const _MetricsGrid({required this.report});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MetricCard(
            label: 'Total Revenue',
            value: '\$${report.totalRevenue.toStringAsFixed(2)}',
            growth: report.revenueGrowth,
            icon: Icons.attach_money,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _MetricCard(
            label: 'Total Orders',
            value: '${report.totalOrders}',
            growth: report.orderGrowth,
            icon: Icons.receipt_long,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _MetricCard(
            label: 'Avg Order',
            value: '\$${report.avgOrderValue.toStringAsFixed(2)}',
            growth: null,
            icon: Icons.shopping_bag,
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final double? growth;
  final IconData icon;

  const _MetricCard({
    required this.label,
    required this.value,
    this.growth,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            Text(label,
                style: const TextStyle(fontSize: 10, color: Colors.grey),
                textAlign: TextAlign.center),
            if (growth != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    growth! >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                    size: 14,
                    color: growth! >= 0 ? Colors.green : Colors.red,
                  ),
                  Text(
                    '${growth!.abs().toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 11,
                      color: growth! >= 0 ? Colors.green : Colors.red,
                      fontWeight: FontWeight.w600,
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

class _RevenueChart extends StatelessWidget {
  final ReportData report;

  const _RevenueChart({required this.report});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Revenue',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  barGroups: report.dailyRevenue
                      .asMap()
                      .entries
                      .map((entry) => BarChartGroupData(
                            x: entry.key,
                            barRods: [
                              BarChartRodData(
                                toY: entry.value.amount,
                                color: Theme.of(context).colorScheme.primary,
                                width: 20,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(4),
                                ),
                              ),
                            ],
                          ))
                      .toList(),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < report.dailyRevenue.length) {
                            return Text(
                              report.dailyRevenue[index].label,
                              style: const TextStyle(fontSize: 10),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 50,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            '\$${value.toInt()}',
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCountChart extends StatelessWidget {
  final ReportData report;

  const _OrderCountChart({required this.report});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Count',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  lineBarsData: [
                    LineChartBarData(
                      spots: report.dailyOrders
                          .asMap()
                          .entries
                          .map((entry) =>
                              FlSpot(entry.key.toDouble(), entry.value.count.toDouble()))
                          .toList(),
                      isCurved: true,
                      color: Colors.orange,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.orange.withOpacity(0.1),
                      ),
                    ),
                  ],
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < report.dailyOrders.length) {
                            return Text(
                              report.dailyOrders[index].label,
                              style: const TextStyle(fontSize: 10),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
