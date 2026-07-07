import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// Mock data models
class MenuCategory {
  final String id;
  final String name;
  final int sortOrder;
  final List<MenuItem> items;

  const MenuCategory({
    required this.id,
    required this.name,
    required this.sortOrder,
    this.items = const [],
  });

  MenuCategory copyWith({
    String? id,
    String? name,
    int? sortOrder,
    List<MenuItem>? items,
  }) {
    return MenuCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      items: items ?? this.items,
    );
  }
}

class MenuItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final String? imageUrl;
  final bool isAvailable;
  final List<String> dietaryTags;

  const MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.imageUrl,
    this.isAvailable = true,
    this.dietaryTags = const [],
  });

  MenuItem copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    bool? isAvailable,
    List<String>? dietaryTags,
  }) {
    return MenuItem(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
      dietaryTags: dietaryTags ?? this.dietaryTags,
    );
  }
}

// Mock data provider
final _categoriesProvider =
    StateNotifierProvider<_CategoriesNotifier, List<MenuCategory>>((ref) {
  return _CategoriesNotifier();
});

class _CategoriesNotifier extends StateNotifier<List<MenuCategory>> {
  _CategoriesNotifier()
      : super([
          MenuCategory(
            id: 'cat-1',
            name: 'Appetizers',
            sortOrder: 0,
            items: [
              const MenuItem(
                id: 'item-1',
                name: 'Spring Rolls',
                description: 'Crispy vegetable spring rolls',
                price: 8.99,
                dietaryTags: ['Vegetarian'],
              ),
              const MenuItem(
                id: 'item-2',
                name: 'Chicken Wings',
                description: 'Spicy buffalo wings',
                price: 12.99,
              ),
            ],
          ),
          MenuCategory(
            id: 'cat-2',
            name: 'Main Course',
            sortOrder: 1,
            items: [
              const MenuItem(
                id: 'item-3',
                name: 'Grilled Salmon',
                description: 'Atlantic salmon with vegetables',
                price: 24.99,
                dietaryTags: ['Gluten-Free'],
              ),
              const MenuItem(
                id: 'item-4',
                name: 'Pasta Carbonara',
                description: 'Creamy carbonara with bacon',
                price: 18.99,
                isAvailable: false,
              ),
            ],
          ),
          MenuCategory(
            id: 'cat-3',
            name: 'Desserts',
            sortOrder: 2,
            items: [
              const MenuItem(
                id: 'item-5',
                name: 'Chocolate Cake',
                description: 'Rich dark chocolate cake',
                price: 9.99,
                dietaryTags: ['Vegetarian'],
              ),
            ],
          ),
        ]);

  void reorder(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final updated = List<MenuCategory>.from(state);
    final item = updated.removeAt(oldIndex);
    updated.insert(newIndex, item);
    state = updated
        .asMap()
        .entries
        .map((e) => e.value.copyWith(sortOrder: e.key))
        .toList();
  }

  void toggleItemAvailability(String categoryId, String itemId) {
    state = state.map((category) {
      if (category.id != categoryId) return category;
      return category.copyWith(
        items: category.items.map((item) {
          if (item.id != itemId) return item;
          return item.copyWith(isAvailable: !item.isAvailable);
        }).toList(),
      );
    }).toList();
  }

  void deleteCategory(String categoryId) {
    state = state.where((c) => c.id != categoryId).toList();
  }

  void deleteItem(String categoryId, String itemId) {
    state = state.map((category) {
      if (category.id != categoryId) return category;
      return category.copyWith(
        items: category.items.where((item) => item.id != itemId).toList(),
      );
    }).toList();
  }
}

class MenuManagementScreen extends ConsumerWidget {
  const MenuManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(_categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/menu/category'),
            tooltip: 'Add Category',
          ),
        ],
      ),
      body: categories.isEmpty
          ? const Center(
              child: Text('No categories yet. Add one to get started.'),
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: categories.length,
              onReorder: (oldIndex, newIndex) {
                ref
                    .read(_categoriesProvider.notifier)
                    .reorder(oldIndex, newIndex);
              },
              itemBuilder: (context, index) {
                final category = categories[index];
                return _CategoryCard(
                  key: ValueKey(category.id),
                  category: category,
                  onDelete: () {
                    ref
                        .read(_categoriesProvider.notifier)
                        .deleteCategory(category.id);
                  },
                  onToggleItem: (itemId) {
                    ref
                        .read(_categoriesProvider.notifier)
                        .toggleItemAvailability(category.id, itemId);
                  },
                  onDeleteItem: (itemId) {
                    ref
                        .read(_categoriesProvider.notifier)
                        .deleteItem(category.id, itemId);
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/menu/category'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _CategoryCard extends StatefulWidget {
  final MenuCategory category;
  final VoidCallback onDelete;
  final ValueChanged<String> onToggleItem;
  final ValueChanged<String> onDeleteItem;

  const _CategoryCard({
    super.key,
    required this.category,
    required this.onDelete,
    required this.onToggleItem,
    required this.onDeleteItem,
  });

  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.drag_handle),
            title: Text(
              widget.category.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('${widget.category.items.length} items'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, size: 20),
                  onPressed: () => context.push(
                    '/menu/category/${widget.category.id}',
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                  onPressed: widget.onDelete,
                ),
                IconButton(
                  icon: Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                  ),
                  onPressed: () => setState(() => _isExpanded = !_isExpanded),
                ),
              ],
            ),
          ),
          if (_isExpanded) ...[
            const Divider(height: 1),
            ...widget.category.items.map(
              (item) => _MenuItemTile(
                item: item,
                onToggle: () => widget.onToggleItem(item.id),
                onDelete: () => widget.onDeleteItem(item.id),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: OutlinedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Add Item'),
                onPressed: () => context.push(
                  '/menu/item?categoryId=${widget.category.id}',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MenuItemTile extends StatelessWidget {
  final MenuItem item;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _MenuItemTile({
    required this.item,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: item.isAvailable ? Colors.green[100] : Colors.red[100],
        child: Icon(
          item.isAvailable ? Icons.check : Icons.close,
          color: item.isAvailable ? Colors.green : Colors.red,
          size: 20,
        ),
      ),
      title: Text(item.name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('\$${item.price.toStringAsFixed(2)}'),
          if (item.dietaryTags.isNotEmpty)
            Wrap(
              spacing: 4,
              children: item.dietaryTags
                  .map((tag) => Chip(
                        label: Text(tag, style: const TextStyle(fontSize: 10)),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ))
                  .toList(),
            ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Switch(
            value: item.isAvailable,
            onChanged: (_) => onToggle(),
            activeColor: Colors.green,
          ),
          IconButton(
            icon: const Icon(Icons.edit, size: 20),
            onPressed: () => context.push('/menu/item/${item.id}'),
          ),
          IconButton(
            icon: const Icon(Icons.delete, size: 20, color: Colors.red),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
