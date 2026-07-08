import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_card.dart';

// State to manage driver coordinates for simulation
final foodDriverLocProvider = StateProvider.autoDispose<LatLng>((ref) {
  // Start at restaurant (Hanoi coordinates near Hoang Ngoc Phach St.)
  return const LatLng(21.0150, 105.8150);
});

// State to manage delivery progress step
final foodTrackingStepProvider = StateProvider.autoDispose<int>((ref) => 2); // Start at "Preparing Food"

/// Redesigned Food order tracking screen with live interactive map simulation
class OrderTrackingScreen extends ConsumerStatefulWidget {
  const OrderTrackingScreen({super.key});

  @override
  ConsumerState<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends ConsumerState<OrderTrackingScreen> {
  Timer? _simulationTimer;
  final LatLng _restaurantLoc = const LatLng(21.0150, 105.8150);
  final LatLng _customerLoc = const LatLng(21.0123, 105.8115); // Hoang Ngoc Phach St.

  @override
  void initState() {
    super.initState();
    _startSimulation();
  }

  void _startSimulation() {
    // Run simulation loop every 3 seconds to move the driver
    int tick = 0;
    _simulationTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!mounted) return;
      tick++;

      if (tick <= 3) {
        // Step 2: Preparing Food (Driver waiting at restaurant)
        ref.read(foodTrackingStepProvider.notifier).state = 2;
        ref.read(foodDriverLocProvider.notifier).state = _restaurantLoc;
      } else if (tick <= 7) {
        // Step 3: Out for delivery (Driver moving to customer)
        ref.read(foodTrackingStepProvider.notifier).state = 3;
        // Interpolate position
        final ratio = (tick - 3) / 4.0;
        final lat = _restaurantLoc.latitude + (_customerLoc.latitude - _restaurantLoc.latitude) * ratio;
        final lng = _restaurantLoc.longitude + (_customerLoc.longitude - _restaurantLoc.longitude) * ratio;
        ref.read(foodDriverLocProvider.notifier).state = LatLng(lat, lng);
      } else {
        // Step 4: Delivered
        ref.read(foodTrackingStepProvider.notifier).state = 4;
        ref.read(foodDriverLocProvider.notifier).state = _customerLoc;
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
    final driverLoc = ref.watch(foodDriverLocProvider);
    final activeStep = ref.watch(foodTrackingStepProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        title: const Text('Order Tracking', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // 40% height Interactive Map using flutter_map (Free OSM Tiles)
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.35,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: const LatLng(21.0135, 105.8130),
                initialZoom: 15.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
                  subdomains: const ['a', 'b', 'c', 'd'],
                  userAgentPackageName: 'com.grab.clone',
                ),
                MarkerLayer(
                  markers: [
                    // Restaurant Marker (Store Icon)
                    Marker(
                      point: _restaurantLoc,
                      width: 40,
                      height: 40,
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFE55300),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(Icons.restaurant, color: Colors.white, size: 20),
                      ),
                    ),
                    // Customer Marker (Home Pin)
                    Marker(
                      point: _customerLoc,
                      width: 40,
                      height: 40,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.grabGreen,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(Icons.home, color: Colors.white, size: 20),
                      ),
                    ),
                    // Driver Marker (Motorcycle Icon)
                    Marker(
                      point: driverLoc,
                      width: 44,
                      height: 44,
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D47A1),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: const [
                            BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
                          ],
                        ),
                        child: const Icon(Icons.two_wheeler, color: Colors.white, size: 22),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 60% height Details & Status Timeline
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Driver Info Card
                  GrabCard(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.blue[500]!.withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.person, color: Colors.blue[800], size: 28),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Nguyen Minh Duc (Driver)',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                              Text(
                                activeStep == 4
                                    ? 'Order delivered successfully!'
                                    : activeStep == 3
                                        ? 'Heading to your address...'
                                        : 'Will pick up your order soon',
                                style: TextStyle(color: Colors.grey[600], fontSize: 12),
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
                  ),
                  const SizedBox(height: 16),

                  // Progress Timeline Card
                  GrabCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _TimelineStep(
                          title: 'Order Placed',
                          subtitle: '10:45 AM',
                          isCompleted: activeStep >= 1,
                          isActive: activeStep == 1,
                        ),
                        _TimelineStep(
                          title: 'Order Confirmed',
                          subtitle: '10:47 AM',
                          isCompleted: activeStep >= 2,
                          isActive: activeStep == 2,
                        ),
                        _TimelineStep(
                          title: 'Preparing Food',
                          subtitle: 'Done preparing',
                          isCompleted: activeStep >= 3,
                          isActive: activeStep == 3,
                        ),
                        _TimelineStep(
                          title: 'Out for Delivery',
                          subtitle: 'Rider is driving',
                          isCompleted: activeStep >= 4,
                          isActive: activeStep == 4,
                        ),
                        _TimelineStep(
                          title: 'Delivered',
                          subtitle: 'Enjoy your food!',
                          isCompleted: activeStep >= 5,
                          isActive: activeStep == 5,
                          isLast: true,
                        ),
                      ],
                    ),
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

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.title,
    required this.subtitle,
    required this.isCompleted,
    required this.isActive,
    this.isLast = false,
  });

  final String title;
  final String subtitle;
  final bool isCompleted;
  final bool isActive;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Icon(
                isCompleted
                    ? Icons.check_circle
                    : isActive
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                color: isCompleted ? AppColors.grabGreen : (isActive ? Colors.blue : Colors.grey[300]),
                size: 22,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isCompleted ? AppColors.grabGreen : Colors.grey[300],
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isCompleted ? Colors.black : (isActive ? Colors.blue : Colors.grey[500]),
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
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
