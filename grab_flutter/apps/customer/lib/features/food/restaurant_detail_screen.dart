import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_button.dart';
import 'package:shared/widgets/grab_card.dart';

// Simple Riverpod state to manage cart quantities for the current restaurant
final foodCartProvider = StateProvider<Map<String, int>>((ref) => {});

/// Redesigned Restaurant detail screen with high-fidelity menu lists
class RestaurantDetailScreen extends ConsumerWidget {
  const RestaurantDetailScreen({super.key, required this.restaurantId});

  final String restaurantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(foodCartProvider);
    final totalItems = cart.values.fold(0, (sum, val) => sum + val);
    final totalPrice = cart.entries.fold(0, (sum, entry) {
      final index = int.tryParse(entry.key.replaceAll('item-', '')) ?? 0;
      final price = (index + 1) * 25000;
      return sum + (price * entry.value);
    });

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

    final descriptions = [
      'Crispy chicken wings glazed in traditional honey BBQ sauce.',
      'Traditional beef soup noodles served with rare beef slices and brisket.',
      'Signature bread loaded with premium layers of meats, pate, and butter.',
      'Broken rice served with grilled pork chop, shredded pork skin, and egg cake.',
      'Signature premium black milk tea with rich milk flavor.',
      'Italian pasta served with minced beef in fresh tomato sauce.',
      'Juicy beef patty, melted cheddar cheese, lettuce, tomato, special sauce.',
      'Classic pizza loaded with pepperoni slices and mozzarella cheese.',
      'Fresh summer rolls with shrimp, pork, fresh herbs and peanut dip.',
      'Strong local iced coffee filtered with sweet condensed milk.'
    ];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Banner Sliver AppBar
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.grabGreen,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => context.pop(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.share, color: Colors.white),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.search, color: Colors.white),
                onPressed: () {},
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: const Color(0xFF0F3E2F),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Mock food pattern background
                    Opacity(
                      opacity: 0.15,
                      child: Center(
                        child: Icon(
                          Icons.restaurant,
                          size: 140,
                          color: Colors.white.withOpacity(0.5),
                        ),
                      ),
                    ),
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.black54, Colors.transparent],
                          begin: Alignment.bottomCenter,
                          end: Alignment.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Restaurant Info Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'GrabFood Select - BBQ & Local Foods',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 18, color: Colors.amber),
                      const SizedBox(width: 4),
                      const Text(
                        '4.8',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '(500+ ratings)',
                        style: TextStyle(color: Colors.grey[500], fontSize: 13),
                      ),
                      const SizedBox(width: 16),
                      Icon(Icons.access_time, size: 18, color: Colors.grey[500]),
                      const SizedBox(width: 4),
                      const Text(
                        '20-30 min',
                        style: TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.delivery_dining, size: 18, color: AppColors.grabGreen),
                      const SizedBox(width: 4),
                      const Text(
                        'Free delivery on orders over 100k',
                        style: TextStyle(
                          color: AppColors.grabGreen,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '123 Nguyen Hue St., District 1, Ho Chi Minh City',
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: Divider(thickness: 6, color: Color(0xFFF1F3F5))),

          // Menu Category title
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'Popular Items',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
          ),

          // Menu List
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final itemId = 'item-$index';
                final qty = cart[itemId] ?? 0;
                final itemName = names[index % names.length];
                final itemDesc = descriptions[index % descriptions.length];
                final itemPrice = (index + 1) * 25000;

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Item info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  itemName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  itemDesc,
                                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${itemPrice.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')} ₫',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Food photo placeholder with +Add or Quantity controller
                          Column(
                            children: [
                              Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Icon(Icons.fastfood_outlined, color: Colors.grey[400]),
                                ),
                              ),
                              const SizedBox(height: 8),
                              qty == 0
                                  ? InkWell(
                                      onTap: () {
                                        final newCart = Map<String, int>.from(cart);
                                        newCart[itemId] = 1;
                                        ref.read(foodCartProvider.notifier).state = newCart;
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          border: Border.all(color: AppColors.grabGreen, width: 1.5),
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        child: const Text(
                                          '+ Add',
                                          style: TextStyle(
                                            color: AppColors.grabGreen,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    )
                                  : Container(
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        border: Border.all(color: AppColors.grabGreen, width: 1.5),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                                            icon: const Icon(Icons.remove, size: 14, color: AppColors.grabGreen),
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
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                              color: Colors.black,
                                            ),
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
                        ],
                      ),
                    ),
                    const Divider(indent: 16, endIndent: 16),
                  ],
                );
              },
              childCount: 10,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
      bottomNavigationBar: totalItems > 0
          ? Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: GrabButton(
                onPressed: () => context.push('/food/cart'),
                text: 'View Cart ($totalItems items) - ${totalPrice.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')} ₫',
                icon: Icons.shopping_cart,
              ),
            )
          : null,
    );
  }
}
