import 'package:flutter/material.dart';

class VehicleManagementScreen extends StatefulWidget {
  const VehicleManagementScreen({super.key});

  @override
  State<VehicleManagementScreen> createState() =>
      _VehicleManagementScreenState();
}

class _VehicleManagementScreenState extends State<VehicleManagementScreen> {
  final _vehicles = [
    _VehicleData(
      make: 'Toyota',
      model: 'Vios',
      year: '2022',
      plateNumber: 'ABC 1234',
      color: 'White',
      type: 'car',
      isActive: true,
      isVerified: true,
    ),
    _VehicleData(
      make: 'Honda',
      model: 'EX5',
      year: '2023',
      plateNumber: 'XYZ 5678',
      color: 'Black',
      type: 'motorcycle',
      isActive: false,
      isVerified: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehicle Management'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _vehicles.length,
              itemBuilder: (context, index) {
                return _buildVehicleCard(_vehicles[index], index);
              },
            ),
          ),
          _buildAddVehicleButton(),
        ],
      ),
    );
  }

  Widget _buildVehicleCard(_VehicleData vehicle, int index) {
    final icon = switch (vehicle.type) {
      'car' => Icons.directions_car,
      'motorcycle' => Icons.two_wheeler,
      'bicycle' => Icons.pedal_bike,
      'van' => Icons.local_shipping,
      _ => Icons.directions_car,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: vehicle.isActive
                        ? const Color(0xFF00B14F).withAlpha(20)
                        : Colors.grey.shade800,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: vehicle.isActive
                        ? const Color(0xFF00B14F)
                        : Colors.grey,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '${vehicle.make} ${vehicle.model}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (vehicle.isActive)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF00B14F).withAlpha(30),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Active',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF00B14F),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${vehicle.year} | ${vehicle.color}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        _showEditVehicleSheet(context, vehicle, index);
                      case 'activate':
                        _setActiveVehicle(index);
                      case 'delete':
                        _confirmDelete(context, index);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Text('Edit'),
                    ),
                    if (!vehicle.isActive)
                      const PopupMenuItem(
                        value: 'activate',
                        child: Text('Set as Active'),
                      ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        'Delete',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildDetailChip(
                  icon: Icons.pin,
                  label: vehicle.plateNumber,
                ),
                _buildDetailChip(
                  icon: Icons.verified,
                  label: vehicle.isVerified ? 'Verified' : 'Pending',
                  color: vehicle.isVerified
                      ? const Color(0xFF00B14F)
                      : Colors.orange,
                ),
                _buildDetailChip(
                  icon: Icons.directions_car,
                  label: vehicle.type[0].toUpperCase() +
                      vehicle.type.substring(1),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailChip({
    required IconData icon,
    required String label,
    Color? color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color ?? Colors.grey.shade400),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color ?? Colors.grey.shade400,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildAddVehicleButton() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _showAddVehicleSheet(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Vehicle'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              foregroundColor: const Color(0xFF00B14F),
              side: const BorderSide(color: Color(0xFF00B14F)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _setActiveVehicle(int index) {
    setState(() {
      final updated = <_VehicleData>[];
      for (var i = 0; i < _vehicles.length; i++) {
        final v = _vehicles[i];
        updated.add(
          _VehicleData(
            make: v.make,
            model: v.model,
            year: v.year,
            plateNumber: v.plateNumber,
            color: v.color,
            type: v.type,
            isActive: i == index,
            isVerified: v.isVerified,
          ),
        );
      }
      _vehicles
        ..clear()
        ..addAll(updated);
    });
  }

  void _confirmDelete(BuildContext context, int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Vehicle'),
        content: Text(
          'Are you sure you want to remove '
          '${_vehicles[index].make} ${_vehicles[index].model}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _vehicles.removeAt(index);
              });
              Navigator.pop(context);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditVehicleSheet(
    BuildContext context,
    _VehicleData vehicle,
    int index,
  ) {
    _showVehicleForm(context, vehicle: vehicle, index: index);
  }

  void _showAddVehicleSheet(BuildContext context) {
    _showVehicleForm(context);
  }

  void _showVehicleForm(
    BuildContext context, {
    _VehicleData? vehicle,
    int? index,
  }) {
    final makeController = TextEditingController(text: vehicle?.make);
    final modelController = TextEditingController(text: vehicle?.model);
    final yearController = TextEditingController(text: vehicle?.year);
    final plateController = TextEditingController(text: vehicle?.plateNumber);
    final colorController = TextEditingController(text: vehicle?.color);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade600,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  vehicle != null ? 'Edit Vehicle' : 'Add Vehicle',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: makeController,
                  decoration: const InputDecoration(
                    labelText: 'Make (e.g., Toyota)',
                    prefixIcon: Icon(Icons.business),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: modelController,
                  decoration: const InputDecoration(
                    labelText: 'Model (e.g., Vios)',
                    prefixIcon: Icon(Icons.directions_car),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: yearController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Year',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: plateController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Plate Number',
                    prefixIcon: Icon(Icons.pin),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: colorController,
                  decoration: const InputDecoration(
                    labelText: 'Color',
                    prefixIcon: Icon(Icons.palette),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    final newVehicle = _VehicleData(
                      make: makeController.text,
                      model: modelController.text,
                      year: yearController.text,
                      plateNumber: plateController.text,
                      color: colorController.text,
                      type: 'car',
                      isActive: _vehicles.isEmpty,
                      isVerified: false,
                    );

                    setState(() {
                      if (index != null) {
                        _vehicles[index] = newVehicle;
                      } else {
                        _vehicles.add(newVehicle);
                      }
                    });

                    Navigator.pop(context);
                  },
                  child: Text(vehicle != null ? 'Save Changes' : 'Add Vehicle'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _VehicleData {
  final String make;
  final String model;
  final String year;
  final String plateNumber;
  final String color;
  final String type;
  final bool isActive;
  final bool isVerified;

  const _VehicleData({
    required this.make,
    required this.model,
    required this.year,
    required this.plateNumber,
    required this.color,
    required this.type,
    required this.isActive,
    required this.isVerified,
  });
}
