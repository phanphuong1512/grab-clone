import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

const _adminPrimary = Color(0xFF1A1A2E);

class _ZoneData {
  final String id;
  final String name;
  final List<String> serviceTypes;
  final double pricingMultiplier;
  final Color color;
  final bool isActive;
  final List<LatLng> polygon;

  const _ZoneData({
    required this.id,
    required this.name,
    required this.serviceTypes,
    required this.pricingMultiplier,
    required this.color,
    required this.isActive,
    required this.polygon,
  });
}

final _zonesProvider = StateProvider<List<_ZoneData>>((ref) {
  return [
    _ZoneData(
      id: 'z-1',
      name: 'KL City Center',
      serviceTypes: ['ride', 'food', 'express', 'mart'],
      pricingMultiplier: 1.0,
      color: Colors.blue,
      isActive: true,
      polygon: const [
        LatLng(3.1390, 101.6869),
        LatLng(3.1490, 101.6969),
        LatLng(3.1390, 101.7069),
        LatLng(3.1290, 101.6969),
      ],
    ),
    _ZoneData(
      id: 'z-2',
      name: 'Petaling Jaya',
      serviceTypes: ['ride', 'food', 'mart'],
      pricingMultiplier: 1.2,
      color: Colors.green,
      isActive: true,
      polygon: const [
        LatLng(3.1090, 101.6369),
        LatLng(3.1190, 101.6469),
        LatLng(3.1090, 101.6569),
        LatLng(3.0990, 101.6469),
      ],
    ),
    _ZoneData(
      id: 'z-3',
      name: 'Shah Alam',
      serviceTypes: ['ride', 'food'],
      pricingMultiplier: 1.3,
      color: Colors.orange,
      isActive: true,
      polygon: const [
        LatLng(3.0790, 101.5169),
        LatLng(3.0890, 101.5269),
        LatLng(3.0790, 101.5369),
        LatLng(3.0690, 101.5269),
      ],
    ),
    _ZoneData(
      id: 'z-4',
      name: 'KLIA Zone',
      serviceTypes: ['ride', 'express'],
      pricingMultiplier: 1.5,
      color: Colors.red,
      isActive: false,
      polygon: const [
        LatLng(2.7456, 101.7072),
        LatLng(2.7556, 101.7172),
        LatLng(2.7456, 101.7272),
        LatLng(2.7356, 101.7172),
      ],
    ),
  ];
});

final _selectedZoneProvider = StateProvider<String?>((ref) => null);

class ZoneManagementScreen extends ConsumerWidget {
  const ZoneManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final zones = ref.watch(_zonesProvider);
    final selectedZone = ref.watch(_selectedZoneProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Zone Management'),
        automaticallyImplyLeading: false,
        actions: [
          ElevatedButton.icon(
            onPressed: () => context.push('/zones/new'),
            icon: const Icon(Icons.add, size: 16),
            label: const Text('New Zone'),
          ),
          const SizedBox(width: 24),
        ],
      ),
      body: Row(
        children: [
          // Map area
          Expanded(
            flex: 3,
            child: GoogleMap(
              initialCameraPosition: const CameraPosition(
                target: LatLng(3.1390, 101.6869),
                zoom: 11,
              ),
              polygons: zones.map((zone) {
                return Polygon(
                  polygonId: PolygonId(zone.id),
                  points: zone.polygon,
                  fillColor: zone.color.withOpacity(selectedZone == zone.id ? 0.4 : 0.2),
                  strokeColor: zone.color,
                  strokeWidth: selectedZone == zone.id ? 3 : 1,
                  onTap: () => ref.read(_selectedZoneProvider.notifier).state = zone.id,
                );
              }).toSet(),
              myLocationEnabled: false,
              zoomControlsEnabled: true,
              mapToolbarEnabled: false,
            ),
          ),
          // Zone list sidebar
          Container(
            width: 360,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(left: BorderSide(color: Colors.grey[300]!)),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.map, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Zones (${zones.length})',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: zones.length,
                    itemBuilder: (context, index) {
                      final zone = zones[index];
                      final isSelected = selectedZone == zone.id;
                      return Container(
                        decoration: BoxDecoration(
                          color: isSelected ? zone.color.withOpacity(0.08) : null,
                          border: Border(
                            bottom: BorderSide(color: Colors.grey[100]!),
                          ),
                        ),
                        child: ListTile(
                          leading: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: zone.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          title: Text(zone.name, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                          subtitle: Text(
                            '${zone.serviceTypes.join(", ")} | ${zone.pricingMultiplier}x',
                            style: const TextStyle(fontSize: 11),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Switch(
                                value: zone.isActive,
                                onChanged: (v) {
                                  final current = ref.read(_zonesProvider);
                                  ref.read(_zonesProvider.notifier).state = current.map((z) {
                                    if (z.id != zone.id) return z;
                                    return _ZoneData(
                                      id: z.id,
                                      name: z.name,
                                      serviceTypes: z.serviceTypes,
                                      pricingMultiplier: z.pricingMultiplier,
                                      color: z.color,
                                      isActive: v,
                                      polygon: z.polygon,
                                    );
                                  }).toList();
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit, size: 18),
                                onPressed: () => context.push('/zones/${zone.id}'),
                              ),
                            ],
                          ),
                          onTap: () => ref.read(_selectedZoneProvider.notifier).state = zone.id,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
