import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_card.dart';

/// Redesigned GrabCar/Bike main search page matching screenshot image3.png
class RideScreen extends ConsumerWidget {
  const RideScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentPlaces = [
      {
        'title': 'Ngo Thi Nham Apartment - Block CT2',
        'subtitle': 'Ngo Thi Nham St., Ha Dong Ward, Ha Noi City, 1...'
      },
      {
        'title': 'Ham Tru An Coffee - 78 Trung Tien Alley',
        'subtitle': '78 Ngõ Trung Tiền, Van Mieu-Quoc Tu Giam Wa...'
      },
      {
        'title': '114-H2/37 Kim Ma Thuong St.',
        'subtitle': '114-H2 Kim Mã Thượng, Ngoc Ha Ward, Ha Noi...'
      }
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: CustomScrollView(
        slivers: [
          // Header with back arrow and Map icon
          SliverAppBar(
            pinned: true,
            backgroundColor: const Color(0xFF009C48),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => context.pop(),
            ),
            actions: [
              TextButton.icon(
                onPressed: () => context.push('/ride/pickup'),
                icon: const Icon(Icons.map, color: Colors.white, size: 18),
                label: const Text('Map', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
            expandedHeight: 140,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: const Color(0xFF009C48),
                padding: const EdgeInsets.fromLTRB(16, 64, 16, 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Where to search container
                    GestureDetector(
                      onTap: () => context.push('/ride/pickup'),
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.location_on, color: Colors.red, size: 22),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'Where to?',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.calendar_today_outlined, color: Colors.grey[700], size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Later',
                                    style: TextStyle(
                                      color: Colors.grey[800],
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // EV Car promotion banner
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF007533), Color(0xFF00A251)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Book EV Car',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Affordable price, book now! ➔',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    // "RẺ QUÁÁÁ!" Styled Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFC107),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
                        ],
                      ),
                      child: const Text(
                        'RẺ QUÁÁÁ!',
                        style: TextStyle(
                          color: Color(0xFF007533),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Recent Places List
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final place = recentPlaces[index];
                return Column(
                  children: [
                    ListTile(
                      onTap: () => context.push('/ride/pickup'),
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.location_on_outlined, color: Colors.grey[600], size: 20),
                      ),
                      title: Text(
                        place['title']!,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      subtitle: Text(
                        place['subtitle']!,
                        style: TextStyle(color: Colors.grey[500], fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Icon(Icons.keyboard_arrow_right, color: Colors.grey[300]),
                    ),
                    const Divider(indent: 72, height: 1),
                  ],
                );
              },
              childCount: recentPlaces.length,
            ),
          ),

          // Sync Calendar card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Color(0xFFE8F0FE),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.airplanemode_active,
                        color: Color(0xFF0077FF),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Worried about missing a flight?',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'We got you. Sync calendar',
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.keyboard_arrow_right, color: Colors.grey[400]),
                  ],
                ),
              ),
            ),
          ),

          // "Rides with offers" section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Text(
                    'Rides with offers',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.arrow_circle_right, color: Colors.grey[400], size: 18),
                ],
              ),
            ),
          ),

          // Rides offers horizontal list
          SliverToBoxAdapter(
            child: SizedBox(
              height: 160,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _OfferCard(
                    title: 'The Garden Mễ Trì',
                    discount: '25% Off',
                    color: Colors.pink[50]!,
                    badgeColor: Colors.pink,
                  ),
                  const SizedBox(width: 12),
                  _OfferCard(
                    title: 'Hanoi Centerpoint',
                    discount: '20% Off',
                    color: Colors.blue[50]!,
                    badgeColor: Colors.blue,
                  ),
                  const SizedBox(width: 12),
                  _OfferCard(
                    title: 'LOTTE Dep. Store',
                    discount: '25% Off',
                    color: Colors.orange[50]!,
                    badgeColor: Colors.orange,
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({
    required this.title,
    required this.discount,
    required this.color,
    required this.badgeColor,
  });

  final String title;
  final String discount;
  final Color color;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              discount,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10),
            ),
          ),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
