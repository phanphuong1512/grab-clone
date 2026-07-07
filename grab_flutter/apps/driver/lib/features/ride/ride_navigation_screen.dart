import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum TripPhase { toPickup, arrivedAtPickup, inTrip, completed }

class RideNavigationScreen extends StatefulWidget {
  const RideNavigationScreen({super.key});

  @override
  State<RideNavigationScreen> createState() => _RideNavigationScreenState();
}

class _RideNavigationScreenState extends State<RideNavigationScreen> {
  TripPhase _tripPhase = TripPhase.toPickup;

  final _customerName = 'Sarah Chen';
  final _customerRating = 4.9;
  final _customerPhone = '+60 12 345 6789';
  final _pickupAddress = '123 Jalan Bukit Bintang, KL';
  final _dropoffAddress = 'KLIA2 Airport, Sepang';

  String get _statusText => switch (_tripPhase) {
        TripPhase.toPickup => 'Heading to pickup',
        TripPhase.arrivedAtPickup => 'Arrived at pickup',
        TripPhase.inTrip => 'Trip in progress',
        TripPhase.completed => 'Trip completed',
      };

  Color get _statusColor => switch (_tripPhase) {
        TripPhase.toPickup => const Color(0xFF00B14F),
        TripPhase.arrivedAtPickup => Colors.blue,
        TripPhase.inTrip => Colors.orange,
        TripPhase.completed => const Color(0xFF00B14F),
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildMap(),
          _buildStatusBanner(),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildBottomSheet(),
          ),
        ],
      ),
    );
  }

  Widget _buildMap() {
    return Container(
      color: const Color(0xFF1A1A2E),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.navigation,
              size: 64,
              color: _statusColor,
            ),
            const SizedBox(height: 16),
            Text(
              _statusText,
              style: TextStyle(
                color: _statusColor,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _tripPhase == TripPhase.toPickup ||
                      _tripPhase == TripPhase.arrivedAtPickup
                  ? _pickupAddress
                  : _dropoffAddress,
              style: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Google Maps integration',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
    // TODO: Replace with actual GoogleMap widget with polylines
  }

  Widget _buildStatusBanner() {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 8,
      left: 16,
      right: 16,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go('/'),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _statusText.toUpperCase(),
                      style: TextStyle(
                        color: _statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _tripPhase == TripPhase.toPickup ||
                              _tripPhase == TripPhase.arrivedAtPickup
                          ? _pickupAddress
                          : _dropoffAddress,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chat_bubble_outline),
                onPressed: () => context.push('/chat'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomSheet() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E1E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade600,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildCustomerCard(),
                const SizedBox(height: 16),
                _buildNavigationInfo(),
                const SizedBox(height: 16),
                _buildStatusButtons(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade900,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: const Color(0xFF00B14F).withAlpha(50),
            child: Text(
              _customerName[0],
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00B14F),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _customerName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                Row(
                  children: [
                    const Icon(Icons.star, size: 14, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text(
                      '$_customerRating',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              // TODO: Make phone call
            },
            icon: const Icon(Icons.phone, color: Color(0xFF00B14F)),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFF00B14F).withAlpha(30),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => context.push('/chat'),
            icon: const Icon(Icons.chat, color: Colors.blue),
            style: IconButton.styleFrom(
              backgroundColor: Colors.blue.withAlpha(30),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationInfo() {
    final address = _tripPhase == TripPhase.toPickup ||
            _tripPhase == TripPhase.arrivedAtPickup
        ? _pickupAddress
        : _dropoffAddress;

    return Row(
      children: [
        Icon(
          _tripPhase == TripPhase.toPickup ||
                  _tripPhase == TripPhase.arrivedAtPickup
              ? Icons.radio_button_checked
              : Icons.location_on,
          color: _tripPhase == TripPhase.toPickup ||
                  _tripPhase == TripPhase.arrivedAtPickup
              ? const Color(0xFF00B14F)
              : const Color(0xFFFF4444),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _tripPhase == TripPhase.toPickup ||
                        _tripPhase == TripPhase.arrivedAtPickup
                    ? 'PICKUP'
                    : 'DROP-OFF',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                address,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusButtons() {
    return switch (_tripPhase) {
      TripPhase.toPickup => _buildSingleButton(
          label: 'Arrived at Pickup',
          icon: Icons.location_on,
          onPressed: () {
            setState(() => _tripPhase = TripPhase.arrivedAtPickup);
          },
        ),
      TripPhase.arrivedAtPickup => _buildSingleButton(
          label: 'Start Trip',
          icon: Icons.play_arrow,
          onPressed: () {
            setState(() => _tripPhase = TripPhase.inTrip);
          },
        ),
      TripPhase.inTrip => _buildSingleButton(
          label: 'Complete Trip',
          icon: Icons.check_circle,
          onPressed: () {
            setState(() => _tripPhase = TripPhase.completed);
          },
          color: const Color(0xFF00B14F),
        ),
      TripPhase.completed => Column(
          children: [
            const Icon(
              Icons.check_circle,
              color: Color(0xFF00B14F),
              size: 48,
            ),
            const SizedBox(height: 8),
            const Text(
              'Trip Completed!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00B14F),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.go('/ride-summary'),
                child: const Text('View Summary'),
              ),
            ),
          ],
        ),
    };
  }

  Widget _buildSingleButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    Color? color,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color ?? const Color(0xFF00B14F),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
