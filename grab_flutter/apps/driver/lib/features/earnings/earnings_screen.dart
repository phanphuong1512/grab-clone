import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});

  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Mock earnings data
  final _dailyData = _EarningsData(
    totalEarnings: 128.50,
    breakdown: [
      _BreakdownItem(label: 'Base Fare', amount: 85.00, icon: Icons.route),
      _BreakdownItem(label: 'Surge', amount: 18.50, icon: Icons.trending_up),
      _BreakdownItem(label: 'Tips', amount: 15.00, icon: Icons.volunteer_activism),
      _BreakdownItem(label: 'Bonuses', amount: 10.00, icon: Icons.card_giftcard),
      _BreakdownItem(label: 'Platform Fee', amount: -12.85, icon: Icons.business, isDeduction: true),
      _BreakdownItem(label: 'Incentive', amount: 12.85, icon: Icons.emoji_events),
    ],
    chartData: [
      _ChartDataPoint('Mon', 95),
      _ChartDataPoint('Tue', 120),
      _ChartDataPoint('Wed', 85),
      _ChartDataPoint('Thu', 145),
      _ChartDataPoint('Fri', 110),
      _ChartDataPoint('Sat', 180),
      _ChartDataPoint('Sun', 128),
    ],
    tripCount: 8,
    onlineHours: 6.5,
    acceptanceRate: 92,
  );

  final _weeklyData = _EarningsData(
    totalEarnings: 856.30,
    breakdown: [
      _BreakdownItem(label: 'Base Fare', amount: 580.00, icon: Icons.route),
      _BreakdownItem(label: 'Surge', amount: 125.30, icon: Icons.trending_up),
      _BreakdownItem(label: 'Tips', amount: 95.00, icon: Icons.volunteer_activism),
      _BreakdownItem(label: 'Bonuses', amount: 56.00, icon: Icons.card_giftcard),
      _BreakdownItem(label: 'Platform Fee', amount: -85.63, icon: Icons.business, isDeduction: true),
      _BreakdownItem(label: 'Quest Bonus', amount: 85.63, icon: Icons.emoji_events),
    ],
    chartData: [
      _ChartDataPoint('W1', 750),
      _ChartDataPoint('W2', 820),
      _ChartDataPoint('W3', 690),
      _ChartDataPoint('W4', 856),
    ],
    tripCount: 52,
    onlineHours: 42,
    acceptanceRate: 89,
  );

  final _monthlyData = _EarningsData(
    totalEarnings: 3450.80,
    breakdown: [
      _BreakdownItem(label: 'Base Fare', amount: 2340.00, icon: Icons.route),
      _BreakdownItem(label: 'Surge', amount: 520.80, icon: Icons.trending_up),
      _BreakdownItem(label: 'Tips', amount: 380.00, icon: Icons.volunteer_activism),
      _BreakdownItem(label: 'Bonuses', amount: 210.00, icon: Icons.card_giftcard),
      _BreakdownItem(label: 'Platform Fee', amount: -345.08, icon: Icons.business, isDeduction: true),
      _BreakdownItem(label: 'Monthly Quest', amount: 345.08, icon: Icons.emoji_events),
    ],
    chartData: [
      _ChartDataPoint('Jan', 2800),
      _ChartDataPoint('Feb', 3100),
      _ChartDataPoint('Mar', 2950),
      _ChartDataPoint('Apr', 3450),
    ],
    tripCount: 210,
    onlineHours: 175,
    acceptanceRate: 91,
  );

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  _EarningsData get _currentData => switch (_tabController.index) {
        0 => _dailyData,
        1 => _weeklyData,
        2 => _monthlyData,
        _ => _dailyData,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Earnings'),
        bottom: TabBar(
          controller: _tabController,
          onTap: (_) => setState(() {}),
          tabs: const [
            Tab(text: 'Daily'),
            Tab(text: 'Weekly'),
            Tab(text: 'Monthly'),
          ],
          indicatorColor: const Color(0xFF00B14F),
          labelColor: const Color(0xFF00B14F),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildEarningsHeader(),
            const SizedBox(height: 24),
            _buildChart(),
            const SizedBox(height: 24),
            _buildStatsRow(),
            const SizedBox(height: 24),
            _buildBreakdownList(),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningsHeader() {
    final data = _currentData;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00B14F), Color(0xFF008C3E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text(
            'Total Earnings',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            '\$${data.totalEarnings.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 48,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${data.tripCount} trips',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildChart() {
    final data = _currentData;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Earnings Trend',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 100,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: Colors.grey.shade800,
                        strokeWidth: 1,
                      );
                    },
                  ),
                  titlesData: FlTitlesData(
                    rightTitles: const AxisTitles(),
                    topTitles: const AxisTitles(),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 44,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            '\$${value.toInt()}',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 10,
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= 0 &&
                              index < data.chartData.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                data.chartData[index].label,
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 10,
                                ),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: data.chartData
                          .asMap()
                          .entries
                          .map(
                            (e) => FlSpot(
                              e.key.toDouble(),
                              e.value.value,
                            ),
                          )
                          .toList(),
                      isCurved: true,
                      color: const Color(0xFF00B14F),
                      barWidth: 3,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: 4,
                            color: const Color(0xFF00B14F),
                            strokeWidth: 2,
                            strokeColor: Colors.white,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: const Color(0xFF00B14F).withAlpha(30),
                      ),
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

  Widget _buildStatsRow() {
    final data = _currentData;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.access_time,
            value: '${data.onlineHours}h',
            label: 'Online',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            icon: Icons.directions_car,
            value: '${data.tripCount}',
            label: 'Trips',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            icon: Icons.check_circle,
            value: '${data.acceptanceRate}%',
            label: 'Acceptance',
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF00B14F), size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBreakdownList() {
    final data = _currentData;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Breakdown',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ...data.breakdown.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: item.isDeduction
                            ? const Color(0xFFFF4444).withAlpha(20)
                            : const Color(0xFF00B14F).withAlpha(20),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        item.icon,
                        size: 18,
                        color: item.isDeduction
                            ? const Color(0xFFFF4444)
                            : const Color(0xFF00B14F),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.label,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                    Text(
                      '${item.isDeduction ? '-' : '+'}\$${item.amount.abs().toStringAsFixed(2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: item.isDeduction
                            ? const Color(0xFFFF4444)
                            : const Color(0xFF00B14F),
                      ),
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

class _EarningsData {
  final double totalEarnings;
  final List<_BreakdownItem> breakdown;
  final List<_ChartDataPoint> chartData;
  final int tripCount;
  final double onlineHours;
  final int acceptanceRate;

  const _EarningsData({
    required this.totalEarnings,
    required this.breakdown,
    required this.chartData,
    required this.tripCount,
    required this.onlineHours,
    required this.acceptanceRate,
  });
}

class _BreakdownItem {
  final String label;
  final double amount;
  final IconData icon;
  final bool isDeduction;

  const _BreakdownItem({
    required this.label,
    required this.amount,
    required this.icon,
    this.isDeduction = false,
  });
}

class _ChartDataPoint {
  final String label;
  final double value;

  const _ChartDataPoint(this.label, this.value);
}
