import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:data_table_2/data_table_2.dart';

const _adminPrimary = Color(0xFF1A1A2E);

enum UserRole { customer, driver, merchant, admin }
enum UserStatus { active, suspended, banned }

class _UserRecord {
  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final UserStatus status;
  final DateTime joinDate;
  final int orders;
  final double rating;

  const _UserRecord({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.status,
    required this.joinDate,
    required this.orders,
    required this.rating,
  });
}

final _searchQueryProvider = StateProvider<String>((ref) => '');
final _roleFilterProvider = StateProvider<UserRole?>((ref) => null);
final _statusFilterProvider = StateProvider<UserStatus?>((ref) => null);
final _currentPageProvider = StateProvider<int>((ref) => 0);

final _usersProvider = Provider<List<_UserRecord>>((ref) {
  return List.generate(50, (i) {
    final roles = UserRole.values;
    final statuses = UserStatus.values;
    return _UserRecord(
      id: 'usr-${i + 1}',
      name: 'User ${String.fromCharCode(65 + (i % 26))}${i ~/ 26}',
      email: 'user${i + 1}@example.com',
      phone: '+60 12-${(300 + i).toString().padLeft(3, '0')}-${(1000 + i).toString().padLeft(4, '0')}',
      role: roles[i % roles.length],
      status: statuses[i % 3 == 0 ? 1 : (i % 7 == 0 ? 2 : 0)],
      joinDate: DateTime.now().subtract(Duration(days: i * 12)),
      orders: (i * 7) % 200,
      rating: 3.0 + (i % 20) / 10.0,
    );
  });
});

final _filteredUsersProvider = Provider<List<_UserRecord>>((ref) {
  final users = ref.watch(_usersProvider);
  final query = ref.watch(_searchQueryProvider).toLowerCase();
  final role = ref.watch(_roleFilterProvider);
  final status = ref.watch(_statusFilterProvider);

  return users.where((u) {
    if (query.isNotEmpty &&
        !u.name.toLowerCase().contains(query) &&
        !u.email.toLowerCase().contains(query)) {
      return false;
    }
    if (role != null && u.role != role) return false;
    if (status != null && u.status != status) return false;
    return true;
  }).toList();
});

class UserListScreen extends ConsumerWidget {
  const UserListScreen({super.key});

  static const _rowsPerPage = 15;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredUsers = ref.watch(_filteredUsersProvider);
    final currentPage = ref.watch(_currentPageProvider);
    final roleFilter = ref.watch(_roleFilterProvider);
    final statusFilter = ref.watch(_statusFilterProvider);

    final totalPages = (filteredUsers.length / _rowsPerPage).ceil();
    final pageUsers = filteredUsers
        .skip(currentPage * _rowsPerPage)
        .take(_rowsPerPage)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Users'), automaticallyImplyLeading: false),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search and filters
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search users...',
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
                  child: DropdownButtonFormField<UserRole?>(
                    value: roleFilter,
                    decoration: const InputDecoration(
                      labelText: 'Role',
                      isDense: true,
                    ),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All Roles')),
                      ...UserRole.values.map((r) => DropdownMenuItem(
                            value: r,
                            child: Text(r.name),
                          )),
                    ],
                    onChanged: (v) {
                      ref.read(_roleFilterProvider.notifier).state = v;
                      ref.read(_currentPageProvider.notifier).state = 0;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 160,
                  child: DropdownButtonFormField<UserStatus?>(
                    value: statusFilter,
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      isDense: true,
                    ),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All Statuses')),
                      ...UserStatus.values.map((s) => DropdownMenuItem(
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
            // Data table
            Expanded(
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: DataTable2(
                  columnSpacing: 16,
                  horizontalMargin: 16,
                  minWidth: 900,
                  headingRowHeight: 48,
                  dataRowHeight: 56,
                  columns: const [
                    DataColumn2(label: Text('Name'), size: ColumnSize.L),
                    DataColumn2(label: Text('Email'), size: ColumnSize.L),
                    DataColumn(label: Text('Phone')),
                    DataColumn(label: Text('Role')),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Orders'), numeric: true),
                    DataColumn(label: Text('Rating'), numeric: true),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: pageUsers.map((user) {
                    return DataRow2(
                      onTap: () => context.push('/users/${user.id}'),
                      cells: [
                        DataCell(Text(
                          user.name,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        )),
                        DataCell(Text(user.email)),
                        DataCell(Text(user.phone)),
                        DataCell(_RoleChip(role: user.role)),
                        DataCell(_StatusChip(status: user.status)),
                        DataCell(Text('${user.orders}')),
                        DataCell(Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star, size: 14, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text(user.rating.toStringAsFixed(1)),
                          ],
                        )),
                        DataCell(Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.visibility, size: 18),
                              onPressed: () => context.push('/users/${user.id}'),
                              tooltip: 'View',
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, size: 18),
                              onPressed: () {},
                              tooltip: 'Edit',
                            ),
                          ],
                        )),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
            // Pagination
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${filteredUsers.length} users found',
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: currentPage > 0
                            ? () => ref.read(_currentPageProvider.notifier).state =
                                currentPage - 1
                            : null,
                      ),
                      Text('Page ${currentPage + 1} of ${totalPages.clamp(1, 999)}'),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: currentPage < totalPages - 1
                            ? () => ref.read(_currentPageProvider.notifier).state =
                                currentPage + 1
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

class _RoleChip extends StatelessWidget {
  const _RoleChip({required this.role});
  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final color = switch (role) {
      UserRole.customer => Colors.blue,
      UserRole.driver => Colors.green,
      UserRole.merchant => Colors.orange,
      UserRole.admin => Colors.purple,
    };
    return Chip(
      label: Text(role.name, style: const TextStyle(fontSize: 11)),
      backgroundColor: color.withOpacity(0.1),
      side: BorderSide(color: color.withOpacity(0.3)),
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final UserStatus status;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (status) {
      UserStatus.active => (Colors.green, Icons.check_circle),
      UserStatus.suspended => (Colors.orange, Icons.pause_circle),
      UserStatus.banned => (Colors.red, Icons.block),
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
