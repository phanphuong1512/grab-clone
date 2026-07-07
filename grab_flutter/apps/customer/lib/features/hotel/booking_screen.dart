import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/theme/app_colors.dart';
import 'package:shared/widgets/grab_button.dart';
import 'package:shared/widgets/grab_card.dart';

/// Hotel booking confirmation screen
class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({super.key});

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  final _specialRequestsController = TextEditingController();
  String _paymentMethod = 'grab_pay';

  @override
  void dispose() {
    _specialRequestsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Booking')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hotel summary
            GrabCard(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.grey200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.hotel, size: 32, color: AppColors.grey400),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Grand Hotel', style: Theme.of(context).textTheme.titleMedium),
                        Text('Deluxe Room', style: Theme.of(context).textTheme.bodySmall),
                        Row(
                          children: List.generate(5, (i) => Icon(
                            Icons.star,
                            size: 14,
                            color: i < 4 ? AppColors.warning : AppColors.grey300,
                          )),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Booking details
            Text('Booking Details', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            GrabCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _DetailRow(label: 'Check-in', value: 'Jul 8, 2026 (2:00 PM)'),
                  _DetailRow(label: 'Check-out', value: 'Jul 10, 2026 (12:00 PM)'),
                  _DetailRow(label: 'Duration', value: '2 nights'),
                  _DetailRow(label: 'Guests', value: '2 adults'),
                  _DetailRow(label: 'Rooms', value: '1 room'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Price breakdown
            Text('Price Details', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            GrabCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _DetailRow(label: 'Room (2 nights)', value: '3,000,000 ₫'),
                  _DetailRow(label: 'Taxes & fees', value: '450,000 ₫'),
                  const Divider(),
                  _DetailRow(label: 'Total', value: '3,450,000 ₫', isBold: true),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Special requests
            Text('Special Requests', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            TextField(
              controller: _specialRequestsController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'E.g., Early check-in, extra pillows, high floor...',
              ),
            ),
            const SizedBox(height: 20),

            // Payment
            Text('Payment Method', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            RadioListTile<String>(
              value: 'grab_pay',
              groupValue: _paymentMethod,
              onChanged: (v) => setState(() => _paymentMethod = v!),
              activeColor: AppColors.grabGreen,
              title: const Text('GrabPay'),
              subtitle: const Text('Balance: 500,000 ₫'),
            ),
            RadioListTile<String>(
              value: 'card',
              groupValue: _paymentMethod,
              onChanged: (v) => setState(() => _paymentMethod = v!),
              activeColor: AppColors.grabGreen,
              title: const Text('Credit Card'),
              subtitle: const Text('**** **** **** 1234'),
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
          text: 'Confirm Booking - 3,450,000 ₫',
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value, this.isBold = false});

  final String label;
  final String value;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: AppColors.grey600, fontSize: 14)),
          Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.w500, fontSize: isBold ? 16 : 14)),
        ],
      ),
    );
  }
}
