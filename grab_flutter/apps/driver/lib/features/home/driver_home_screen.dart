import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum DriverStatus { offline, online, busy }

class DriverHomeScreen extends ConsumerStatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  ConsumerState<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends ConsumerState<DriverHomeScreen>
    with SingleTickerProviderStateMixin {
  DriverStatus _driverStatus = DriverStatus.offline;
  bool _showHeatMap = false;
  int _currentNavIndex = 0;

  // Mock stats data
  final _todayEarnings = 128.50;
  final _tripsCompleted = 8;
  final _rating = 4.8;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildMap(),
          _buildTopStatsBar(),
          _buildHeatMapToggle(),
          _buildStatusIndicator(),
        ],
      ),
      floatingActionButton: _buildOnlineToggle(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildMap() {
    // Placeholder for Google Map integration
    return Container(
      color: const Color(0xFF1A1A2E),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.map_outlined,
              size: 80,
              color: Colors.grey.shade700,
            ),
            const SizedBox(height: 16),
            Text(
              'Map View',
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Google Maps integration',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
            if (_showHeatMap) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.orange.withAlpha(50),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.heat_pump, color: Colors.orange, size: 16),
                    SizedBox(width: 8),
                    Text(
                      'Heat Map Active',
                      style: TextStyle(color: Colors.orange, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
    // TODO: Replace with actual GoogleMap widget:
    // return GoogleMap(
    //   initialCameraPosition: CameraPosition(
    //     target: _currentPosition,
    //     zoom: 15,
    //   ),
    //   myLocationEnabled: true,
    //   myLocationButtonEnabled: true,
    //   heatmaps: _showHeatMap ? [_heatmap] : [],
    // );
  }

  Widget _buildTopStatsBar() {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 8,
      left: 16,
      right: 16,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                icon: Icons.attach_money,
                value: '\$${_todayEarnings.toStringAsFixed(2)}',
                label: 'Today',
              ),
              Container(
                width: 1,
                height: 36,
                color: Colors.grey.shade700,
              ),
              _buildStatItem(
                icon: Icons.directions_car,
                value: '$_tripsCompleted',
                label: 'Trips',
              ),
              Container(
                width: 1,
                height: 36,
                color: Colors.grey.shade700,
              ),
              _buildStatItem(
                icon: Icons.star,
                value: _rating.toString(),
                label: 'Rating',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: const Color(0xFF00B14F)),
            const SizedBox(width: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade400,
          ),
        ),
      ],
    );
  }

  Widget _buildHeatMapToggle() {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 80,
      right: 16,
      child: Column(
        children: [
          FloatingActionButton.small(
            heroTag: 'heat_map_toggle',
            backgroundColor: _showHeatMap ? Colors.orange : Colors.grey.shade800,
            onPressed: () {
              setState(() => _showHeatMap = !_showHeatMap);
            },
            child: Icon(
              Icons.heat_pump,
              color: _showHeatMap ? Colors.white : Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          FloatingActionButton.small(
            heroTag: 'my_location',
            backgroundColor: Colors.grey.shade800,
            onPressed: () {
              // TODO: Center map on current location
            },
            child: const Icon(Icons.my_location, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator() {
    final statusConfig = switch (_driverStatus) {
      DriverStatus.offline => (color: Colors.grey, label: 'Offline'),
      DriverStatus.online => (color: const Color(0xFF00B14F), label: 'Online'),
      DriverStatus.busy => (color: Colors.orange, label: 'Busy - In Trip'),
    };

    return Positioned(
      bottom: 100,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: statusConfig.color.withAlpha(40),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: statusConfig.color, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: statusConfig.color,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                statusConfig.label,
                style: TextStyle(
                  color: statusConfig.color,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOnlineToggle() {
    final isOnline = _driverStatus != DriverStatus.offline;

    return FloatingActionButton.extended(
      onPressed: _driverStatus == DriverStatus.busy
          ? null
          : () {
              setState(() {
                _driverStatus = isOnline
                    ? DriverStatus.offline
                    : DriverStatus.online;
              });
            },
      backgroundColor: isOnline
          ? const Color(0xFFFF4444)
          : const Color(0xFF00B14F),
      icon: Icon(
        isOnline ? Icons.stop : Icons.play_arrow,
        color: Colors.white,
      ),
      label: Text(
        isOnline ? 'Go Offline' : 'Go Online',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: _currentNavIndex,
      onTap: (index) {
        setState(() => _currentNavIndex = index);
        switch (index) {
          case 0:
            // Already on home
            break;
          case 1:
            context.push('/earnings');
            break;
          case 2:
            context.push('/trip-history');
            break;
          case 3:
            context.push('/profile');
            break;
        }
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.account_balance_wallet_outlined),
          activeIcon: Icon(Icons.account_balance_wallet),
          label: 'Earnings',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.history),
          activeIcon: Icon(Icons.history),
          label: 'History',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
    );
  }
}
