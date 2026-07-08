import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_button.dart';

/// Redesigned Map Pickup Selection screen matching screenshot image4.png
class RidePickupScreen extends ConsumerStatefulWidget {
  const RidePickupScreen({super.key});

  @override
  ConsumerState<RidePickupScreen> createState() => _RidePickupScreenState();
}

class _RidePickupScreenState extends ConsumerState<RidePickupScreen> {
  final MapController _mapController = MapController();
  final LatLng _pickupLoc = const LatLng(21.0123, 105.8115); // 36 Hoang Ngoc Phach St.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Live Map using flutter_map (Free OSM Tiles)
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _pickupLoc,
              initialZoom: 16.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.grab.clone',
              ),
              MarkerLayer(
                markers: [
                  // Blue marker representing selected pickup location
                  Marker(
                    point: _pickupLoc,
                    width: 45,
                    height: 45,
                    child: const Icon(
                      Icons.location_on,
                      color: Color(0xFF0077FF),
                      size: 45,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Header Overlay with Search Input & Back Action
          Positioned(
            top: 48,
            left: 16,
            right: 16,
            child: Row(
              children: [
                // Circular Back Button
                GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
                      ],
                    ),
                    child: const Icon(Icons.arrow_back, color: Colors.black87, size: 22),
                  ),
                ),
                const SizedBox(width: 12),
                // Search Input container
                Expanded(
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: Color(0xFF0077FF),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            '36 Hoang Ngoc Phach St.',
                            style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(Icons.camera_alt_outlined, color: Colors.grey[500]),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Floating GPS / Center Location button
          Positioned(
            right: 16,
            bottom: 290,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: Colors.white,
              onPressed: () {
                _mapController.move(_pickupLoc, 16.0);
              },
              child: const Icon(Icons.my_location, color: Colors.black87),
            ),
          ),

          // Bottom Sheet with address details & Choose pickup button
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -3)),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Primary Address detail
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F0FE),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.location_on, color: Color(0xFF0077FF), size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '36 Hoang Ngoc Phach St.',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '0.1km · 36 Hoàng Ngọc Phách, Láng Hạ, Đống Đa, Hà Nội',
                              style: TextStyle(color: Colors.grey[500], fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.more_vert, color: Colors.grey[400]),
                    ],
                  ),
                  const Divider(height: 24),
                  // Secondary Address option
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.location_on_outlined, color: Colors.grey[600], size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '18/47 Nguyen Hong St.',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Ngõ 47 Nguyễn Hồng, Láng Hạ, Đống Đa, Hà Nội',
                              style: TextStyle(color: Colors.grey[500], fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.more_vert, color: Colors.grey[400]),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Text Add details button
                  GestureDetector(
                    onTap: () {},
                    child: Row(
                      children: [
                        const Icon(Icons.add, color: AppColors.grabGreen, size: 18),
                        const SizedBox(width: 8),
                        const Text(
                          'Add pickup details (e.g. near the gate)',
                          style: TextStyle(
                            color: AppColors.grabGreen,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Choose pickup button
                  GrabButton(
                    onPressed: () => _showRideTypeSelector(context),
                    text: 'Choose this pickup',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showRideTypeSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Choose Your Ride',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black),
              ),
              const SizedBox(height: 16),
              _RideOptionTile(
                icon: Icons.directions_car,
                name: 'Economy Car',
                desc: 'EV / Green car, affordable price',
                price: '35,000 ₫',
                time: '3 min away',
                isSelected: true,
                onTap: () {},
              ),
              const SizedBox(height: 10),
              _RideOptionTile(
                icon: Icons.two_wheeler,
                name: 'GrabBike',
                desc: 'Fast and cheap motorcycle ride',
                price: '18,000 ₫',
                time: '2 min away',
                isSelected: false,
                onTap: () {},
              ),
              const SizedBox(height: 20),
              GrabButton(
                onPressed: () {
                  Navigator.pop(context); // Close sheet
                  context.push('/ride/tracking'); // Go to tracking screen
                },
                text: 'Book Economy Car - 35,000 ₫',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RideOptionTile extends StatelessWidget {
  const _RideOptionTile({
    required this.icon,
    required this.name,
    required this.desc,
    required this.price,
    required this.time,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String name;
  final String desc;
  final String price;
  final String time;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? AppColors.grabGreen : Colors.grey[200]!,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: isSelected ? AppColors.grabGreen : Colors.grey[600], size: 28),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(desc, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            const SizedBox(height: 2),
            Text(time, style: const TextStyle(color: AppColors.grabGreen, fontSize: 11, fontWeight: FontWeight.bold)),
          ],
        ),
        trailing: Text(price, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      ),
    );
  }
}
