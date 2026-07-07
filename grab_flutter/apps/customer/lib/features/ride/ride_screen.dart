import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_button.dart';
import 'package:shared/widgets/grab_card.dart';

/// Ride booking screen with map and location inputs
class RideScreen extends ConsumerStatefulWidget {
  const RideScreen({super.key});

  @override
  ConsumerState<RideScreen> createState() => _RideScreenState();
}

class _RideScreenState extends ConsumerState<RideScreen> {
  final _pickupController = TextEditingController(text: 'Current Location');
  final _dropoffController = TextEditingController();

  @override
  void dispose() {
    _pickupController.dispose();
    _dropoffController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Map placeholder
          Container(
            color: AppColors.grey200,
            child: const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.map, size: 64, color: AppColors.grey400),
                  SizedBox(height: 8),
                  Text('Map View', style: TextStyle(color: AppColors.grey500)),
                ],
              ),
            ),
          ),

          // Current location button
          Positioned(
            right: 16,
            bottom: 300,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: AppColors.white,
              onPressed: () {},
              child: const Icon(Icons.my_location, color: AppColors.grey800),
            ),
          ),

          // Bottom sheet with location inputs
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: GrabCard(
              borderRadius: 20,
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Book a Ride',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Column(
                        children: [
                          const Icon(
                            Icons.circle,
                            size: 12,
                            color: AppColors.grabGreen,
                          ),
                          Container(
                            width: 2,
                            height: 32,
                            color: AppColors.grey300,
                          ),
                          const Icon(
                            Icons.location_on,
                            size: 16,
                            color: AppColors.error,
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          children: [
                            TextField(
                              controller: _pickupController,
                              decoration: const InputDecoration(
                                hintText: 'Pickup location',
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _dropoffController,
                              decoration: const InputDecoration(
                                hintText: 'Where to?',
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  GrabButton(
                    onPressed: _dropoffController.text.isNotEmpty
                        ? () => _showRideOptions(context)
                        : null,
                    text: 'Find Rides',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showRideOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const _RideTypeSelector(),
    );
  }
}

class _RideTypeSelector extends StatelessWidget {
  const _RideTypeSelector();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Choose Your Ride',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          _RideTypeTile(
            icon: Icons.directions_car,
            name: 'Economy',
            description: 'Affordable everyday rides',
            estimatedTime: '3 min',
            price: '45,000 ₫',
            isSelected: true,
            onTap: () {},
          ),
          _RideTypeTile(
            icon: Icons.directions_car_filled,
            name: 'Premium',
            description: 'Luxury cars, top-rated drivers',
            estimatedTime: '5 min',
            price: '85,000 ₫',
            onTap: () {},
          ),
          _RideTypeTile(
            icon: Icons.two_wheeler,
            name: 'Bike',
            description: 'Fast and affordable',
            estimatedTime: '2 min',
            price: '20,000 ₫',
            onTap: () {},
          ),
          _RideTypeTile(
            icon: Icons.local_taxi,
            name: 'Taxi',
            description: 'Metered taxi service',
            estimatedTime: '4 min',
            price: '55,000 ₫',
            onTap: () {},
          ),
          const SizedBox(height: 16),
          GrabButton(
            onPressed: () {
              Navigator.pop(context);
              // Navigate to ride tracking
            },
            text: 'Book Economy - 45,000 ₫',
          ),
        ],
      ),
    );
  }
}

class _RideTypeTile extends StatelessWidget {
  const _RideTypeTile({
    required this.icon,
    required this.name,
    required this.description,
    required this.estimatedTime,
    required this.price,
    this.isSelected = false,
    required this.onTap,
  });

  final IconData icon;
  final String name;
  final String description;
  final String estimatedTime;
  final String price;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: isSelected ? AppColors.grabGreen : AppColors.grey600),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(description),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            price,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(
            estimatedTime,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: isSelected ? AppColors.grabGreen : AppColors.grey200,
          width: isSelected ? 2 : 1,
        ),
      ),
    );
  }
}
