import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../food/food_history_screen.dart';
import '../ride/ride_history_screen.dart';

/// Combined activity screen showing ride and food history tabs
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Activity',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          bottom: const TabBar(
            indicatorColor: Color(0xFF00B14F),
            labelColor: Color(0xFF00B14F),
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(text: 'Rides'),
              Tab(text: 'Food'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            RideHistoryScreen(showAppBar: false),
            FoodHistoryScreen(showAppBar: false),
          ],
        ),
      ),
    );
  }
}
