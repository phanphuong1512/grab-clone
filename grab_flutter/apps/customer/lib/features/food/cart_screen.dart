import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_button.dart';
import 'package:shared/widgets/grab_card.dart';
import 'package:shared/utils/formatters.dart';
import 'restaurant_detail_screen.dart';

/// Redesigned Food cart screen connected to actual Riverpod cart state
class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(foodCartProvider);
    final totalItems = cart.values.fold(0, (sum, val) => sum + val);

    final names = [
      'BBQ Chicken Wings (4pcs)',
      'Phở Bò Đặc Biệt',
      'Bánh Mì Huỳnh Hoa Thập Cẩm',
      'Cơm Tấm Sườn Bì Chả',
      'Trà Sữa Phúc Long Lớn',
      'Spaghetti Bolognese',
      'Cheese Burger Classic',
      'Pizza Pepperoni Large',
      'Gỏi Cuốn Tôm Thịt (3pcs)',
      'Cà Phê Sữa Đá Sài Gòn'
    ];

    final subtotal = cart.entries.fold(0, (sum, entry) {
      final index = int.tryParse(entry.key.replaceAll('item-', '')) ?? 0;
      final price = (index + 1) * 25000;
      return sum + (price * entry.value);
    });

    final deliveryFee = subtotal > 100000 ? 0 : 15000;
    final discount = subtotal > 150000 ? 25000 : 0;
    final total = subtotal + deliveryFee - discount;

    if (totalItems == 0) {
      return Scaffold(
        appBar: AppBar(title: const Text('Your Cart')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey[300]),
              const SizedBox(height: 16),
              const Text(
                'Your cart is empty',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Browse restaurants and add items to your cart!',
                style: TextStyle(color: Colors.grey[500], fontSize: 13),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: 180,
                child: GrabButton(
                  onPressed: () => context.pop(),
                  text: 'Find Restaurants',
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        title: const Text('Your Cart', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Restaurant summary card
            GrabCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.grabGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.restaurant, color: AppColors.grabGreen),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'GrabFood Select - BBQ & Local Foods',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Deliver to: 36 Hoang Ngoc Phach St.',
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Cart Items List
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cart.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, idx) {
                final entry = cart.entries.elementAt(idx);
                final itemId = entry.key;
                final qty = entry.value;
                final index = int.tryParse(itemId.replaceAll('item-', '')) ?? 0;
                final itemName = names[index % names.length];
                final itemPrice = (index + 1) * 25000;

                return GrabCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.fastfood, color: Colors.grey),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              itemName,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${itemPrice.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')} ₫',
                              style: TextStyle(color: Colors.grey[600], fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Quantity selector
                      Container(
                        height: 28,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!, width: 1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                              icon: const Icon(Icons.remove, size: 14, color: Colors.black54),
                              onPressed: () {
                                final newCart = Map<String, int>.from(cart);
                                if (qty == 1) {
                                  newCart.remove(itemId);
                                } else {
                                  newCart[itemId] = qty - 1;
                                }
                                ref.read(foodCartProvider.notifier).state = newCart;
                              },
                            ),
                            Text(
                              '$qty',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                              icon: const Icon(Icons.add, size: 14, color: AppColors.grabGreen),
                              onPressed: () {
                                final newCart = Map<String, int>.from(cart);
                                newCart[itemId] = qty + 1;
                                ref.read(foodCartProvider.notifier).state = newCart;
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // Price Breakdown Card
            GrabCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _PriceRow(label: 'Subtotal', value: Formatters.currency(subtotal.toDouble())),
                  const SizedBox(height: 10),
                  _PriceRow(
                    label: 'Delivery Fee',
                    value: deliveryFee == 0 ? 'Free' : Formatters.currency(deliveryFee.toDouble()),
                    valueColor: deliveryFee == 0 ? AppColors.grabGreen : null,
                  ),
                  if (discount > 0) ...[
                    const SizedBox(height: 10),
                    _PriceRow(
                      label: 'Promo Discount',
                      value: '- ${Formatters.currency(discount.toDouble())}',
                      valueColor: AppColors.grabGreen,
                    ),
                  ],
                  const Divider(height: 24),
                  _PriceRow(
                    label: 'Total',
                    value: Formatters.currency(total.toDouble()),
                    isBold: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, -2))],
        ),
        child: GrabButton(
          onPressed: () => context.push('/food/checkout'),
          text: 'Proceed to Checkout - ${Formatters.currency(total.toDouble())}',
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            fontSize: isBold ? 16 : 14,
            color: isBold ? Colors.black : Colors.grey[700],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            fontSize: isBold ? 16 : 14,
            color: valueColor ?? (isBold ? Colors.black : Colors.black87),
          ),
        ),
      ],
    );
  }
}
