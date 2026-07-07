import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RideRequestPopup extends StatefulWidget {
  const RideRequestPopup({super.key});

  @override
  State<RideRequestPopup> createState() => _RideRequestPopupState();
}

class _RideRequestPopupState extends State<RideRequestPopup>
    with SingleTickerProviderStateMixin {
  static const _countdownSeconds = 15;
  late Timer _countdownTimer;
  int _remainingSeconds = _countdownSeconds;
  late AnimationController _pulseController;

  // Mock ride request data
  final _customerName = 'Sarah Chen';
  final _customerRating = 4.9;
  final _pickupAddress = '123 Jalan Bukit Bintang, KL';
  final _dropoffAddress = 'KLIA2 Airport, Sepang';
  final _estimatedFare = 65.80;
  final _distance = 52.3;
  final _eta = '45 min';

  @override
  void initState() {
    super.initState();
    _startCountdown();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 0) {
        timer.cancel();
        _handleDecline();
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _handleAccept() {
    _countdownTimer.cancel();
    context.go('/ride-navigation');
  }

  void _handleDecline() {
    _countdownTimer.cancel();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  void dispose() {
    _countdownTimer.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black54,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            _buildRequestCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00B14F).withAlpha(50),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildCountdownTimer(),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildCustomerInfo(),
                const SizedBox(height: 20),
                _buildRouteInfo(),
                const SizedBox(height: 16),
                _buildFareEstimate(),
                const SizedBox(height: 24),
                _buildActionButtons(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountdownTimer() {
    final progress = _remainingSeconds / _countdownSeconds;
    final isUrgent = _remainingSeconds <= 5;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: isUrgent
            ? const Color(0xFFFF4444).withAlpha(30)
            : const Color(0xFF00B14F).withAlpha(30),
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Text(
            'New Ride Request',
            style: TextStyle(
              color: isUrgent ? Colors.red : const Color(0xFF00B14F),
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 48,
                height: 48,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 3,
                  backgroundColor: Colors.grey.shade700,
                  valueColor: AlwaysStoppedAnimation(
                    isUrgent ? Colors.red : const Color(0xFF00B14F),
                  ),
                ),
              ),
              Text(
                '$_remainingSeconds',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isUrgent ? Colors.red : Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerInfo() {
    return Row(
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
                    _customerRating.toString(),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF00B14F).withAlpha(30),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            _eta,
            style: const TextStyle(
              color: Color(0xFF00B14F),
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRouteInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade900,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _buildRouteRow(
            icon: Icons.radio_button_checked,
            iconColor: const Color(0xFF00B14F),
            label: 'Pickup',
            address: _pickupAddress,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 11),
            child: Container(
              width: 2,
              height: 24,
              color: Colors.grey.shade600,
            ),
          ),
          _buildRouteRow(
            icon: Icons.location_on,
            iconColor: const Color(0xFFFF4444),
            label: 'Drop-off',
            address: _dropoffAddress,
          ),
        ],
      ),
    );
  }

  Widget _buildRouteRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String address,
  }) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                address,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFareEstimate() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildFareStat(
          icon: Icons.attach_money,
          value: '\$${_estimatedFare.toStringAsFixed(2)}',
          label: 'Est. Fare',
        ),
        _buildFareStat(
          icon: Icons.route,
          value: '${_distance.toStringAsFixed(1)} km',
          label: 'Distance',
        ),
        _buildFareStat(
          icon: Icons.timer_outlined,
          value: _eta,
          label: 'ETA',
        ),
      ],
    );
  }

  Widget _buildFareStat({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF00B14F)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade500,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: _handleDecline,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF4444),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Decline',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Transform.scale(
                scale: 1.0 + (_pulseController.value * 0.03),
                child: ElevatedButton(
                  onPressed: _handleAccept,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00B14F),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Accept',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
