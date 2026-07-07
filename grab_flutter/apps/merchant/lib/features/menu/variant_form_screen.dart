import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class VariantOption {
  final String id;
  final String name;
  final double priceModifier;

  const VariantOption({
    required this.id,
    required this.name,
    required this.priceModifier,
  });

  VariantOption copyWith({
    String? id,
    String? name,
    double? priceModifier,
  }) {
    return VariantOption(
      id: id ?? this.id,
      name: name ?? this.name,
      priceModifier: priceModifier ?? this.priceModifier,
    );
  }
}

class VariantGroup {
  final String id;
  final String name;
  final List<VariantOption> options;

  const VariantGroup({
    required this.id,
    required this.name,
    this.options = const [],
  });

  VariantGroup copyWith({
    String? id,
    String? name,
    List<VariantOption>? options,
  }) {
    return VariantGroup(
      id: id ?? this.id,
      name: name ?? this.name,
      options: options ?? this.options,
    );
  }
}

final _variantGroupsProvider =
    StateProvider<List<VariantGroup>>((ref) => [
          VariantGroup(
            id: 'vg-1',
            name: 'Size',
            options: [
              const VariantOption(id: 'vo-1', name: 'Small', priceModifier: 0),
              const VariantOption(
                  id: 'vo-2', name: 'Medium', priceModifier: 2.00),
              const VariantOption(
                  id: 'vo-3', name: 'Large', priceModifier: 4.00),
            ],
          ),
          VariantGroup(
            id: 'vg-2',
            name: 'Toppings',
            options: [
              const VariantOption(
                  id: 'vo-4', name: 'Extra Cheese', priceModifier: 1.50),
              const VariantOption(
                  id: 'vo-5', name: 'Mushrooms', priceModifier: 1.00),
            ],
          ),
        ]);

final _isLoadingProvider = StateProvider<bool>((ref) => false);

class VariantFormScreen extends ConsumerWidget {
  final String? variantId;
  final String itemId;

  const VariantFormScreen({
    super.key,
    this.variantId,
    required this.itemId,
  });

  bool get isEditing => variantId != null && variantId!.isNotEmpty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final variantGroups = ref.watch(_variantGroupsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Variants'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddGroupDialog(context, ref),
            tooltip: 'Add Variant Group',
          ),
        ],
      ),
      body: variantGroups.isEmpty
          ? const Center(
              child: Text('No variant groups. Add one to get started.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: variantGroups.length,
              itemBuilder: (context, index) {
                final group = variantGroups[index];
                return _VariantGroupCard(
                  group: group,
                  onDeleteGroup: () {
                    ref.read(_variantGroupsProvider.notifier).state =
                        variantGroups
                            .where((g) => g.id != group.id)
                            .toList();
                  },
                  onAddOption: () =>
                      _showAddOptionDialog(context, ref, group.id),
                  onDeleteOption: (optionId) {
                    ref.read(_variantGroupsProvider.notifier).state =
                        variantGroups.map((g) {
                      if (g.id != group.id) return g;
                      return g.copyWith(
                        options: g.options
                            .where((o) => o.id != optionId)
                            .toList(),
                      );
                    }).toList();
                  },
                );
              },
            ),
    );
  }

  void _showAddGroupDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Variant Group'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Group Name',
            hintText: 'e.g., Size, Toppings, Spice Level',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                final groups = ref.read(_variantGroupsProvider);
                ref.read(_variantGroupsProvider.notifier).state = [
                  ...groups,
                  VariantGroup(
                    id: 'vg-${DateTime.now().millisecondsSinceEpoch}',
                    name: controller.text.trim(),
                  ),
                ];
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showAddOptionDialog(
    BuildContext context,
    WidgetRef ref,
    String groupId,
  ) {
    final nameController = TextEditingController();
    final priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Variant Option'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Option Name',
                hintText: 'e.g., Large, Extra Cheese',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Price Modifier',
                prefixText: '\$ ',
                hintText: '0.00',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameController.text.trim();
              final price = double.tryParse(priceController.text) ?? 0.0;

              if (name.isNotEmpty) {
                final groups = ref.read(_variantGroupsProvider);
                ref.read(_variantGroupsProvider.notifier).state =
                    groups.map((g) {
                  if (g.id != groupId) return g;
                  return g.copyWith(
                    options: [
                      ...g.options,
                      VariantOption(
                        id: 'vo-${DateTime.now().millisecondsSinceEpoch}',
                        name: name,
                        priceModifier: price,
                      ),
                    ],
                  );
                }).toList();
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _VariantGroupCard extends StatelessWidget {
  final VariantGroup group;
  final VoidCallback onDeleteGroup;
  final VoidCallback onAddOption;
  final ValueChanged<String> onDeleteOption;

  const _VariantGroupCard({
    required this.group,
    required this.onDeleteGroup,
    required this.onAddOption,
    required this.onDeleteOption,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    group.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                  onPressed: onDeleteGroup,
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...group.options.map(
              (option) => ListTile(
                dense: true,
                title: Text(option.name),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      option.priceModifier == 0
                          ? 'Base price'
                          : '+\$${option.priceModifier.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: option.priceModifier == 0
                            ? Colors.grey
                            : Colors.green,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => onDeleteOption(option.id),
                    ),
                  ],
                ),
              ),
            ),
            TextButton.icon(
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Option'),
              onPressed: onAddOption,
            ),
          ],
        ),
      ),
    );
  }
}
