import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class Room {
  final String id;
  final String name;
  final String type;
  final String bedType;
  final int capacity;
  final double pricePerNight;
  final List<String> amenities;
  final bool isAvailable;
  final int totalRooms;
  final int bookedRooms;

  const Room({
    required this.id,
    required this.name,
    required this.type,
    required this.bedType,
    required this.capacity,
    required this.pricePerNight,
    this.amenities = const [],
    this.isAvailable = true,
    this.totalRooms = 5,
    this.bookedRooms = 0,
  });

  Room copyWith({
    String? id,
    String? name,
    String? type,
    String? bedType,
    int? capacity,
    double? pricePerNight,
    List<String>? amenities,
    bool? isAvailable,
    int? totalRooms,
    int? bookedRooms,
  }) {
    return Room(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      bedType: bedType ?? this.bedType,
      capacity: capacity ?? this.capacity,
      pricePerNight: pricePerNight ?? this.pricePerNight,
      amenities: amenities ?? this.amenities,
      isAvailable: isAvailable ?? this.isAvailable,
      totalRooms: totalRooms ?? this.totalRooms,
      bookedRooms: bookedRooms ?? this.bookedRooms,
    );
  }

  int get availableRooms => totalRooms - bookedRooms;
}

final _roomsProvider = StateProvider<List<Room>>((ref) => [
      const Room(
        id: 'r-1',
        name: 'Standard Room',
        type: 'Standard',
        bedType: 'Queen',
        capacity: 2,
        pricePerNight: 89.99,
        amenities: ['WiFi', 'TV', 'AC'],
        totalRooms: 10,
        bookedRooms: 3,
      ),
      const Room(
        id: 'r-2',
        name: 'Deluxe Suite',
        type: 'Suite',
        bedType: 'King',
        capacity: 2,
        pricePerNight: 149.99,
        amenities: ['WiFi', 'TV', 'AC', 'Mini Bar', 'Balcony'],
        totalRooms: 5,
        bookedRooms: 5,
      ),
      const Room(
        id: 'r-3',
        name: 'Family Room',
        type: 'Family',
        bedType: 'Double + Single',
        capacity: 4,
        pricePerNight: 119.99,
        amenities: ['WiFi', 'TV', 'AC', 'Extra Bed'],
        totalRooms: 8,
        bookedRooms: 2,
      ),
      const Room(
        id: 'r-4',
        name: 'Presidential Suite',
        type: 'Premium',
        bedType: 'King',
        capacity: 2,
        pricePerNight: 299.99,
        amenities: ['WiFi', 'TV', 'AC', 'Mini Bar', 'Balcony', 'Jacuzzi', 'Living Room'],
        totalRooms: 2,
        bookedRooms: 0,
      ),
    ]);

class RoomManagementScreen extends ConsumerWidget {
  const RoomManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rooms = ref.watch(_roomsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Room Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: () => context.push('/rooms/availability'),
            tooltip: 'Availability Calendar',
          ),
          IconButton(
            icon: const Icon(Icons.book_online),
            onPressed: () => context.push('/rooms/bookings'),
            tooltip: 'Bookings',
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: rooms.length,
        itemBuilder: (context, index) {
          final room = rooms[index];
          return _RoomCard(
            room: room,
            onTap: () => context.push('/rooms/${room.id}'),
            onToggleAvailability: () {
              final updated = List<Room>.from(rooms);
              updated[index] = room.copyWith(isAvailable: !room.isAvailable);
              ref.read(_roomsProvider.notifier).state = updated;
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/rooms/new'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  final Room room;
  final VoidCallback onTap;
  final VoidCallback onToggleAvailability;

  const _RoomCard({
    required this.room,
    required this.onTap,
    required this.onToggleAvailability,
  });

  @override
  Widget build(BuildContext context) {
    final isFullyBooked = room.bookedRooms >= room.totalRooms;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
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
                          room.name,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${room.type} | ${room.bedType} | Up to ${room.capacity} guests',
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  _AvailabilityBadge(
                    isAvailable: room.isAvailable,
                    availableRooms: room.availableRooms,
                    isFullyBooked: isFullyBooked,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '\$${room.pricePerNight.toStringAsFixed(2)} / night',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${room.availableRooms} of ${room.totalRooms} available',
                style: TextStyle(
                  color: isFullyBooked ? Colors.red : Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: room.amenities
                    .take(5)
                    .map((a) => Chip(
                          label: Text(a, style: const TextStyle(fontSize: 10)),
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                        ))
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvailabilityBadge extends StatelessWidget {
  final bool isAvailable;
  final int availableRooms;
  final bool isFullyBooked;

  const _AvailabilityBadge({
    required this.isAvailable,
    required this.availableRooms,
    required this.isFullyBooked,
  });

  @override
  Widget build(BuildContext context) {
    final color = !isAvailable
        ? Colors.grey
        : isFullyBooked
            ? Colors.red
            : Colors.green;

    final label = !isAvailable
        ? 'Disabled'
        : isFullyBooked
            ? 'Fully Booked'
            : '$availableRooms Available';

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
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
