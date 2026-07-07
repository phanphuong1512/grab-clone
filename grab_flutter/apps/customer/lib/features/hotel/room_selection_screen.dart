import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_button.dart';

/// Room selection screen for a hotel
class RoomSelectionScreen extends ConsumerWidget {
  const RoomSelectionScreen({super.key, required this.hotelId});

  final String hotelId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Room')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 4,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final rooms = ['Standard', 'Superior', 'Deluxe', 'Suite'];
          final prices = [800000, 1000000, 1500000, 2500000];
          final beds = ['Queen', 'King', 'King', '2 Kings'];
          return Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 160,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppColors.grey200,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                  ),
                  child: const Center(child: Icon(Icons.bed, size: 48, color: AppColors.grey400)),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${rooms[index]} Room', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text('${beds[index]} bed, City view, 30 sqm', style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          _FeatureTag(label: 'WiFi'),
                          _FeatureTag(label: 'Breakfast'),
                          if (index > 1) _FeatureTag(label: 'Minibar'),
                          if (index > 2) _FeatureTag(label: 'Bathtub'),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${prices[index]} ₫ / night',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.hotelColor,
                            ),
                          ),
                          GrabButton(
                            onPressed: () => Navigator.pop(context),
                            text: 'Select',
                            width: 100,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FeatureTag extends StatelessWidget {
  const _FeatureTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.grey100,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(label, style: const TextStyle(fontSize: 11, color: AppColors.grey700)),
    );
  }
}
