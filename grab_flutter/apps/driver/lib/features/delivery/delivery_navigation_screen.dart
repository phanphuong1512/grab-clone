import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum DeliveryPhase { toStore, arrivedAtStore, pickedUp, delivering, delivered }

class DeliveryNavigationScreen extends StatefulWidget {
  const DeliveryNavigationScreen({super.key});

  @override
  State<DeliveryNavigationScreen> createState() =>
      _DeliveryNavigationScreenState();
}

class _DeliveryNavigationScreenState extends State<DeliveryNavigationScreen> {
  DeliveryPhase _phase = DeliveryPhase.toStore;
  bool _photoProofTaken = false;

  final _storeName = 'Nasi Lemak Sentral';
  final _storeAddress = '45 Jalan Alor, Bukit Bintang, KL';
  final _customerName = 'John Tan';
  final _customerPhone = '+60 19 876 5432';
  final _dropoffAddress = '88 Residence Tower A, KLCC';
  final _orderNumber = 'GRB-2024-38291';

  String get _statusText => switch (_phase) {
        DeliveryPhase.toStore => 'Heading to store',
        DeliveryPhase.arrivedAtStore => 'Arrived at store',
        DeliveryPhase.pickedUp => 'Order picked up',
        DeliveryPhase.delivering => 'Delivering order',
        DeliveryPhase.delivered => 'Order delivered',
      };

  Color get _statusColor => switch (_phase) {
        DeliveryPhase.toStore => const Color(0xFF00B14F),
        DeliveryPhase.arrivedAtStore => Colors.orange,
        DeliveryPhase.pickedUp => Colors.blue,
        DeliveryPhase.delivering => Colors.orange,
        DeliveryPhase.delivered => const Color(0xFF00B14F),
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
              _phase == DeliveryPhase.toStore ||
                      _phase == DeliveryPhase.arrivedAtStore
                  ? Icons.restaurant
                  : Icons.navigation,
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
              _phase == DeliveryPhase.toStore ||
                      _phase == DeliveryPhase.arrivedAtStore
                  ? _storeAddress
                  : _dropoffAddress,
              style: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 14,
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
                    Text(
                      'Order $_orderNumber',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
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
                _buildInfoCard(),
                const SizedBox(height: 16),
                _buildNavigationInfo(),
                if (_phase == DeliveryPhase.delivering) ...[
                  const SizedBox(height: 12),
                  _buildPhotoProofButton(),
                ],
                if (_phase == DeliveryPhase.delivered) ...[
                  const SizedBox(height: 12),
                  _buildDeliveryCompleteCard(),
                ],
                const SizedBox(height: 16),
                _buildStatusButtons(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    final showCustomer = _phase == DeliveryPhase.pickedUp ||
        _phase == DeliveryPhase.delivering ||
        _phase == DeliveryPhase.delivered;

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
            backgroundColor: showCustomer
                ? const Color(0xFF00B14F).withAlpha(50)
                : Colors.orange.withAlpha(50),
            child: Icon(
              showCustomer ? Icons.person : Icons.restaurant,
              color: showCustomer ? const Color(0xFF00B14F) : Colors.orange,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  showCustomer ? _customerName : _storeName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                Text(
                  showCustomer ? _dropoffAddress : _storeAddress,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade400,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              // TODO: Make phone call to store or customer
            },
            icon: const Icon(Icons.phone, color: Color(0xFF00B14F)),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFF00B14F).withAlpha(30),
            ),
          ),
          if (showCustomer)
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
    final isToStore = _phase == DeliveryPhase.toStore ||
        _phase == DeliveryPhase.arrivedAtStore;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade900,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            isToStore ? Icons.restaurant : Icons.location_on,
            color: isToStore ? Colors.orange : const Color(0xFFFF4444),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isToStore ? 'PICKUP FROM' : 'DELIVER TO',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  isToStore ? _storeAddress : _dropoffAddress,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoProofButton() {
    return GestureDetector(
      onTap: () {
        // TODO: Open camera for photo proof
        setState(() => _photoProofTaken = true);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _photoProofTaken
              ? const Color(0xFF00B14F).withAlpha(20)
              : Colors.orange.withAlpha(20),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _photoProofTaken
                ? const Color(0xFF00B14F).withAlpha(50)
                : Colors.orange.withAlpha(50),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _photoProofTaken ? Icons.check_circle : Icons.camera_alt,
              color: _photoProofTaken
                  ? const Color(0xFF00B14F)
                  : Colors.orange,
            ),
            const SizedBox(width: 8),
            Text(
              _photoProofTaken ? 'Photo Proof Captured' : 'Take Photo Proof',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: _photoProofTaken
                    ? const Color(0xFF00B14F)
                    : Colors.orange,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryCompleteCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF00B14F).withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF00B14F).withAlpha(50)),
      ),
      child: const Column(
        children: [
          Icon(Icons.check_circle, color: Color(0xFF00B14F), size: 48),
          SizedBox(height: 8),
          Text(
            'Delivery Completed!',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00B14F),
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Great job! Moving to next delivery...',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusButtons() {
    return switch (_phase) {
      DeliveryPhase.toStore => _buildSingleButton(
          label: 'Arrived at Store',
          icon: Icons.store,
          color: Colors.orange,
          onPressed: () {
            setState(() => _phase = DeliveryPhase.arrivedAtStore);
          },
        ),
      DeliveryPhase.arrivedAtStore => _buildSingleButton(
          label: 'Order Picked Up',
          icon: Icons.shopping_bag,
          color: Colors.blue,
          onPressed: () {
            setState(() => _phase = DeliveryPhase.pickedUp);
          },
        ),
      DeliveryPhase.pickedUp => _buildSingleButton(
          label: 'Start Delivery',
          icon: Icons.delivery_dining,
          onPressed: () {
            setState(() => _phase = DeliveryPhase.delivering);
          },
        ),
      DeliveryPhase.delivering => _buildSingleButton(
          label: 'Delivered',
          icon: Icons.check_circle,
          onPressed: _photoProofTaken
              ? () {
                  setState(() => _phase = DeliveryPhase.delivered);
                }
              : null,
        ),
      DeliveryPhase.delivered => SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => context.go('/'),
            child: const Text('Done'),
          ),
        ),
    };
  }

  Widget _buildSingleButton({
    required String label,
    required IconData icon,
    required VoidCallback? onPressed,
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
          backgroundColor: onPressed != null
              ? (color ?? const Color(0xFF00B14F))
              : Colors.grey.shade700,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
