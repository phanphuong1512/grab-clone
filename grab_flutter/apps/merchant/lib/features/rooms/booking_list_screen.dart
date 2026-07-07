import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

enum BookingStatus { pending, confirmed, checkedIn, checkedOut, cancelled }

class Booking {
  final String id;
  final String guestName;
  final String roomName;
  final DateTime checkIn;
  final DateTime checkOut;
  final BookingStatus status;
  final int guests;
  final double totalPrice;
  final String? specialRequests;

  const Booking({
    required this.id,
    required this.guestName,
    required this.roomName,
    required this.checkIn,
    required this.checkOut,
    required this.status,
    required this.guests,
    required this.totalPrice,
    this.specialRequests,
  });

  Booking copyWith({
    String? id,
    String? guestName,
    String? roomName,
    DateTime? checkIn,
    DateTime? checkOut,
    BookingStatus? status,
    int? guests,
    double? totalPrice,
    String? specialRequests,
  }) {
    return Booking(
      id: id ?? this.id,
      guestName: guestName ?? this.guestName,
      roomName: roomName ?? this.roomName,
      checkIn: checkIn ?? this.checkIn,
      checkOut: checkOut ?? this.checkOut,
      status: status ?? this.status,
      guests: guests ?? this.guests,
      totalPrice: totalPrice ?? this.totalPrice,
      specialRequests: specialRequests ?? this.specialRequests,
    );
  }
}

final _selectedTabProvider = StateProvider<int>((ref) => 0);

final _bookingsProvider =
    StateProvider<List<Booking>>((ref) {
      final now = DateTime.now();
      return [
        Booking(
          id: 'b-1',
          guestName: 'John Smith',
          roomName: 'Deluxe Suite',
          checkIn: now.add(const Duration(days: 1)),
          checkOut: now.add(const Duration(days: 4)),
          status: BookingStatus.pending,
          guests: 2,
          totalPrice: 449.97,
          specialRequests: 'Late check-in requested',
        ),
        Booking(
          id: 'b-2',
          guestName: 'Sarah Johnson',
          roomName: 'Standard Room',
          checkIn: now,
          checkOut: now.add(const Duration(days: 2)),
          status: BookingStatus.confirmed,
          guests: 1,
          totalPrice: 179.98,
        ),
        Booking(
          id: 'b-3',
          guestName: 'Mike Chen',
          roomName: 'Family Room',
          checkIn: now.subtract(const Duration(days: 1)),
          checkOut: now.add(const Duration(days: 1)),
          status: BookingStatus.checkedIn,
          guests: 3,
          totalPrice: 239.98,
          specialRequests: 'Extra towels for children',
        ),
        Booking(
          id: 'b-4',
          guestName: 'Emma Wilson',
          roomName: 'Presidential Suite',
          checkIn: now.add(const Duration(days: 7)),
          checkOut: now.add(const Duration(days: 10)),
          status: BookingStatus.confirmed,
          guests: 2,
          totalPrice: 899.97,
        ),
      ];
    });

class BookingListScreen extends ConsumerWidget {
  const BookingListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(_bookingsProvider);
    final selectedTab = ref.watch(_selectedTabProvider);

    final pendingBookings =
        bookings.where((b) => b.status == BookingStatus.pending).toList();
    final activeBookings = bookings
        .where((b) =>
            b.status == BookingStatus.confirmed ||
            b.status == BookingStatus.checkedIn)
        .toList();
    final completedBookings =
        bookings.where((b) => b.status == BookingStatus.checkedOut).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Bookings')),
      body: Column(
        children: [
          TabBar(
            controller: null,
            tabs: [
              Tab(text: 'New (${pendingBookings.length})'),
              Tab(text: 'Active (${activeBookings.length})'),
              Tab(text: 'Completed (${completedBookings.length})'),
            ],
            onTap: (index) =>
                ref.read(_selectedTabProvider.notifier).state = index,
          ),
          Expanded(
            child: IndexedStack(
              index: selectedTab,
              children: [
                _BookingListView(
                  bookings: pendingBookings,
                  emptyMessage: 'No pending bookings',
                ),
                _BookingListView(
                  bookings: activeBookings,
                  emptyMessage: 'No active bookings',
                ),
                _BookingListView(
                  bookings: completedBookings,
                  emptyMessage: 'No completed bookings',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingListView extends StatelessWidget {
  final List<Booking> bookings;
  final String emptyMessage;

  const _BookingListView({
    required this.bookings,
    required this.emptyMessage,
  });

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return Center(child: Text(emptyMessage));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        return _BookingCard(booking: bookings[index]);
      },
    );
  }
}

class _BookingCard extends ConsumerWidget {
  final Booking booking;

  const _BookingCard({required this.booking});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.guestName,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        booking.roomName,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                _BookingStatusBadge(status: booking.status),
              ],
            ),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: _InfoRow(
                    icon: Icons.calendar_today,
                    label: 'Check-in',
                    value: DateFormat('MMM d, yyyy').format(booking.checkIn),
                  ),
                ),
                Expanded(
                  child: _InfoRow(
                    icon: Icons.calendar_today,
                    label: 'Check-out',
                    value: DateFormat('MMM d, yyyy').format(booking.checkOut),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: _InfoRow(
                    icon: Icons.people,
                    label: 'Guests',
                    value: '${booking.guests}',
                  ),
                ),
                Expanded(
                  child: _InfoRow(
                    icon: Icons.attach_money,
                    label: 'Total',
                    value: '\$${booking.totalPrice.toStringAsFixed(2)}',
                  ),
                ),
              ],
            ),
            if (booking.specialRequests != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.amber[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline,
                        size: 16, color: Colors.amber[800]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        booking.specialRequests!,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.amber[900],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            _BookingActions(booking: booking),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(fontSize: 10, color: Colors.grey)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }
}

class _BookingStatusBadge extends StatelessWidget {
  final BookingStatus status;

  const _BookingStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      BookingStatus.pending => Colors.orange,
      BookingStatus.confirmed => Colors.blue,
      BookingStatus.checkedIn => Colors.green,
      BookingStatus.checkedOut => Colors.grey,
      BookingStatus.cancelled => Colors.red,
    };

    final label = switch (status) {
      BookingStatus.pending => 'Pending',
      BookingStatus.confirmed => 'Confirmed',
      BookingStatus.checkedIn => 'Checked In',
      BookingStatus.checkedOut => 'Checked Out',
      BookingStatus.cancelled => 'Cancelled',
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _BookingActions extends ConsumerWidget {
  final Booking booking;

  const _BookingActions({required this.booking});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        if (booking.status == BookingStatus.pending) ...[
          Expanded(
            child: OutlinedButton(
              onPressed: () => _updateStatus(
                ref,
                booking.id,
                BookingStatus.cancelled,
              ),
              style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Reject'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton(
              onPressed: () => _updateStatus(
                ref,
                booking.id,
                BookingStatus.confirmed,
              ),
              child: const Text('Confirm'),
            ),
          ),
        ],
        if (booking.status == BookingStatus.confirmed)
          Expanded(
            child: ElevatedButton(
              onPressed: () => _updateStatus(
                ref,
                booking.id,
                BookingStatus.checkedIn,
              ),
              child: const Text('Check In'),
            ),
          ),
        if (booking.status == BookingStatus.checkedIn)
          Expanded(
            child: ElevatedButton(
              onPressed: () => _updateStatus(
                ref,
                booking.id,
                BookingStatus.checkedOut,
              ),
              child: const Text('Check Out'),
            ),
          ),
      ],
    );
  }

  void _updateStatus(
    WidgetRef ref,
    String bookingId,
    BookingStatus newStatus,
  ) {
    final bookings = ref.read(_bookingsProvider);
    ref.read(_bookingsProvider.notifier).state = bookings.map((b) {
      if (b.id != bookingId) return b;
      return b.copyWith(status: newStatus);
    }).toList();
  }
}
