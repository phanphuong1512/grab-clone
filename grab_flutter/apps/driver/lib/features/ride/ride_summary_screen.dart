import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class RideSummaryScreen extends ConsumerStatefulWidget {
  const RideSummaryScreen({super.key});

  @override
  ConsumerState<RideSummaryScreen> createState() => _RideSummaryScreenState();
}

class _RideSummaryScreenState extends ConsumerState<RideSummaryScreen> {
  int _selectedRating = 0;
  final _commentController = TextEditingController();

  // Mock fare breakdown
  final _baseFare = 45.00;
  final _distanceCharge = 15.80;
  final _timeCharge = 5.00;
  final _surgeMultiplier = 1.0;
  final _tip = 0.00;
  final _platformFee = -4.58;
  final _totalEarnings = 61.22;

  final _customerName = 'Sarah Chen';
  final _tripDistance = '52.3 km';
  final _tripDuration = '45 min';

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trip Summary'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go('/'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildEarningsHeader(),
            const SizedBox(height: 24),
            _buildFareBreakdown(),
            const SizedBox(height: 24),
            _buildTripDetails(),
            const SizedBox(height: 24),
            _buildCustomerRating(),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.go('/'),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningsHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00B14F), Color(0xFF008C3E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text(
            'You Earned',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '\$${_totalEarnings.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 48,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.route, color: Colors.white70, size: 16),
              const SizedBox(width: 4),
              Text(
                _tripDistance,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(width: 16),
              const Icon(Icons.timer, color: Colors.white70, size: 16),
              const SizedBox(width: 4),
              Text(
                _tripDuration,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFareBreakdown() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Fare Breakdown',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildFareRow('Base Fare', _baseFare),
            _buildFareRow('Distance', _distanceCharge),
            _buildFareRow('Time', _timeCharge),
            if (_surgeMultiplier > 1.0)
              _buildFareRow(
                'Surge (${_surgeMultiplier}x)',
                (_baseFare + _distanceCharge) * (_surgeMultiplier - 1),
              ),
            if (_tip > 0) _buildFareRow('Tip', _tip, isPositive: true),
            const Divider(),
            _buildFareRow('Platform Fee', _platformFee, isNegative: true),
            const Divider(),
            _buildFareRow(
              'Net Earnings',
              _totalEarnings,
              isBold: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFareRow(
    String label,
    double amount, {
    bool isBold = false,
    bool isNegative = false,
    bool isPositive = false,
  }) {
    final color = isNegative
        ? const Color(0xFFFF4444)
        : isPositive
            ? const Color(0xFF00B14F)
            : Colors.white;
    final prefix = isNegative ? '-' : isPositive ? '+' : '';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 16 : 14,
              color: isBold ? Colors.white : Colors.grey.shade300,
            ),
          ),
          Text(
            '$prefix\$${amount.abs().toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 16 : 14,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTripDetails() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Trip Details',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow(
              icon: Icons.person,
              label: 'Customer',
              value: _customerName,
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              icon: Icons.radio_button_checked,
              label: 'Pickup',
              value: '123 Jalan Bukit Bintang, KL',
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              icon: Icons.location_on,
              label: 'Drop-off',
              value: 'KLIA2 Airport, Sepang',
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              icon: Icons.access_time,
              label: 'Duration',
              value: _tripDuration,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF00B14F)),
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
                ),
              ),
              Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerRating() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Rate Your Passenger',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final isSelected = index < _selectedRating;
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedRating = index + 1);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      isSelected ? Icons.star : Icons.star_border,
                      size: 40,
                      color: isSelected ? Colors.amber : Colors.grey.shade600,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _commentController,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'Leave a comment (optional)',
                prefixIcon: Icon(Icons.comment_outlined),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
