import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

const _adminPrimary = Color(0xFF1A1A2E);
const _adminAccent = Color(0xFF0F3460);

class _DriverDetail {
  final String id;
  final String name;
  final String type;
  final String status;
  final String email;
  final String phone;
  final double rating;
  final int totalTrips;
  final double earnings;
  final double acceptanceRate;
  final double cancellationRate;
  final String vehicleType;
  final String vehiclePlate;
  final List<_DocumentRecord> documents;
  final List<_TripRecord> recentTrips;
  final List<_EarningsEntry> weeklyEarnings;

  const _DriverDetail({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    required this.email,
    required this.phone,
    required this.rating,
    required this.totalTrips,
    required this.earnings,
    required this.acceptanceRate,
    required this.cancellationRate,
    required this.vehicleType,
    required this.vehiclePlate,
    required this.documents,
    required this.recentTrips,
    required this.weeklyEarnings,
  });
}

class _DocumentRecord {
  final String name;
  final String status;
  final DateTime? expiryDate;

  const _DocumentRecord({
    required this.name,
    required this.status,
    this.expiryDate,
  });
}

class _TripRecord {
  final String tripId;
  final String service;
  final String passenger;
  final double amount;
  final double rating;
  final DateTime date;

  const _TripRecord({
    required this.tripId,
    required this.service,
    required this.passenger,
    required this.amount,
    required this.rating,
    required this.date,
  });
}

class _EarningsEntry {
  final String day;
  final double amount;

  const _EarningsEntry(this.day, this.amount);
}

final _driverDetailProvider = Provider.family<_DriverDetail, String>((ref, id) {
  return _DriverDetail(
    id: id,
    name: 'Ahmad Razali',
    type: 'ride',
    status: 'active',
    email: 'ahmad.r@email.com',
    phone: '+60 12-345-6789',
    rating: 4.85,
    totalTrips: 3420,
    earnings: 87500.00,
    acceptanceRate: 92.5,
    cancellationRate: 1.2,
    vehicleType: 'Pervi Myvi 2023',
    vehiclePlate: 'WXY 1234',
    documents: const [
      _DocumentRecord(name: 'Driving License', status: 'verified', expiryDate: null),
      _DocumentRecord(name: 'Vehicle Registration', status: 'verified', expiryDate: null),
      _DocumentRecord(name: 'Insurance', status: 'expiring', expiryDate: null),
      _DocumentRecord(name: 'Background Check', status: 'verified', expiryDate: null),
    ],
    recentTrips: [
      _TripRecord(tripId: 'TRP-9041', service: 'Ride', passenger: 'Alice J.', amount: 18.50, rating: 5.0, date: DateTime.now().subtract(const Duration(hours: 1))),
      _TripRecord(tripId: 'TRP-9040', service: 'Ride', passenger: 'Bob W.', amount: 24.00, rating: 4.0, date: DateTime.now().subtract(const Duration(hours: 3))),
      _TripRecord(tripId: 'TRP-9039', service: 'Ride', passenger: 'Carol D.', amount: 12.75, rating: 5.0, date: DateTime.now().subtract(const Duration(hours: 5))),
      _TripRecord(tripId: 'TRP-9038', service: 'Food', passenger: 'David L.', amount: 8.50, rating: 4.5, date: DateTime.now().subtract(const Duration(hours: 7))),
    ],
    weeklyEarnings: const [
      _EarningsEntry('Mon', 180), _EarningsEntry('Tue', 220),
      _EarningsEntry('Wed', 195), _EarningsEntry('Thu', 260),
      _EarningsEntry('Fri', 310), _EarningsEntry('Sat', 380),
      _EarningsEntry('Sun', 290),
    ],
  );
});

class DriverDetailScreen extends ConsumerWidget {
  const DriverDetailScreen({super.key, required this.driverId});

  final String driverId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final driver = ref.watch(_driverDetailProvider(driverId));

    return Scaffold(
      appBar: AppBar(
        title: Text(driver.name),
        actions: [
          PopupMenuButton<String>(
            onSelected: (action) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Action: $action')));
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'approve', child: Text('Approve Driver')),
              const PopupMenuItem(value: 'reject', child: Text('Reject Application')),
              const PopupMenuItem(value: 'review_docs', child: Text('Review Documents')),
              const PopupMenuItem(value: 'suspend', child: Text('Suspend Driver')),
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
            _DriverProfileCard(driver: driver),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: _DocumentsCard(driver: driver)),
                const SizedBox(width: 24),
                Expanded(flex: 3, child: _TripsCard(driver: driver)),
              ],
            ),
            const SizedBox(height: 24),
            _EarningsChartCard(driver: driver),
          ],
        ),
      ),
    );
  }
}

class _DriverProfileCard extends StatelessWidget {
  const _DriverProfileCard({required this.driver});
  final _DriverDetail driver;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.green,
              child: Text(driver.name[0], style: const TextStyle(fontSize: 28, color: Colors.white)),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(driver.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 24,
                    runSpacing: 8,
                    children: [
                      _InfoItem(icon: Icons.email, text: driver.email),
                      _InfoItem(icon: Icons.phone, text: driver.phone),
                      _InfoItem(icon: Icons.directions_car, text: '${driver.vehicleType} (${driver.vehiclePlate})'),
                    ],
                  ),
                ],
              ),
            ),
            Row(
              children: [
                _StatBox(label: 'Trips', value: '${driver.totalTrips}'),
                const SizedBox(width: 8),
                _StatBox(label: 'Earnings', value: '\$${(driver.earnings / 1000).toStringAsFixed(1)}K'),
                const SizedBox(width: 8),
                _StatBox(label: 'Rating', value: driver.rating.toStringAsFixed(2)),
                const SizedBox(width: 8),
                _StatBox(label: 'Accept Rate', value: '${driver.acceptanceRate}%'),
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
      decoration: BoxDecoration(color: const Color(0xFFF5F6FA), borderRadius: BorderRadius.circular(8)),
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 11)),
        ],
      ),
    );
  }
}

class _DocumentsCard extends StatelessWidget {
  const _DocumentsCard({required this.driver});
  final _DriverDetail driver;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Documents', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...driver.documents.map((doc) {
              final (color, icon) = switch (doc.status) {
                'verified' => (Colors.green, Icons.verified),
                'pending' => (Colors.orange, Icons.pending),
                'expiring' => (Colors.red, Icons.warning),
                'rejected' => (Colors.red, Icons.cancel),
                _ => (Colors.grey, Icons.help),
              };
              return ListTile(
                dense: true,
                leading: Icon(icon, color: color, size: 20),
                title: Text(doc.name, style: const TextStyle(fontSize: 13)),
                trailing: doc.status == 'pending'
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(
                            onPressed: () {},
                            child: const Text('Approve', style: TextStyle(fontSize: 12)),
                          ),
                          TextButton(
                            onPressed: () {},
                            child: const Text('Reject', style: TextStyle(fontSize: 12, color: Colors.red)),
                          ),
                        ],
                      )
                    : Text(doc.status, style: TextStyle(color: color, fontSize: 12)),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _TripsCard extends StatelessWidget {
  const _TripsCard({required this.driver});
  final _DriverDetail driver;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Recent Trips', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(1.5),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1.2),
                3: FlexColumnWidth(1),
                4: FlexColumnWidth(1),
                5: FlexColumnWidth(1.5),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(color: Colors.grey[100]),
                  children: const [
                    _TableHeader('Trip ID'),
                    _TableHeader('Service'),
                    _TableHeader('Passenger'),
                    _TableHeader('Amount'),
                    _TableHeader('Rating'),
                    _TableHeader('Date'),
                  ],
                ),
                ...driver.recentTrips.map((t) => TableRow(children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(t.tripId, style: const TextStyle(fontWeight: FontWeight.w500)),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(t.service),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(t.passenger),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text('\$${t.amount.toStringAsFixed(2)}'),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star, size: 14, color: Colors.amber),
                            Text(t.rating.toStringAsFixed(1)),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text('${t.date.day}/${t.date.month}'),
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

class _EarningsChartCard extends StatelessWidget {
  const _EarningsChartCard({required this.driver});
  final _DriverDetail driver;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Weekly Earnings', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (v, _) => Text('\$${v.toInt()}', style: const TextStyle(fontSize: 10)),
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, _) {
                          final idx = v.toInt();
                          if (idx >= 0 && idx < driver.weeklyEarnings.length) {
                            return Text(driver.weeklyEarnings[idx].day, style: const TextStyle(fontSize: 10));
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                  barGroups: List.generate(driver.weeklyEarnings.length, (i) {
                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: driver.weeklyEarnings[i].amount,
                          color: Colors.green.withOpacity(0.8),
                          width: 28,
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
