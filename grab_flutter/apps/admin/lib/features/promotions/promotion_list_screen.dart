import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:data_table_2/data_table_2.dart';

const _adminPrimary = Color(0xFF1A1A2E);

enum PromoStatus { active, upcoming, expired }

class _PromotionRecord {
  final String id;
  final String name;
  final String type;
  final String value;
  final PromoStatus status;
  final int usageCount;
  final int maxUsage;
  final DateTime startDate;
  final DateTime endDate;
  final String targeting;

  const _PromotionRecord({
    required this.id,
    required this.name,
    required this.type,
    required this.value,
    required this.status,
    required this.usageCount,
    required this.maxUsage,
    required this.startDate,
    required this.endDate,
    required this.targeting,
  });
}

final _statusFilterProvider = StateProvider<PromoStatus?>((ref) => null);
final _searchProvider = StateProvider<String>((ref) => '');

final _promotionsProvider = Provider<List<_PromotionRecord>>((ref) {
  return const [
    _PromotionRecord(id: 'p-1', name: 'Hari Raya Special', type: 'Percentage', value: '20%', status: PromoStatus.active, usageCount: 12450, maxUsage: 50000, startDate: null!, endDate: null!, targeting: 'All users'),
    _PromotionRecord(id: 'p-2', name: 'New User Welcome', type: 'Flat', value: '\$5.00', status: PromoStatus.active, usageCount: 8900, maxUsage: 100000, startDate: null!, endDate: null!, targeting: 'New users'),
    _PromotionRecord(id: 'p-3', name: 'Weekend Food Fest', type: 'Percentage', value: '15%', status: PromoStatus.active, usageCount: 3200, maxUsage: 20000, startDate: null!, endDate: null!, targeting: 'Food service'),
    _PromotionRecord(id: 'p-4', name: 'National Day Promo', type: 'Percentage', value: '25%', status: PromoStatus.upcoming, usageCount: 0, maxUsage: 30000, startDate: null!, endDate: null!, targeting: 'All users'),
    _PromotionRecord(id: 'p-5', name: 'Flash Sale Rides', type: 'Flat', value: '\$3.00', status: PromoStatus.upcoming, usageCount: 0, maxUsage: 10000, startDate: null!, endDate: null!, targeting: 'Ride service'),
    _PromotionRecord(id: 'p-6', name: 'CNY Promo', type: 'Percentage', value: '10%', status: PromoStatus.expired, usageCount: 45000, maxUsage: 50000, startDate: null!, endDate: null!, targeting: 'All users'),
    _PromotionRecord(id: 'p-7', name: 'Express Delivery Free', type: 'Free Delivery', value: 'Free', status: PromoStatus.expired, usageCount: 12000, maxUsage: 15000, startDate: null!, endDate: null!, targeting: 'Express service'),
  ];
});

final _filteredPromotionsProvider = Provider<List<_PromotionRecord>>((ref) {
  final promos = ref.watch(_promotionsProvider);
  final status = ref.watch(_statusFilterProvider);
  final query = ref.watch(_searchProvider).toLowerCase();

  return promos.where((p) {
    if (query.isNotEmpty && !p.name.toLowerCase().contains(query)) return false;
    if (status != null && p.status != status) return false;
    return true;
  }).toList();
});

class PromotionListScreen extends ConsumerWidget {
  const PromotionListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = ref.watch(_filteredPromotionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Promotions'),
        automaticallyImplyLeading: false,
        actions: [
          ElevatedButton.icon(
            onPressed: () => context.push('/promotions/new'),
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Create Promotion'),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: () => context.push('/promo-codes'),
            icon: const Icon(Icons.code, size: 16),
            label: const Text('Promo Codes'),
          ),
          const SizedBox(width: 24),
        ],
      ),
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
                      hintText: 'Search promotions...',
                      prefixIcon: Icon(Icons.search),
                      isDense: true,
                    ),
                    onChanged: (v) => ref.read(_searchProvider.notifier).state = v,
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 160,
                  child: DropdownButtonFormField<PromoStatus?>(
                    value: ref.watch(_statusFilterProvider),
                    decoration: const InputDecoration(labelText: 'Status', isDense: true),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All Statuses')),
                      ...PromoStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(s.name))),
                    ],
                    onChanged: (v) => ref.read(_statusFilterProvider.notifier).state = v,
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
                    DataColumn(label: Text('Value')),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Usage')),
                    DataColumn(label: Text('Targeting')),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: filtered.map((p) {
                    return DataRow2(
                      onTap: () => context.push('/promotions/${p.id}'),
                      cells: [
                        DataCell(Text(p.name, style: const TextStyle(fontWeight: FontWeight.w500))),
                        DataCell(Text(p.type)),
                        DataCell(Text(p.value, style: const TextStyle(fontWeight: FontWeight.bold))),
                        DataCell(_PromoStatusChip(status: p.status)),
                        DataCell(Text('${p.usageCount} / ${p.maxUsage}')),
                        DataCell(Text(p.targeting, style: const TextStyle(fontSize: 12))),
                        DataCell(Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(Icons.edit, size: 18), onPressed: () {}),
                            IconButton(icon: const Icon(Icons.delete, size: 18), onPressed: () {}),
                          ],
                        )),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromoStatusChip extends StatelessWidget {
  const _PromoStatusChip({required this.status});
  final PromoStatus status;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (status) {
      PromoStatus.active => (Colors.green, Icons.play_circle),
      PromoStatus.upcoming => (Colors.blue, Icons.schedule),
      PromoStatus.expired => (Colors.grey, Icons.stop_circle),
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
