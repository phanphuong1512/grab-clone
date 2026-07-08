import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_card.dart';

// State to manage simulated driver location
final rideDriverLocProvider = StateProvider.autoDispose<LatLng>((ref) {
  // Start near restaurant / slightly away from pickup location
  return const LatLng(21.0150, 105.8150);
});

// State to manage estimated minutes remaining
final rideMinutesProvider = StateProvider.autoDispose<int>((ref) => 5);

/// Redesigned Real-time ride tracking screen with interactive Map simulator
class RideTrackingScreen extends ConsumerStatefulWidget {
  const RideTrackingScreen({super.key});

  @override
  ConsumerState<RideTrackingScreen> createState() => _RideTrackingScreenState();
}

class _RideTrackingScreenState extends ConsumerState<RideTrackingScreen> {
  Timer? _simulationTimer;
  final LatLng _pickupLoc = const LatLng(21.0123, 105.8115); // 36 Hoang Ngoc Phach St.
  final LatLng _driverStartLoc = const LatLng(21.0150, 105.8150);

  @override
  void initState() {
    super.initState();
    _startSimulation();
  }

  void _startSimulation() {
    int ticks = 0;
    _simulationTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!mounted) return;
      ticks++;

      if (ticks <= 8) {
        // Move closer to pickup
        final ratio = ticks / 8.0;
        final lat = _driverStartLoc.latitude + (_pickupLoc.latitude - _driverStartLoc.latitude) * ratio;
        final lng = _driverStartLoc.longitude + (_pickupLoc.longitude - _driverStartLoc.longitude) * ratio;
        ref.read(rideDriverLocProvider.notifier).state = LatLng(lat, lng);
        ref.read(rideMinutesProvider.notifier).state = 5 - (ticks ~/ 2);
      } else {
        ref.read(rideDriverLocProvider.notifier).state = _pickupLoc;
        ref.read(rideMinutesProvider.notifier).state = 0;
        _simulationTimer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final driverLoc = ref.watch(rideDriverLocProvider);
    final minutesRemaining = ref.watch(rideMinutesProvider);

    return Scaffold(
      body: Stack(
        children: [
          // Live Map taking full screen
          FlutterMap(
            options: MapOptions(
              initialCenter: const LatLng(21.0135, 105.8130),
              initialZoom: 15.5,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.grab.clone',
              ),
              MarkerLayer(
                markers: [
                  // Pickup Pin
                  Marker(
                    point: _pickupLoc,
                    width: 40,
                    height: 40,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF0077FF),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(Icons.person_pin_circle, color: Colors.white, size: 20),
                    ),
                  ),
                  // Moving Driver Car Pin
                  Marker(
                    point: driverLoc,
                    width: 44,
                    height: 44,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.grabGreen,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
                        ],
                      ),
                      child: const Icon(Icons.directions_car, color: Colors.white, size: 22),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Floating Back Button
          Positioned(
            top: 48,
            left: 16,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black87),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),

          // Floating Bottom Info Sheet
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: GrabCard(
              borderRadius: 24,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 24,
                        backgroundColor: AppColors.grey100,
                        child: Icon(Icons.person, color: Colors.grey, size: 28),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Nguyen Hoang Nam (Driver)',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Row(
                              children: [
                                const Icon(Icons.star, size: 14, color: Colors.amber),
                                const SizedBox(width: 4),
                                Text(
                                  '4.9 (VinFast VF8)',
                                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.chat, color: AppColors.grabGreen),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.phone, color: AppColors.grabGreen),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _InfoChip(
                        icon: Icons.access_time,
                        label: minutesRemaining == 0 ? 'Arrived!' : '$minutesRemaining min away',
                      ),
                      const _InfoChip(
                        icon: Icons.straighten,
                        label: '0.8 km',
                      ),
                      const _InfoChip(
                        icon: Icons.directions_car,
                        label: '29A-888.88',
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.grabGreen.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: AppColors.grabGreen),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            minutesRemaining == 0
                                ? 'Your driver has arrived! Please head to the pickup point.'
                                : 'Your driver is on the way to pick you up.',
                            style: const TextStyle(
                              color: AppColors.grabGreen,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel Ride'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {},
                          child: const Text('Share Trip'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
        ),
      ],
    );
  }
}
