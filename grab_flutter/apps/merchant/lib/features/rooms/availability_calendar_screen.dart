import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

enum DateStatus { available, booked, partiallyBooked }

class CalendarDay {
  final DateTime date;
  final DateStatus status;
  final int totalRooms;
  final int bookedRooms;

  const CalendarDay({
    required this.date,
    required this.status,
    this.totalRooms = 10,
    this.bookedRooms = 0,
  });

  int get availableRooms => totalRooms - bookedRooms;
}

final _currentMonthProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month);
});

// Mock availability data
final _availabilityProvider = Provider<Map<String, DateStatus>>((ref) {
  final now = DateTime.now();
  return {
    _dateKey(now): DateStatus.available,
    _dateKey(now.add(const Duration(days: 1))): DateStatus.partiallyBooked,
    _dateKey(now.add(const Duration(days: 2))): DateStatus.booked,
    _dateKey(now.add(const Duration(days: 3))): DateStatus.booked,
    _dateKey(now.add(const Duration(days: 4))): DateStatus.partiallyBooked,
    _dateKey(now.add(const Duration(days: 5))): DateStatus.available,
    _dateKey(now.add(const Duration(days: 7))): DateStatus.booked,
    _dateKey(now.add(const Duration(days: 8))): DateStatus.booked,
    _dateKey(now.add(const Duration(days: 10))): DateStatus.partiallyBooked,
    _dateKey(now.add(const Duration(days: 15))): DateStatus.booked,
    _dateKey(now.add(const Duration(days: 16))): DateStatus.booked,
  };
});

String _dateKey(DateTime date) {
  return DateFormat('yyyy-MM-dd').format(date);
}

class AvailabilityCalendarScreen extends ConsumerWidget {
  const AvailabilityCalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentMonth = ref.watch(_currentMonthProvider);
    final availability = ref.watch(_availabilityProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Availability Calendar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              ref.read(_currentMonthProvider.notifier).state = DateTime(
                currentMonth.year,
                currentMonth.month - 1,
              );
            },
          ),
          Center(
            child: Text(
              DateFormat('MMMM yyyy').format(currentMonth),
              style: const TextStyle(fontSize: 16),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              ref.read(_currentMonthProvider.notifier).state = DateTime(
                currentMonth.year,
                currentMonth.month + 1,
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const _LegendRow(),
          const Divider(height: 1),
          Expanded(
            child: _CalendarGrid(
              month: currentMonth,
              availability: availability,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _LegendItem(color: Colors.green, label: 'Available'),
          _LegendItem(color: Colors.orange, label: 'Partially Booked'),
          _LegendItem(color: Colors.red, label: 'Fully Booked'),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color.withOpacity(0.3),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: color),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _CalendarGrid extends StatelessWidget {
  final DateTime month;
  final Map<String, DateStatus> availability;

  const _CalendarGrid({required this.month, required this.availability});

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    final startWeekday = firstDay.weekday % 7;
    final today = DateTime.now();

    return Column(
      children: [
        Row(
          children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
              .map((day) => Expanded(
                    child: Center(
                      child: Text(
                        day,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ))
              .toList(),
        ),
        Expanded(
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
            ),
            itemCount: startWeekday + lastDay.day,
            itemBuilder: (context, index) {
              if (index < startWeekday) {
                return const SizedBox();
              }

              final day = index - startWeekday + 1;
              final date = DateTime(month.year, month.month, day);
              final key = _dateKey(date);
              final status = availability[key];
              final isToday = date.year == today.year &&
                  date.month == today.month &&
                  date.day == today.day;
              final isPast = date.isBefore(
                DateTime(today.year, today.month, today.day),
              );

              return _CalendarDayCell(
                day: day,
                status: status,
                isToday: isToday,
                isPast: isPast,
                onTap: () => _showDayDetails(context, date, status),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showDayDetails(
    BuildContext context,
    DateTime date,
    DateStatus? status,
  ) {
    final label = status == null
        ? 'No bookings'
        : status == DateStatus.available
            ? 'Available'
            : status == DateStatus.partiallyBooked
                ? 'Partially Booked'
                : 'Fully Booked';

    showModalBottomSheet(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('EEEE, MMMM d, yyyy').format(date),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text('Status: $label'),
            const SizedBox(height: 16),
            // TODO: Show actual booking details for this date
            const Text('Tap a booking to view details'),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _CalendarDayCell extends StatelessWidget {
  final int day;
  final DateStatus? status;
  final bool isToday;
  final bool isPast;
  final VoidCallback? onTap;

  const _CalendarDayCell({
    required this.day,
    this.status,
    this.isToday = false,
    this.isPast = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isPast
        ? Colors.grey[100]
        : status == null
            ? Colors.white
            : status == DateStatus.available
                ? Colors.green.withOpacity(0.1)
                : status == DateStatus.partiallyBooked
                    ? Colors.orange.withOpacity(0.1)
                    : Colors.red.withOpacity(0.1);

    final borderColor = status == null
        ? Colors.transparent
        : status == DateStatus.available
            ? Colors.green.withOpacity(0.3)
            : status == DateStatus.partiallyBooked
                ? Colors.orange.withOpacity(0.3)
                : Colors.red.withOpacity(0.3);

    return GestureDetector(
      onTap: isPast ? null : onTap,
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: borderColor),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              '$day',
              style: TextStyle(
                color: isPast ? Colors.grey : Colors.black87,
                fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            if (isToday)
              Positioned(
                bottom: 2,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
