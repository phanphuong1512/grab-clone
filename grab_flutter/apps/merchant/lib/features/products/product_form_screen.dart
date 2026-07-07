import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

final _nameProvider = StateProvider<String>((ref) => '');
final _descriptionProvider = StateProvider<String>((ref) => '');
final _priceProvider = StateProvider<String>((ref) => '');
final _weightProvider = StateProvider<String>((ref) => '');
final _skuProvider = StateProvider<String>((ref) => '');
final _stockProvider = StateProvider<String>((ref) => '');
final _imageProvider = StateProvider<XFile?>((ref) => null);
final _isLoadingProvider = StateProvider<bool>((ref) => false);

class ProductFormScreen extends ConsumerWidget {
  final String? productId;

  const ProductFormScreen({super.key, this.productId});

  bool get isEditing => productId != null && productId!.isNotEmpty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = ref.watch(_imageProvider);
    final isLoading = ref.watch(_isLoadingProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Product' : 'Add Product'),
        actions: isEditing
            ? [
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _confirmDelete(context, ref),
                ),
              ]
            : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ImagePickerSection(image: image),
            const SizedBox(height: 16),
            TextFormField(
              onChanged: (v) =>
                  ref.read(_nameProvider.notifier).state = v,
              decoration: const InputDecoration(labelText: 'Product Name'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              onChanged: (v) =>
                  ref.read(_descriptionProvider.notifier).state = v,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    onChanged: (v) =>
                        ref.read(_priceProvider.notifier).state = v,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Price',
                      prefixText: '\$ ',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    onChanged: (v) =>
                        ref.read(_weightProvider.notifier).state = v,
                    decoration: const InputDecoration(
                      labelText: 'Weight',
                      hintText: 'e.g., 500g',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    onChanged: (v) =>
                        ref.read(_skuProvider.notifier).state = v,
                    decoration: const InputDecoration(
                      labelText: 'SKU',
                      hintText: 'e.g., BEV-001',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    onChanged: (v) =>
                        ref.read(_stockProvider.notifier).state = v,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Stock Quantity'),
                  ),
                ),
              ],
            ),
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
                  : Text(isEditing ? 'Update Product' : 'Add Product'),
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

    if (double.tryParse(price) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid price')),
      );
      return;
    }

    ref.read(_isLoadingProvider.notifier).state = true;

    try {
      // TODO: Save product via API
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

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product'),
        content: const Text(
          'Are you sure you want to delete this product? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              // TODO: Delete product via API
              Navigator.pop(context);
              context.pop();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _ImagePickerSection extends ConsumerWidget {
  final XFile? image;

  const _ImagePickerSection({required this.image});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InkWell(
      onTap: () async {
        final picker = ImagePicker();
        final file = await picker.pickImage(source: ImageSource.gallery);
        if (file != null) {
          ref.read(_imageProvider.notifier).state = file;
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 160,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
          color: Colors.grey[100],
        ),
        child: image != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle,
                          size: 48, color: Colors.green),
                      const SizedBox(height: 8),
                      Text(image!.name),
                    ],
                  ),
                ),
              )
            : const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo, size: 48, color: Colors.grey),
                  SizedBox(height: 8),
                  Text('Tap to add product image'),
                ],
              ),
      ),
    );
  }
}
