import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

final _nameProvider = StateProvider<String>((ref) => '');
final _typeProvider = StateProvider<String>((ref) => 'Standard');
final _bedTypeProvider = StateProvider<String>((ref) => 'Queen');
final _capacityProvider = StateProvider<String>((ref) => '2');
final _priceProvider = StateProvider<String>((ref) => '');
final _totalRoomsProvider = StateProvider<String>((ref) => '1');
final _amenitiesProvider = StateProvider<List<String>>((ref) => []);
final _imagesProvider = StateProvider<List<XFile>>((ref) => []);
final _isLoadingProvider = StateProvider<bool>((ref) => false);

const _roomTypes = ['Standard', 'Deluxe', 'Suite', 'Family', 'Premium'];
const _bedTypes = ['Single', 'Double', 'Queen', 'King', 'Twin', 'Double + Single'];
const _availableAmenities = [
  'WiFi',
  'TV',
  'AC',
  'Mini Bar',
  'Balcony',
  'Jacuzzi',
  'Living Room',
  'Kitchen',
  'Safe',
  'Coffee Maker',
  'Extra Bed',
  'Desk',
];

class RoomFormScreen extends ConsumerWidget {
  final String? roomId;

  const RoomFormScreen({super.key, this.roomId});

  bool get isEditing => roomId != null && roomId!.isNotEmpty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final amenities = ref.watch(_amenitiesProvider);
    final images = ref.watch(_imagesProvider);
    final isLoading = ref.watch(_isLoadingProvider);
    final type = ref.watch(_typeProvider);
    final bedType = ref.watch(_bedTypeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Room' : 'Add Room'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              onChanged: (v) =>
                  ref.read(_nameProvider.notifier).state = v,
              decoration: const InputDecoration(labelText: 'Room Name'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: type,
              decoration: const InputDecoration(labelText: 'Room Type'),
              items: _roomTypes
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (v) {
                if (v != null) ref.read(_typeProvider.notifier).state = v;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: bedType,
              decoration: const InputDecoration(labelText: 'Bed Type'),
              items: _bedTypes
                  .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                  .toList(),
              onChanged: (v) {
                if (v != null) ref.read(_bedTypeProvider.notifier).state = v;
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    onChanged: (v) =>
                        ref.read(_capacityProvider.notifier).state = v,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Max Guests'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    onChanged: (v) =>
                        ref.read(_priceProvider.notifier).state = v,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Price / Night',
                      prefixText: '\$ ',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              onChanged: (v) =>
                  ref.read(_totalRoomsProvider.notifier).state = v,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Total Rooms of This Type'),
            ),
            const SizedBox(height: 16),
            Text('Amenities', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: _availableAmenities.map((amenity) {
                final isSelected = amenities.contains(amenity);
                return FilterChip(
                  label: Text(amenity),
                  selected: isSelected,
                  onSelected: (selected) {
                    final updated = List<String>.from(amenities);
                    if (selected) {
                      updated.add(amenity);
                    } else {
                      updated.remove(amenity);
                    }
                    ref.read(_amenitiesProvider.notifier).state = updated;
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text('Room Images', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            _ImagePickerSection(images: images),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () => _handleSave(context, ref),
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(isEditing ? 'Update Room' : 'Add Room'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSave(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final name = ref.read(_nameProvider);
    final price = ref.read(_priceProvider);

    if (name.trim().isEmpty || price.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in name and price')),
      );
      return;
    }

    ref.read(_isLoadingProvider.notifier).state = true;

    try {
      // TODO: Save room via API
      await Future.delayed(const Duration(seconds: 1));

      if (context.mounted) {
        context.pop();
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save: $e')),
        );
      }
    } finally {
      ref.read(_isLoadingProvider.notifier).state = false;
    }
  }
}

class _ImagePickerSection extends ConsumerWidget {
  final List<XFile> images;

  const _ImagePickerSection({required this.images});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        if (images.isNotEmpty)
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Stack(
                    children: [
                      Container(
                        width: 100,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            images[index].name.substring(0, 8),
                            style: const TextStyle(fontSize: 10),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () {
                            final updated = List<XFile>.from(images);
                            updated.removeAt(index);
                            ref.read(_imagesProvider.notifier).state = updated;
                          },
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(2),
                            child: const Icon(
                              Icons.close,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.add_photo_alternate),
          label: const Text('Add Images'),
          onPressed: () async {
            final picker = ImagePicker();
            final files = await picker.pickMultiImage();
            if (files.isNotEmpty) {
              ref.read(_imagesProvider.notifier).state = [...images, ...files];
            }
          },
        ),
      ],
    );
  }
}
