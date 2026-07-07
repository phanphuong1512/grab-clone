import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:data_table_2/data_table_2.dart';

const _adminPrimary = Color(0xFF1A1A2E);

enum AuditSeverity { info, warning, critical }

class _AuditEntry {
  final String id;
  final String action;
  final String actor;
  final String target;
  final AuditSeverity severity;
  final String ipAddress;
  final DateTime timestamp;
  final String details;

  const _AuditEntry({
    required this.id,
    required this.action,
    required this.actor,
    required this.target,
    required this.severity,
    required this.ipAddress,
    required this.timestamp,
    required this.details,
  });
}

final _searchProvider = StateProvider<String>((ref) => '');
final _severityFilterProvider = StateProvider<AuditSeverity?>((ref) => null);
final _pageProvider = StateProvider<int>((ref) => 0);

final _auditLogProvider = Provider<List<_AuditEntry>>((ref) {
  final now = DateTime.now();
  return [
    _AuditEntry(id: 'a-1', action: 'User Suspended', actor: 'admin@grab.com', target: 'user-42', severity: AuditSeverity.warning, ipAddress: '192.168.1.100', timestamp: now.subtract(const Duration(minutes: 15)), details: 'Suspended for TOS violation'),
    _AuditEntry(id: 'a-2', action: 'Commission Updated', actor: 'admin@grab.com', target: 'Food Commission', severity: AuditSeverity.info, ipAddress: '192.168.1.100', timestamp: now.subtract(const Duration(hours: 1)), details: 'Changed from 12% to 15%'),
    _AuditEntry(id: 'a-3', action: 'Refund Issued', actor: 'agent-a@grab.com', target: 'Order #10042', severity: AuditSeverity.warning, ipAddress: '192.168.1.105', timestamp: now.subtract(const Duration(hours: 2)), details: 'Full refund: \$32.50'),
    _AuditEntry(id: 'a-4', action: 'Promotion Created', actor: 'admin@grab.com', target: 'Hari Raya Special', severity: AuditSeverity.info, ipAddress: '192.168.1.100', timestamp: now.subtract(const Duration(hours: 5)), details: '20% off, max 50k uses'),
    _AuditEntry(id: 'a-5', action: 'Driver Banned', actor: 'admin@grab.com', target: 'driver-18', severity: AuditSeverity.critical, ipAddress: '192.168.1.100', timestamp: now.subtract(const Duration(hours: 8)), details: 'Multiple fraud reports'),
    _AuditEntry(id: 'a-6', action: 'Zone Created', actor: 'admin@grab.com', target: 'KLIA Zone', severity: AuditSeverity.info, ipAddress: '192.168.1.100', timestamp: now.subtract(const Duration(days: 1)), details: '1.5x pricing multiplier'),
    _AuditEntry(id: 'a-7', action: 'Service Disabled', actor: 'admin@grab.com', target: 'Hotel Service', severity: AuditSeverity.warning, ipAddress: '192.168.1.100', timestamp: now.subtract(const Duration(days: 1, hours: 4)), details: 'Temporarily disabled for maintenance'),
    _AuditEntry(id: 'a-8', action: 'Merchant Approved', actor: 'agent-b@grab.com', target: 'merchant-99', severity: AuditSeverity.info, ipAddress: '192.168.1.108', timestamp: now.subtract(const Duration(days: 2)), details: 'Korean BBQ House approved'),
    _AuditEntry(id: 'a-9', action: 'Password Reset', actor: 'admin@grab.com', target: 'agent-a@grab.com', severity: AuditSeverity.warning, ipAddress: '192.168.1.100', timestamp: now.subtract(const Duration(days: 3)), details: 'Admin password reset'),
    _AuditEntry(id: 'a-10', action: 'Bulk Export', actor: 'admin@grab.com', target: 'User Data', severity: AuditSeverity.critical, ipAddress: '192.168.1.100', timestamp: now.subtract(const Duration(days: 5)), details: 'Exported 142k user records'),
  ];
});

final _filteredAuditProvider = Provider<List<_AuditEntry>>((ref) {
  final entries = ref.watch(_auditLogProvider);
  final query = ref.watch(_searchProvider).toLowerCase();
  final severity = ref.watch(_severityFilterProvider);

  return entries.where((e) {
    if (query.isNotEmpty &&
        !e.action.toLowerCase().contains(query) &&
        !e.actor.toLowerCase().contains(query) &&
        !e.target.toLowerCase().contains(query)) {
      return false;
    }
    if (severity != null && e.severity != severity) return false;
    return true;
  }).toList();
});

class AuditLogScreen extends ConsumerWidget {
  const AuditLogScreen({super.key});

  static const _rowsPerPage = 15;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = ref.watch(_filteredAuditProvider);
    final currentPage = ref.watch(_pageProvider);
    final totalPages = (filtered.length / _rowsPerPage).ceil();
    final pageData = filtered.skip(currentPage * _rowsPerPage).take(_rowsPerPage).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Audit Log'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(icon: const Icon(Icons.download), onPressed: () {}, tooltip: 'Export'),
          const SizedBox(width: 16),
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
                      hintText: 'Search audit log...',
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
                  child: DropdownButtonFormField<AuditSeverity?>(
                    value: ref.watch(_severityFilterProvider),
                    decoration: const InputDecoration(labelText: 'Severity', isDense: true),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All Severities')),
                      ...AuditSeverity.values.map((s) => DropdownMenuItem(value: s, child: Text(s.name))),
                    ],
                    onChanged: (v) {
                      ref.read(_severityFilterProvider.notifier).state = v;
                      ref.read(_pageProvider.notifier).state = 0;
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
                  minWidth: 1100,
                  headingRowHeight: 48,
                  dataRowHeight: 56,
                  columns: const [
                    DataColumn(label: Text('Severity')),
                    DataColumn2(label: Text('Action'), size: ColumnSize.L),
                    DataColumn2(label: Text('Actor'), size: ColumnSize.L),
                    DataColumn2(label: Text('Target'), size: ColumnSize.L),
                    DataColumn(label: Text('IP Address')),
                    DataColumn(label: Text('Timestamp')),
                    DataColumn(label: Text('Details')),
                  ],
                  rows: pageData.map((entry) {
                    final timeAgo = _getTimeAgo(entry.timestamp);
                    return DataRow(cells: [
                      DataCell(_SeverityIndicator(severity: entry.severity)),
                      DataCell(Text(entry.action, style: const TextStyle(fontWeight: FontWeight.w500))),
                      DataCell(Text(entry.actor, style: const TextStyle(fontSize: 12))),
                      DataCell(Text(entry.target, style: const TextStyle(fontSize: 12))),
                      DataCell(Text(entry.ipAddress, style: const TextStyle(fontFamily: 'monospace', fontSize: 11))),
                      DataCell(Text(timeAgo, style: const TextStyle(fontSize: 12))),
                      DataCell(Tooltip(
                        message: entry.details,
                        child: Text(
                          entry.details,
                          style: const TextStyle(fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      )),
                    ]);
                  }).toList(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${filtered.length} entries', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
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

class _SeverityIndicator extends StatelessWidget {
  const _SeverityIndicator({required this.severity});
  final AuditSeverity severity;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (severity) {
      AuditSeverity.info => (Colors.blue, Icons.info),
      AuditSeverity.warning => (Colors.orange, Icons.warning),
      AuditSeverity.critical => (Colors.red, Icons.error),
    };
    return Icon(icon, color: color, size: 18);
  }
}

String _getTimeAgo(DateTime timestamp) {
  final diff = DateTime.now().difference(timestamp);
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  return '${diff.inDays}d ago';
}
