import 'package:flutter/material.dart';

class TripHistoryScreen extends StatefulWidget {
  const TripHistoryScreen({super.key});

  @override
  State<TripHistoryScreen> createState() => _TripHistoryScreenState();
}

class _TripHistoryScreenState extends State<TripHistoryScreen> {
  String _selectedFilter = 'All';

  static const _filters = ['All', 'Rides', 'Deliveries'];

  final _trips = [
    _TripData(
      type: _TripType.ride,
      date: 'Today, 2:30 PM',
      pickup: '123 Jalan Bukit Bintang, KL',
      dropoff: 'KLIA2 Airport, Sepang',
      earnings: 61.22,
      distance: '52.3 km',
      duration: '45 min',
      customerName: 'Sarah C.',
      rating: 5,
    ),
    _TripData(
      type: _TripType.delivery,
      date: 'Today, 1:15 PM',
      pickup: 'Nasi Lemak Sentral',
      dropoff: '88 Residence Tower A, KLCC',
      earnings: 12.50,
      distance: '5.2 km',
      duration: '18 min',
      customerName: 'John T.',
      rating: 4,
    ),
    _TripData(
      type: _TripType.ride,
      date: 'Today, 11:00 AM',
      pickup: 'Mid Valley Megamall',
      dropoff: 'Sunway Pyramid',
      earnings: 18.30,
      distance: '8.1 km',
      duration: '22 min',
      customerName: 'Lisa W.',
      rating: 5,
    ),
    _TripData(
      type: _TripType.delivery,
      date: 'Today, 10:20 AM',
      pickup: 'Teh Tarik Station',
      dropoff: 'Mont Kiara Residence',
      earnings: 8.80,
      distance: '3.8 km',
      duration: '12 min',
      customerName: 'Ahmad I.',
      rating: 4,
    ),
    _TripData(
      type: _TripType.ride,
      date: 'Yesterday, 6:45 PM',
      pickup: 'Pavilion KL',
      dropoff: 'Bangsar South',
      earnings: 15.60,
      distance: '6.5 km',
      duration: '20 min',
      customerName: 'Mei L.',
      rating: 5,
    ),
    _TripData(
      type: _TripType.ride,
      date: 'Yesterday, 4:30 PM',
      pickup: 'KL Sentral',
      dropoff: 'Petronas Twin Towers',
      earnings: 12.20,
      distance: '4.2 km',
      duration: '15 min',
      customerName: 'David K.',
      rating: 4,
    ),
    _TripData(
      type: _TripType.delivery,
      date: 'Yesterday, 3:00 PM',
      pickup: 'Roti Canai King',
      dropoff: 'Bangsar South, The Vertical',
      earnings: 10.20,
      distance: '4.5 km',
      duration: '14 min',
      customerName: 'Sarah C.',
      rating: 5,
    ),
    _TripData(
      type: _TripType.ride,
      date: 'Yesterday, 12:15 PM',
      pickup: 'Sunway Lagoon',
      dropoff: 'Subang Airport',
      earnings: 22.40,
      distance: '12.3 km',
      duration: '28 min',
      customerName: 'Wei M.',
      rating: 5,
    ),
  ];

  List<_TripData> get _filteredTrips {
    if (_selectedFilter == 'All') return _trips;
    if (_selectedFilter == 'Rides') {
      return _trips.where((t) => t.type == _TripType.ride).toList();
    }
    return _trips.where((t) => t.type == _TripType.delivery).toList();
  }

  double get _totalEarnings =>
      _filteredTrips.fold(0, (sum, t) => sum + t.earnings);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trip History'),
      ),
      body: Column(
        children: [
          _buildFilterChips(),
          _buildTotalEarnings(),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filteredTrips.length,
              itemBuilder: (context, index) {
                return _buildTripCard(_filteredTrips[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: _filters.map((filter) {
          final isSelected = _selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: (selected) {
                setState(() => _selectedFilter = filter);
              },
              selectedColor: const Color(0xFF00B14F),
              checkmarkColor: Colors.white,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTotalEarnings() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF00B14F).withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF00B14F).withAlpha(50)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${_filteredTrips.length} trips',
            style: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 14,
            ),
          ),
          Text(
            '\$${_totalEarnings.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Color(0xFF00B14F),
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTripCard(_TripData trip) {
    final isRide = trip.type == _TripType.ride;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isRide
                        ? const Color(0xFF00B14F).withAlpha(20)
                        : Colors.orange.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    isRide ? Icons.directions_car : Icons.delivery_dining,
                    color: isRide ? const Color(0xFF00B14F) : Colors.orange,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            isRide ? 'Ride' : 'Delivery',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            trip.customerName,
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        trip.date,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '\$${trip.earnings.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF00B14F),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (i) {
                        return Icon(
                          i < trip.rating ? Icons.star : Icons.star_border,
                          size: 12,
                          color: Colors.amber,
                        );
                      }),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.radio_button_checked, size: 12, color: Color(0xFF00B14F)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    trip.pickup,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.location_on, size: 12, color: Colors.red),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    trip.dropoff,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _buildTripStat(Icons.route, trip.distance),
                const SizedBox(width: 16),
                _buildTripStat(Icons.timer, trip.duration),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTripStat(IconData icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.grey.shade500),
        const SizedBox(width: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade500,
          ),
        ),
      ],
    );
  }
}

enum _TripType { ride, delivery }

class _TripData {
  final _TripType type;
  final String date;
  final String pickup;
  final String dropoff;
  final double earnings;
  final String distance;
  final String duration;
  final String customerName;
  final int rating;

  const _TripData({
    required this.type,
    required this.date,
    required this.pickup,
    required this.dropoff,
    required this.earnings,
    required this.distance,
    required this.duration,
    required this.customerName,
    required this.rating,
  });
}
