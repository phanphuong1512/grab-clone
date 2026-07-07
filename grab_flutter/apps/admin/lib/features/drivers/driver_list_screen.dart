import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:data_table_2/data_table_2.dart';

const _adminPrimary = Color(0xFF1A1A2E);

enum DriverType { ride, food, express }
enum DriverStatus { active, offline, suspended, pending }

class _DriverRecord {
  final String id;
  final String name;
  final DriverType type;
  final DriverStatus status;
  final double rating;
  final int totalTrips;
  final double earnings;
  final String vehicle;
  final double acceptanceRate;

  const _DriverRecord({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    required this.rating,
    required this.totalTrips,
    required this.earnings,
    required this.vehicle,
    required this.acceptanceRate,
  });
}

final _searchProvider = StateProvider<String>((ref) => '');
final _typeFilterProvider = StateProvider<DriverType?>((ref) => null);
final _statusFilterProvider = StateProvider<DriverStatus?>((ref) => null);
final _pageProvider = StateProvider<int>((ref) => 0);

final _driversProvider = Provider<List<_DriverRecord>>((ref) {
  final names = [
    'Ahmad Razali', 'Lim Wei Jie', 'Priya Nair', 'Tan Mei Ling',
    'Mohd Faiz', 'Sarah Chen', 'Kumar Raj', 'Nurul Aisyah',
    'David Wong', 'Fatimah Hassan', 'James Lee', 'Siti Rohani',
    'Chong Kah Hoe', 'Aisha Begum', 'Ryan Ng', 'Zarina Ibrahim',
  ];
  final vehicles = [
    'Pervi Myvi', 'Honda City', 'Toyota Vios', 'Proton Saga',
    'Honda EX5', 'Yamaha NVX', 'Perodua Axia', 'Proton X70',
  ];
  return List.generate(16, (i) {
    return _DriverRecord(
      id: 'drv-${i + 1}',
      name: names[i],
      type: DriverType.values[i % 3],
      status: DriverStatus.values[i % 4],
      rating: 3.5 + (i % 15) / 10.0,
      totalTrips: 100 + i * 87,
      earnings: 5000 + i * 2100.0,
      vehicle: vehicles[i % vehicles.length],
      acceptanceRate: 75 + (i % 25).toDouble(),
    );
  });
});

final _filteredDriversProvider = Provider<List<_DriverRecord>>((ref) {
  final drivers = ref.watch(_driversProvider);
  final query = ref.watch(_searchProvider).toLowerCase();
  final type = ref.watch(_typeFilterProvider);
  final status = ref.watch(_statusFilterProvider);

  return drivers.where((d) {
    if (query.isNotEmpty && !d.name.toLowerCase().contains(query)) return false;
    if (type != null && d.type != type) return false;
    if (status != null && d.status != status) return false;
    return true;
  }).toList();
});

class DriverListScreen extends ConsumerWidget {
  const DriverListScreen({super.key});

  static const _rowsPerPage = 15;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = ref.watch(_filteredDriversProvider);
    final currentPage = ref.watch(_pageProvider);
    final totalPages = (filtered.length / _rowsPerPage).ceil();
    final pageData = filtered.skip(currentPage * _rowsPerPage).take(_rowsPerPage).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Drivers'), automaticallyImplyLeading: false),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search drivers...',
                      prefixIcon: Icon(Icons.search),
                      isDense: true,
                    ),
                    onChanged: (v) {
                      ref.read(_searchProvider.notifier).state = v;
                      ref.read(_pageProvider.notifier).state = 0;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 160,
                  child: DropdownButtonFormField<DriverType?>(
                    value: ref.watch(_typeFilterProvider),
                    decoration: const InputDecoration(labelText: 'Type', isDense: true),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All Types')),
                      ...DriverType.values.map((t) => DropdownMenuItem(value: t, child: Text(t.name))),
                    ],
                    onChanged: (v) {
                      ref.read(_typeFilterProvider.notifier).state = v;
                      ref.read(_pageProvider.notifier).state = 0;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 160,
                  child: DropdownButtonFormField<DriverStatus?>(
                    value: ref.watch(_statusFilterProvider),
                    decoration: const InputDecoration(labelText: 'Status', isDense: true),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All Statuses')),
                      ...DriverStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(s.name))),
                    ],
                    onChanged: (v) {
                      ref.read(_statusFilterProvider.notifier).state = v;
                      ref.read(_pageProvider.notifier).state = 0;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 100,
                  child: DropdownButtonFormField<double?>(
                    value: null,
                    decoration: const InputDecoration(labelText: 'Rating', isDense: true),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('Any')),
                      DropdownMenuItem(value: 4.0, child: Text('4.0+')),
                      DropdownMenuItem(value: 4.5, child: Text('4.5+')),
                      DropdownMenuItem(value: 3.0, child: Text('3.0+')),
                    ],
                    onChanged: (_) {},
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: DataTable2(
                  columnSpacing: 16,
                  horizontalMargin: 16,
                  minWidth: 1000,
                  headingRowHeight: 48,
                  dataRowHeight: 56,
                  columns: const [
                    DataColumn2(label: Text('Name'), size: ColumnSize.L),
                    DataColumn(label: Text('Type')),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Vehicle')),
                    DataColumn(label: Text('Rating'), numeric: true),
                    DataColumn(label: Text('Trips'), numeric: true),
                    DataColumn(label: Text('Acceptance'), numeric: true),
                    DataColumn(label: Text('Earnings'), numeric: true),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: pageData.map((d) {
                    return DataRow2(
                      onTap: () => context.push('/drivers/${d.id}'),
                      cells: [
                        DataCell(Text(d.name, style: const TextStyle(fontWeight: FontWeight.w500))),
                        DataCell(_DriverTypeChip(type: d.type)),
                        DataCell(_DriverStatusChip(status: d.status)),
                        DataCell(Text(d.vehicle, style: const TextStyle(fontSize: 12))),
                        DataCell(Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star, size: 14, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text(d.rating.toStringAsFixed(1)),
                          ],
                        )),
                        DataCell(Text('${d.totalTrips}')),
                        DataCell(Text('${d.acceptanceRate.toStringAsFixed(0)}%')),
                        DataCell(Text('\$${d.earnings.toStringAsFixed(0)}')),
                        DataCell(Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.visibility, size: 18),
                              onPressed: () => context.push('/drivers/${d.id}'),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, size: 18),
                              onPressed: () {},
                            ),
                          ],
                        )),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${filtered.length} drivers', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: currentPage > 0
                            ? () => ref.read(_pageProvider.notifier).state = currentPage - 1
                            : null,
                      ),
                      Text('Page ${currentPage + 1} of ${totalPages.clamp(1, 999)}'),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: currentPage < totalPages - 1
                            ? () => ref.read(_pageProvider.notifier).state = currentPage + 1
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DriverTypeChip extends StatelessWidget {
  const _DriverTypeChip({required this.type});
  final DriverType type;

  @override
  Widget build(BuildContext context) {
    final color = switch (type) {
      DriverType.ride => Colors.green,
      DriverType.food => Colors.orange,
      DriverType.express => Colors.blue,
    };
    return Chip(
      label: Text(type.name, style: const TextStyle(fontSize: 11)),
      backgroundColor: color.withOpacity(0.1),
      side: BorderSide(color: color.withOpacity(0.3)),
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

class _DriverStatusChip extends StatelessWidget {
  const _DriverStatusChip({required this.status});
  final DriverStatus status;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (status) {
      DriverStatus.active => (Colors.green, Icons.check_circle),
      DriverStatus.offline => (Colors.grey, Icons.cloud_off),
      DriverStatus.suspended => (Colors.red, Icons.pause_circle),
      DriverStatus.pending => (Colors.orange, Icons.hourglass_top),
    };
    return Chip(
      avatar: Icon(icon, size: 14, color: color),
      label: Text(status.name, style: const TextStyle(fontSize: 11)),
      backgroundColor: color.withOpacity(0.1),
      side: BorderSide(color: color.withOpacity(0.3)),
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
