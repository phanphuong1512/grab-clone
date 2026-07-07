import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_button.dart';

/// Menu item detail screen with customization options
class MenuItemScreen extends ConsumerStatefulWidget {
  const MenuItemScreen({super.key, required this.itemId});

  final String itemId;

  @override
  ConsumerState<MenuItemScreen> createState() => _MenuItemScreenState();
}

class _MenuItemScreenState extends ConsumerState<MenuItemScreen> {
  int _quantity = 1;
  String _notes = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Item Details')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 240,
              width: double.infinity,
              color: AppColors.grey200,
              child: const Center(
                child: Icon(Icons.fastfood, size: 64, color: AppColors.grey400),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Delicious Pho Bo',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Traditional Vietnamese beef noodle soup with fresh herbs and spices',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.grey600),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '65,000 ₫',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: AppColors.grabGreen,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const Divider(height: 32),
                  Text('Quantity', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton(
                        onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text('$_quantity', style: Theme.of(context).textTheme.titleLarge),
                      IconButton(
                        onPressed: () => setState(() => _quantity++),
                        icon: const Icon(Icons.add_circle_outline, color: AppColors.grabGreen),
                      ),
                    ],
                  ),
                  const Divider(height: 32),
                  Text('Special Instructions', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  TextField(
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'E.g., No cilantro, extra sauce...',
                    ),
                    onChanged: (value) => _notes = value,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppColors.white,
          boxShadow: [BoxShadow(color: AppColors.grey200, blurRadius: 8, offset: Offset(0, -2))],
        ),
        child: GrabButton(
          onPressed: () => Navigator.pop(context),
          text: 'Add to Cart - ${_quantity * 65000} ₫',
          icon: Icons.add_shopping_cart,
        ),
      ),
    );
  }
}
