import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:data_table_2/data_table_2.dart';

const _adminPrimary = Color(0xFF1A1A2E);

enum MerchantType { restaurant, hotel, mart, service }
enum MerchantStatus { active, pending, suspended, rejected }

class _MerchantRecord {
  final String id;
  final String name;
  final MerchantType type;
  final MerchantStatus status;
  final String location;
  final double rating;
  final int totalOrders;
  final double revenue;
  final DateTime joinDate;

  const _MerchantRecord({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    required this.location,
    required this.rating,
    required this.totalOrders,
    required this.revenue,
    required this.joinDate,
  });
}

final _searchQueryProvider = StateProvider<String>((ref) => '');
final _typeFilterProvider = StateProvider<MerchantType?>((ref) => null);
final _statusFilterProvider = StateProvider<MerchantStatus?>((ref) => null);
final _currentPageProvider = StateProvider<int>((ref) => 0);

final _merchantsProvider = Provider<List<_MerchantRecord>>((ref) {
  final names = [
    'Nasi Lemak House', 'Sushi Zen', 'Burger Palace', 'Mamak Corner',
    'Pizza Roma', 'Thai Basil', 'Korean BBQ House', 'Dim Sum Garden',
    'Taco Fiesta', 'Curry Leaf', 'Noodle Station', 'Seafood Paradise',
    'Hotel Majestic', 'Budget Inn KL', 'Grand Hyatt', 'Marina Suites',
    'GrabMart Central', 'Fresh Market', 'Pharmacy Plus', 'Tech Store',
  ];
  return List.generate(20, (i) {
    final types = MerchantType.values;
    final statuses = MerchantStatus.values;
    return _MerchantRecord(
      id: 'mch-${i + 1}',
      name: names[i],
      type: types[i % types.length],
      status: statuses[i % 4 == 0 ? 1 : (i % 6 == 0 ? 2 : 0)],
      location: ['Kuala Lumpur', 'Singapore', 'Bangkok', 'Jakarta'][i % 4],
      rating: 3.5 + (i % 15) / 10.0,
      totalOrders: 500 + i * 73,
      revenue: 15000 + i * 3200.0,
      joinDate: DateTime.now().subtract(Duration(days: i * 30)),
    );
  });
});

final _filteredMerchantsProvider = Provider<List<_MerchantRecord>>((ref) {
  final merchants = ref.watch(_merchantsProvider);
  final query = ref.watch(_searchQueryProvider).toLowerCase();
  final type = ref.watch(_typeFilterProvider);
  final status = ref.watch(_statusFilterProvider);

  return merchants.where((m) {
    if (query.isNotEmpty && !m.name.toLowerCase().contains(query)) return false;
    if (type != null && m.type != type) return false;
    if (status != null && m.status != status) return false;
    return true;
  }).toList();
});

class MerchantListScreen extends ConsumerWidget {
  const MerchantListScreen({super.key});

  static const _rowsPerPage = 15;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = ref.watch(_filteredMerchantsProvider);
    final currentPage = ref.watch(_currentPageProvider);
    final totalPages = (filtered.length / _rowsPerPage).ceil();
    final pageData = filtered.skip(currentPage * _rowsPerPage).take(_rowsPerPage).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Merchants'), automaticallyImplyLeading: false),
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
                      hintText: 'Search merchants...',
                      prefixIcon: Icon(Icons.search),
                      isDense: true,
                    ),
                    onChanged: (v) {
                      ref.read(_searchQueryProvider.notifier).state = v;
                      ref.read(_currentPageProvider.notifier).state = 0;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 160,
                  child: DropdownButtonFormField<MerchantType?>(
                    value: ref.watch(_typeFilterProvider),
                    decoration: const InputDecoration(labelText: 'Type', isDense: true),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All Types')),
                      ...MerchantType.values.map((t) => DropdownMenuItem(
                            value: t,
                            child: Text(t.name),
                          )),
                    ],
                    onChanged: (v) {
                      ref.read(_typeFilterProvider.notifier).state = v;
                      ref.read(_currentPageProvider.notifier).state = 0;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 160,
                  child: DropdownButtonFormField<MerchantStatus?>(
                    value: ref.watch(_statusFilterProvider),
                    decoration: const InputDecoration(labelText: 'Status', isDense: true),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All Statuses')),
                      ...MerchantStatus.values.map((s) => DropdownMenuItem(
                            value: s,
                            child: Text(s.name),
                          )),
                    ],
                    onChanged: (v) {
                      ref.read(_statusFilterProvider.notifier).state = v;
                      ref.read(_currentPageProvider.notifier).state = 0;
                    },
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
                    DataColumn(label: Text('Location')),
                    DataColumn(label: Text('Rating'), numeric: true),
                    DataColumn(label: Text('Orders'), numeric: true),
                    DataColumn(label: Text('Revenue'), numeric: true),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: pageData.map((m) {
                    return DataRow2(
                      onTap: () => context.push('/merchants/${m.id}'),
                      cells: [
                        DataCell(Text(m.name, style: const TextStyle(fontWeight: FontWeight.w500))),
                        DataCell(_TypeChip(type: m.type)),
                        DataCell(_StatusChip(status: m.status)),
                        DataCell(Text(m.location)),
                        DataCell(Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star, size: 14, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text(m.rating.toStringAsFixed(1)),
                          ],
                        )),
                        DataCell(Text('${m.totalOrders}')),
                        DataCell(Text('\$${m.revenue.toStringAsFixed(0)}')),
                        DataCell(IconButton(
                          icon: const Icon(Icons.visibility, size: 18),
                          onPressed: () => context.push('/merchants/${m.id}'),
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
                  Text('${filtered.length} merchants', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: currentPage > 0
                            ? () => ref.read(_currentPageProvider.notifier).state = currentPage - 1
                            : null,
                      ),
                      Text('Page ${currentPage + 1} of ${totalPages.clamp(1, 999)}'),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: currentPage < totalPages - 1
                            ? () => ref.read(_currentPageProvider.notifier).state = currentPage + 1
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

class _TypeChip extends StatelessWidget {
  const _TypeChip({required this.type});
  final MerchantType type;

  @override
  Widget build(BuildContext context) {
    final color = switch (type) {
      MerchantType.restaurant => Colors.orange,
      MerchantType.hotel => Colors.indigo,
      MerchantType.mart => Colors.purple,
      MerchantType.service => Colors.teal,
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

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final MerchantStatus status;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (status) {
      MerchantStatus.active => (Colors.green, Icons.check_circle),
      MerchantStatus.pending => (Colors.orange, Icons.hourglass_top),
      MerchantStatus.suspended => (Colors.red, Icons.pause_circle),
      MerchantStatus.rejected => (Colors.grey, Icons.cancel),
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
