import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

const _adminPrimary = Color(0xFF1A1A2E);
const _adminAccent = Color(0xFF0F3460);

enum ReportType { revenue, users, orders, topPerformers }
enum GroupBy { day, week, month }

final _reportTypeProvider = StateProvider<ReportType?>((ref) => null);
final _groupByProvider = StateProvider<GroupBy>((ref) => GroupBy.day);
final _startDateProvider = StateProvider<DateTime?>((ref) => null);
final _endDateProvider = StateProvider<DateTime?>((ref) => null);

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportType = ref.watch(_reportTypeProvider);
    final groupBy = ref.watch(_groupByProvider);
    final startDate = ref.watch(_startDateProvider);
    final endDate = ref.watch(_endDateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Reports'), automaticallyImplyLeading: false),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Generate Reports',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: _adminPrimary,
                  ),
            ),
            const SizedBox(height: 24),
            // Report type selector
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Report Type', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Row(
                      children: ReportType.values.map((type) {
                        final isSelected = reportType == type;
                        final (icon, label, description, color) = switch (type) {
                          ReportType.revenue => (Icons.attach_money, 'Revenue', 'Revenue analysis by service', Colors.green),
                          ReportType.users => (Icons.people, 'Users', 'User growth and activity', Colors.blue),
                          ReportType.orders => (Icons.receipt_long, 'Orders', 'Order volume and trends', Colors.orange),
                          ReportType.topPerformers => (Icons.emoji_events, 'Top Performers', 'Best merchants & drivers', Colors.amber),
                        };
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: InkWell(
                              onTap: () => ref.read(_reportTypeProvider.notifier).state = type,
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected ? color : Colors.grey[300]!,
                                    width: isSelected ? 2 : 1,
                                  ),
                                  color: isSelected ? color.withOpacity(0.05) : null,
                                ),
                                child: Column(
                                  children: [
                                    Icon(icon, color: color, size: 32),
                                    const SizedBox(height: 12),
                                    Text(label, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.w500)),
                                    const SizedBox(height: 4),
                                    Text(description, style: TextStyle(color: Colors.grey[600], fontSize: 11), textAlign: TextAlign.center),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Date range & group by
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Configuration', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now().subtract(const Duration(days: 30)),
                                firstDate: DateTime(2023),
                                lastDate: DateTime.now(),
                              );
                              if (date != null) ref.read(_startDateProvider.notifier).state = date;
                            },
                            child: InputDecorator(
                              decoration: const InputDecoration(labelText: 'Start Date', prefixIcon: Icon(Icons.calendar_today)),
                              child: Text(startDate != null
                                  ? '${startDate.day}/${startDate.month}/${startDate.year}'
                                  : 'Select start date'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: startDate ?? DateTime(2023),
                                lastDate: DateTime.now(),
                              );
                              if (date != null) ref.read(_endDateProvider.notifier).state = date;
                            },
                            child: InputDecorator(
                              decoration: const InputDecoration(labelText: 'End Date', prefixIcon: Icon(Icons.calendar_today)),
                              child: Text(endDate != null
                                  ? '${endDate.day}/${endDate.month}/${endDate.year}'
                                  : 'Select end date'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        SizedBox(
                          width: 160,
                          child: DropdownButtonFormField<GroupBy>(
                            value: groupBy,
                            decoration: const InputDecoration(labelText: 'Group By'),
                            items: const [
                              DropdownMenuItem(value: GroupBy.day, child: Text('Day')),
                              DropdownMenuItem(value: GroupBy.week, child: Text('Week')),
                              DropdownMenuItem(value: GroupBy.month, child: Text('Month')),
                            ],
                            onChanged: (v) {
                              if (v != null) ref.read(_groupByProvider.notifier).state = v;
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Generate button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: reportType != null
                    ? () => context.push('/reports/${reportType.name}')
                    : null,
                icon: const Icon(Icons.analytics),
                label: const Text('Generate Report'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _adminAccent,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
