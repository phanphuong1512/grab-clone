import 'package:flutter/material.dart';
import 'package:shared/theme/app_colors.dart';

enum RideTypeOption { economy, premium, bike, taxi }

class RideTypeData {
  const RideTypeData({
    required this.type,
    required this.name,
    required this.description,
    required this.icon,
    required this.estimatedTime,
    required this.price,
  });

  final RideTypeOption type;
  final String name;
  final String description;
  final IconData icon;
  final String estimatedTime;
  final String price;
}

/// Ride type selection widget
class RideTypeSelector extends StatelessWidget {
  const RideTypeSelector({
    super.key,
    required this.selectedType,
    required this.onTypeSelected,
  });

  final RideTypeOption selectedType;
  final ValueChanged<RideTypeOption> onTypeSelected;

  static const _types = [
    RideTypeData(
      type: RideTypeOption.economy,
      name: 'Economy',
      description: 'Affordable everyday rides',
      icon: Icons.directions_car,
      estimatedTime: '3 min',
      price: '45,000 ₫',
    ),
    RideTypeData(
      type: RideTypeOption.premium,
      name: 'Premium',
      description: 'Luxury cars, top-rated drivers',
      icon: Icons.directions_car_filled,
      estimatedTime: '5 min',
      price: '85,000 ₫',
    ),
    RideTypeData(
      type: RideTypeOption.bike,
      name: 'Bike',
      description: 'Fast and affordable',
      icon: Icons.two_wheeler,
      estimatedTime: '2 min',
      price: '20,000 ₫',
    ),
    RideTypeData(
      type: RideTypeOption.taxi,
      name: 'Taxi',
      description: 'Metered taxi service',
      icon: Icons.local_taxi,
      estimatedTime: '4 min',
      price: '55,000 ₫',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _types.map((data) {
        final isSelected = data.type == selectedType;
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            onTap: () => onTypeSelected(data.type),
            leading: Icon(
              data.icon,
              color: isSelected ? AppColors.grabGreen : AppColors.grey600,
            ),
            title: Text(
              data.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(data.description),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  data.price,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  data.estimatedTime,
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
          ),
        );
      }).toList(),
    );
  }
}
