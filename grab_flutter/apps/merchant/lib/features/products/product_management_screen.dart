import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String category;
  final int stock;
  final String? imageUrl;
  final String? sku;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.stock,
    this.imageUrl,
    this.sku,
  });

  Product copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? category,
    int? stock,
    String? imageUrl,
    String? sku,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
      stock: stock ?? this.stock,
      imageUrl: imageUrl ?? this.imageUrl,
      sku: sku ?? this.sku,
    );
  }
}

final _selectedCategoryProvider = StateProvider<String>((ref) => 'All');

final _productsProvider =
    StateProvider<List<Product>>((ref) => [
          const Product(
            id: 'p-1',
            name: 'Organic Coffee Beans',
            description: 'Premium Arabica beans, 500g',
            price: 18.99,
            category: 'Beverages',
            stock: 45,
            sku: 'BEV-001',
          ),
          const Product(
            id: 'p-2',
            name: 'Green Tea',
            description: 'Japanese matcha green tea, 250g',
            price: 12.99,
            category: 'Beverages',
            stock: 8,
            sku: 'BEV-002',
          ),
          const Product(
            id: 'p-3',
            name: 'Protein Bar',
            description: 'Chocolate peanut butter, 60g',
            price: 3.99,
            category: 'Snacks',
            stock: 120,
            sku: 'SNK-001',
          ),
          const Product(
            id: 'p-4',
            name: 'Trail Mix',
            description: 'Mixed nuts and dried fruits, 200g',
            price: 7.49,
            category: 'Snacks',
            stock: 0,
            sku: 'SNK-002',
          ),
          const Product(
            id: 'p-5',
            name: 'Vitamin C',
            description: '1000mg tablets, 60 count',
            price: 15.99,
            category: 'Health',
            stock: 30,
            sku: 'HLT-001',
          ),
        ]);

final _categoriesProvider = Provider<List<String>>((ref) {
  final products = ref.watch(_productsProvider);
  final categories = products.map((p) => p.category).toSet().toList();
  categories.sort();
  return ['All', ...categories];
});

class ProductManagementScreen extends ConsumerWidget {
  const ProductManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(_productsProvider);
    final selectedCategory = ref.watch(_selectedCategoryProvider);
    final categories = ref.watch(_categoriesProvider);

    final filteredProducts = selectedCategory == 'All'
        ? products
        : products.where((p) => p.category == selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.inventory_2),
            onPressed: () => context.push('/inventory'),
            tooltip: 'Inventory',
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final isSelected = category == selectedCategory;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (_) => ref
                        .read(_selectedCategoryProvider.notifier)
                        .state = category,
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: filteredProducts.isEmpty
                ? const Center(child: Text('No products in this category'))
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.75,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      return _ProductCard(
                        product: filteredProducts[index],
                        onTap: () => context.push(
                          '/products/${filteredProducts[index].id}',
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/products/new'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const _ProductCard({required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isOutOfStock = product.stock == 0;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                color: Colors.grey[200],
                child: Center(
                  child: Icon(
                    Icons.inventory_2,
                    size: 48,
                    color: Colors.grey[400],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '\$${product.price.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  _StockBadge(
                    stock: product.stock,
                    isOutOfStock: isOutOfStock,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StockBadge extends StatelessWidget {
  final int stock;
  final bool isOutOfStock;

  const _StockBadge({required this.stock, required this.isOutOfStock});

  @override
  Widget build(BuildContext context) {
    final color = isOutOfStock
        ? Colors.red
        : stock < 10
            ? Colors.orange
            : Colors.green;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        isOutOfStock ? 'Out of Stock' : 'Stock: $stock',
        style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w500),
      ),
    );
  }
}
