import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

const _adminPrimary = Color(0xFF1A1A2E);
const _adminAccent = Color(0xFF0F3460);

class ReportDetailScreen extends ConsumerWidget {
  const ReportDetailScreen({super.key, required this.reportType});

  final String reportType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = switch (reportType) {
      'revenue' => 'Revenue Report',
      'users' => 'Users Report',
      'orders' => 'Orders Report',
      'topPerformers' => 'Top Performers Report',
      _ => 'Report',
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(icon: const Icon(Icons.download), onPressed: () {}, tooltip: 'Export CSV'),
          IconButton(icon: const Icon(Icons.picture_as_pdf), onPressed: () {}, tooltip: 'Export PDF'),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SummaryRow(reportType: reportType),
            const SizedBox(height: 24),
            _ChartCard(reportType: reportType),
            const SizedBox(height: 24),
            _DataTableCard(reportType: reportType),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.reportType});
  final String reportType;

  @override
  Widget build(BuildContext context) {
    final summaries = switch (reportType) {
      'revenue' => [
        _SummaryItem('Total Revenue', '\$2,847,500', '+12.3%', Colors.green),
        _SummaryItem('Platform Commission', '\$284,750', '+10.1%', Colors.green),
        _SummaryItem('Refunds', '\$12,340', '-5.2%', Colors.red),
        _SummaryItem('Net Revenue', '\$2,835,160', '+12.5%', Colors.green),
      ],
      'users' => [
        _SummaryItem('Total Users', '142,850', '+8.2%', Colors.green),
        _SummaryItem('New Signups', '3,420', '+15.3%', Colors.green),
        _SummaryItem('Active Users', '89,600', '+5.1%', Colors.green),
        _SummaryItem('Churn Rate', '2.3%', '-0.5%', Colors.red),
      ],
      'orders' => [
        _SummaryItem('Total Orders', '156,230', '+18.4%', Colors.green),
        _SummaryItem('Avg Order Value', '\$18.23', '+3.1%', Colors.green),
        _SummaryItem('Completion Rate', '94.2%', '+1.2%', Colors.green),
        _SummaryItem('Cancelled', '5.8%', '-0.8%', Colors.red),
      ],
      _ => [
        _SummaryItem('Top Merchant', 'Nasi Lemak House', '8,432 orders', Colors.amber),
        _SummaryItem('Top Driver', 'Ahmad Razali', '3,420 trips', Colors.amber),
        _SummaryItem('Top Zone', 'KL City Center', '45% of orders', Colors.blue),
        _SummaryItem('Best Service', 'Food', '44% market share', Colors.orange),
      ],
    ];

    return Row(
      children: summaries.map((s) => Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                const SizedBox(height: 8),
                Text(s.value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                const SizedBox(height: 4),
                Text(s.change, style: TextStyle(color: s.color, fontSize: 12, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ),
      )).toList(),
    );
  }
}

class _SummaryItem {
  final String label;
  final String value;
  final String change;
  final Color color;

  const _SummaryItem(this.label, this.value, this.change, this.color);
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.reportType});
  final String reportType;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Trend', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            SizedBox(
              height: 300,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true, drawVerticalLine: false),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 60,
                        getTitlesWidget: (v, _) => Text(
                          reportType == 'revenue' || reportType == 'topPerformers'
                              ? '\$${(v / 1000).toStringAsFixed(0)}k'
                              : '${(v / 1000).toStringAsFixed(0)}k',
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, _) {
                          const labels = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul'];
                          final idx = v.toInt();
                          if (idx >= 0 && idx < labels.length) return Text(labels[idx], style: const TextStyle(fontSize: 10));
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
                      spots: const [
                        FlSpot(0, 1800), FlSpot(1, 2100), FlSpot(2, 1950),
                        FlSpot(3, 2400), FlSpot(4, 2200), FlSpot(5, 2800),
                        FlSpot(6, 2850),
                      ],
                      isCurved: true,
                      color: const Color(0xFF00B14F),
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(show: true, color: const Color(0xFF00B14F).withOpacity(0.1)),
                    ),
                    if (reportType == 'revenue') ...[
                      LineChartBarData(
                        spots: const [
                          FlSpot(0, 1600), FlSpot(1, 1800), FlSpot(2, 1700),
                          FlSpot(3, 2000), FlSpot(4, 1900), FlSpot(5, 2300),
                          FlSpot(6, 2400),
                        ],
                        isCurved: true,
                        color: Colors.blue,
                        barWidth: 2,
                        dotData: const FlDotData(show: false),
                        dashArray: [5, 5],
                      ),
                    ],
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

class _DataTableCard extends StatelessWidget {
  const _DataTableCard({required this.reportType});
  final String reportType;

  @override
  Widget build(BuildContext context) {
    final headers = switch (reportType) {
      'revenue' => ['Service', 'Orders', 'Revenue', 'Commission', 'Avg Order'],
      'users' => ['Region', 'Total Users', 'New', 'Active', 'Churned'],
      'orders' => ['Service', 'Total', 'Completed', 'Cancelled', 'Avg Value'],
      _ => ['Rank', 'Name', 'Type', 'Orders/Trips', 'Revenue'],
    };

    final rows = switch (reportType) {
      'revenue' => [
        ['Food', '62,340', '\$1,135,200', '\$113,520', '\$18.21'],
        ['Ride', '48,200', '\$964,000', '\$96,400', '\$20.00'],
        ['Express', '18,400', '\$294,400', '\$29,440', '\$16.00'],
        ['Mart', '15,100', '\$302,000', '\$30,200', '\$20.00'],
        ['Hotel', '4,630', '\$152,790', '\$15,279', '\$33.00'],
      ],
      'users' => [
        ['Kuala Lumpur', '62,400', '1,540', '41,200', '890'],
        ['Singapore', '38,200', '890', '24,500', '420'],
        ['Bangkok', '28,100', '620', '16,800', '350'],
        ['Jakarta', '14,150', '370', '7,100', '180'],
      ],
      'orders' => [
        ['Food', '62,340', '58,900', '3,440', '\$18.21'],
        ['Ride', '48,200', '46,800', '1,400', '\$20.00'],
        ['Express', '18,400', '17,600', '800', '\$16.00'],
        ['Mart', '15,100', '14,200', '900', '\$20.00'],
        ['Hotel', '4,630', '4,400', '230', '\$33.00'],
      ],
      _ => [
        ['1', 'Nasi Lemak House', 'Merchant', '8,432', '\$245,600'],
        ['2', 'Ahmad Razali', 'Driver', '3,420', '\$87,500'],
        ['3', 'Sushi Zen', 'Merchant', '6,210', '\$198,400'],
        ['4', 'Lim Wei Jie', 'Driver', '3,180', '\$82,300'],
        ['5', 'Burger Palace', 'Merchant', '5,890', '\$176,200'],
      ],
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Data Table', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Table(
              columnWidths: Map.fromEntries(
                headers.asMap().entries.map((e) => MapEntry(e.key, const FlexColumnWidth())),
              ),
              children: [
                TableRow(
                  decoration: BoxDecoration(color: Colors.grey[100]),
                  children: headers.map((h) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                    child: Text(h, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                  )).toList(),
                ),
                ...rows.map((row) => TableRow(
                  children: row.map((cell) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                    child: Text(cell, style: const TextStyle(fontSize: 13)),
                  )).toList(),
                )),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
