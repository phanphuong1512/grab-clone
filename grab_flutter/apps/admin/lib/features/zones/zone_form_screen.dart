import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _adminAccent = Color(0xFF0F3460);

final _selectedServicesProvider = StateProvider<Set<String>>((ref) => {'ride', 'food'});

class ZoneFormScreen extends ConsumerStatefulWidget {
  const ZoneFormScreen({super.key, this.zoneId});

  final String? zoneId;

  @override
  ConsumerState<ZoneFormScreen> createState() => _ZoneFormScreenState();
}

class _ZoneFormScreenState extends ConsumerState<ZoneFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _multiplierController = TextEditingController(text: '1.0');

  bool get isEditing => widget.zoneId != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _nameController.text = 'KL City Center';
      _multiplierController.text = '1.0';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _multiplierController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedServices = ref.watch(_selectedServicesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Zone' : 'Create Zone')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Zone Details', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(labelText: 'Zone Name'),
                        validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      Text('Service Types', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: ['ride', 'food', 'express', 'mart', 'hotel'].map((svc) {
                          final isSelected = selectedServices.contains(svc);
                          return FilterChip(
                            label: Text(svc),
                            selected: isSelected,
                            onSelected: (v) {
                              final current = ref.read(_selectedServicesProvider);
                              ref.read(_selectedServicesProvider.notifier).state = v
                                  ? {...current, svc}
                                  : current.where((s) => s != svc).toSet();
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _multiplierController,
                        decoration: const InputDecoration(
                          labelText: 'Pricing Multiplier',
                          hintText: '1.0 = standard pricing',
                          suffixText: 'x',
                        ),
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Required';
                          final parsed = double.tryParse(v);
                          if (parsed == null || parsed <= 0) return 'Must be > 0';
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Zone Boundary', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Text(
                        'Draw the zone polygon on the map. Click points to define boundaries.',
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        height: 300,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.map, size: 48, color: Colors.grey),
                              SizedBox(height: 8),
                              Text('Map editor will render here', style: TextStyle(color: Colors.grey)),
                              Text('Use polygon drawing tools to define zone boundaries', style: TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        Navigator.pop(context);
                      }
                    },
                    child: Text(isEditing ? 'Update Zone' : 'Create Zone'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
