import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:data_table_2/data_table_2.dart';

const _adminPrimary = Color(0xFF1A1A2E);

enum TicketStatus { open, inProgress, resolved, escalated }
enum TicketPriority { low, medium, high, critical }

class _TicketRecord {
  final String id;
  final String subject;
  final String customer;
  final String service;
  final TicketStatus status;
  final TicketPriority priority;
  final DateTime createdAt;
  final String? assignee;

  const _TicketRecord({
    required this.id,
    required this.subject,
    required this.customer,
    required this.service,
    required this.status,
    required this.priority,
    required this.createdAt,
    this.assignee,
  });
}

final _statusFilterProvider = StateProvider<TicketStatus?>((ref) => null);
final _priorityFilterProvider = StateProvider<TicketPriority?>((ref) => null);
final _searchProvider = StateProvider<String>((ref) => '');

final _ticketsProvider = Provider<List<_TicketRecord>>((ref) {
  final now = DateTime.now();
  return [
    _TicketRecord(id: 't-1', subject: 'Missing items in food order', customer: 'Alice J.', service: 'Food', status: TicketStatus.open, priority: TicketPriority.high, createdAt: now.subtract(const Duration(minutes: 30))),
    _TicketRecord(id: 't-2', subject: 'Driver was rude and unprofessional', customer: 'Bob W.', service: 'Ride', status: TicketStatus.escalated, priority: TicketPriority.critical, createdAt: now.subtract(const Duration(hours: 2)), assignee: 'Support Lead'),
    _TicketRecord(id: 't-3', subject: 'Charged twice for same ride', customer: 'Carol D.', service: 'Ride', status: TicketStatus.inProgress, priority: TicketPriority.high, createdAt: now.subtract(const Duration(hours: 4)), assignee: 'Agent A'),
    _TicketRecord(id: 't-4', subject: 'Wrong item delivered', customer: 'David L.', service: 'Mart', status: TicketStatus.open, priority: TicketPriority.medium, createdAt: now.subtract(const Duration(hours: 5))),
    _TicketRecord(id: 't-5', subject: 'Hotel room not as described', customer: 'Eva M.', service: 'Hotel', status: TicketStatus.inProgress, priority: TicketPriority.medium, createdAt: now.subtract(const Duration(hours: 8)), assignee: 'Agent B'),
    _TicketRecord(id: 't-6', subject: 'Package damaged during delivery', customer: 'Frank B.', service: 'Express', status: TicketStatus.resolved, priority: TicketPriority.low, createdAt: now.subtract(const Duration(days: 1)), assignee: 'Agent A'),
    _TicketRecord(id: 't-7', subject: 'Promo code not working', customer: 'Grace K.', service: 'Food', status: TicketStatus.resolved, priority: TicketPriority.low, createdAt: now.subtract(const Duration(days: 1, hours: 3))),
    _TicketRecord(id: 't-8', subject: 'Overcharged for express delivery', customer: 'Henry T.', service: 'Express', status: TicketStatus.open, priority: TicketPriority.high, createdAt: now.subtract(const Duration(hours: 1))),
  ];
});

final _filteredTicketsProvider = Provider<List<_TicketRecord>>((ref) {
  final tickets = ref.watch(_ticketsProvider);
  final status = ref.watch(_statusFilterProvider);
  final priority = ref.watch(_priorityFilterProvider);
  final query = ref.watch(_searchProvider).toLowerCase();

  return tickets.where((t) {
    if (query.isNotEmpty && !t.subject.toLowerCase().contains(query) && !t.customer.toLowerCase().contains(query)) return false;
    if (status != null && t.status != status) return false;
    if (priority != null && t.priority != priority) return false;
    return true;
  }).toList();
});

class TicketListScreen extends ConsumerWidget {
  const TicketListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = ref.watch(_filteredTicketsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Support Tickets'), automaticallyImplyLeading: false),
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
                      hintText: 'Search tickets...',
                      prefixIcon: Icon(Icons.search),
                      isDense: true,
                    ),
                    onChanged: (v) => ref.read(_searchProvider.notifier).state = v,
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 150,
                  child: DropdownButtonFormField<TicketStatus?>(
                    value: ref.watch(_statusFilterProvider),
                    decoration: const InputDecoration(labelText: 'Status', isDense: true),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All Statuses')),
                      ...TicketStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(s.name))),
                    ],
                    onChanged: (v) => ref.read(_statusFilterProvider.notifier).state = v,
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 150,
                  child: DropdownButtonFormField<TicketPriority?>(
                    value: ref.watch(_priorityFilterProvider),
                    decoration: const InputDecoration(labelText: 'Priority', isDense: true),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All Priorities')),
                      ...TicketPriority.values.map((p) => DropdownMenuItem(value: p, child: Text(p.name))),
                    ],
                    onChanged: (v) => ref.read(_priorityFilterProvider.notifier).state = v,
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
                    DataColumn2(label: Text('Subject'), size: ColumnSize.L),
                    DataColumn(label: Text('Customer')),
                    DataColumn(label: Text('Service')),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Priority')),
                    DataColumn(label: Text('Assignee')),
                    DataColumn(label: Text('Created')),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: filtered.map((t) {
                    final minutesAgo = DateTime.now().difference(t.createdAt).inMinutes;
                    final timeAgo = minutesAgo < 60 ? '${minutesAgo}m ago' : '${(minutesAgo / 60).floor()}h ago';

                    return DataRow2(
                      onTap: () => context.push('/support/${t.id}'),
                      cells: [
                        DataCell(Text(t.subject, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13))),
                        DataCell(Text(t.customer)),
                        DataCell(Text(t.service)),
                        DataCell(_TicketStatusChip(status: t.status)),
                        DataCell(_PriorityChip(priority: t.priority)),
                        DataCell(Text(t.assignee ?? 'Unassigned', style: TextStyle(
                          color: t.assignee == null ? Colors.red : Colors.grey[700],
                          fontSize: 12,
                        ))),
                        DataCell(Text(timeAgo, style: const TextStyle(fontSize: 12))),
                        DataCell(IconButton(
                          icon: const Icon(Icons.visibility, size: 18),
                          onPressed: () => context.push('/support/${t.id}'),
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

class _TicketStatusChip extends StatelessWidget {
  const _TicketStatusChip({required this.status});
  final TicketStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      TicketStatus.open => Colors.blue,
      TicketStatus.inProgress => Colors.orange,
      TicketStatus.resolved => Colors.green,
      TicketStatus.escalated => Colors.red,
    };
    return Chip(
      label: Text(status.name, style: const TextStyle(fontSize: 11)),
      backgroundColor: color.withOpacity(0.1),
      side: BorderSide(color: color.withOpacity(0.3)),
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

class _PriorityChip extends StatelessWidget {
  const _PriorityChip({required this.priority});
  final TicketPriority priority;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (priority) {
      TicketPriority.low => (Colors.grey, Icons.arrow_downward),
      TicketPriority.medium => (Colors.blue, Icons.remove),
      TicketPriority.high => (Colors.orange, Icons.arrow_upward),
      TicketPriority.critical => (Colors.red, Icons.priority_high),
    };
    return Chip(
      avatar: Icon(icon, size: 12, color: color),
      label: Text(priority.name, style: const TextStyle(fontSize: 11)),
      backgroundColor: color.withOpacity(0.1),
      side: BorderSide(color: color.withOpacity(0.3)),
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
