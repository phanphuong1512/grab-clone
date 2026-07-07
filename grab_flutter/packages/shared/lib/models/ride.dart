import 'package:equatable/equatable.dart';

enum RideStatus {
  pending,
  accepted,
  driverArriving,
  inProgress,
  completed,
  cancelled,
}

enum RideType { economy, premium, bike, taxi }

class RideRequest extends Equatable {
  const RideRequest({
    required this.id,
    required this.customerId,
    this.driverId,
    required this.pickupLatitude,
    required this.pickupLongitude,
    required this.pickupAddress,
    required this.dropoffLatitude,
    required this.dropoffLongitude,
    required this.dropoffAddress,
    this.status = RideStatus.pending,
    this.type = RideType.economy,
    this.estimatedFare,
    this.actualFare,
    this.distanceKm,
    this.durationMinutes,
    this.driverName,
    this.driverRating,
    this.vehiclePlate,
    this.vehicleModel,
    this.createdAt,
    this.completedAt,
  });

  final String id;
  final String customerId;
  final String? driverId;
  final double pickupLatitude;
  final double pickupLongitude;
  final String pickupAddress;
  final double dropoffLatitude;
  final double dropoffLongitude;
  final String dropoffAddress;
  final RideStatus status;
  final RideType type;
  final double? estimatedFare;
  final double? actualFare;
  final double? distanceKm;
  final int? durationMinutes;
  final String? driverName;
  final double? driverRating;
  final String? vehiclePlate;
  final String? vehicleModel;
  final DateTime? createdAt;
  final DateTime? completedAt;

  factory RideRequest.fromJson(Map<String, dynamic> json) {
    return RideRequest(
      id: json['id'] as String,
      customerId: json['customerId'] as String,
      driverId: json['driverId'] as String?,
      pickupLatitude: (json['pickupLatitude'] as num).toDouble(),
      pickupLongitude: (json['pickupLongitude'] as num).toDouble(),
      pickupAddress: json['pickupAddress'] as String,
      dropoffLatitude: (json['dropoffLatitude'] as num).toDouble(),
      dropoffLongitude: (json['dropoffLongitude'] as num).toDouble(),
      dropoffAddress: json['dropoffAddress'] as String,
      status: RideStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => RideStatus.pending,
      ),
      type: RideType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => RideType.economy,
      ),
      estimatedFare: (json['estimatedFare'] as num?)?.toDouble(),
      actualFare: (json['actualFare'] as num?)?.toDouble(),
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
      durationMinutes: json['durationMinutes'] as int?,
      driverName: json['driverName'] as String?,
      driverRating: (json['driverRating'] as num?)?.toDouble(),
      vehiclePlate: json['vehiclePlate'] as String?,
      vehicleModel: json['vehicleModel'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'driverId': driverId,
      'pickupLatitude': pickupLatitude,
      'pickupLongitude': pickupLongitude,
      'pickupAddress': pickupAddress,
      'dropoffLatitude': dropoffLatitude,
      'dropoffLongitude': dropoffLongitude,
      'dropoffAddress': dropoffAddress,
      'status': status.name,
      'type': type.name,
      'estimatedFare': estimatedFare,
      'actualFare': actualFare,
      'distanceKm': distanceKm,
      'durationMinutes': durationMinutes,
      'driverName': driverName,
      'driverRating': driverRating,
      'vehiclePlate': vehiclePlate,
      'vehicleModel': vehicleModel,
      'createdAt': createdAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        customerId,
        driverId,
        pickupLatitude,
        pickupLongitude,
        pickupAddress,
        dropoffLatitude,
        dropoffLongitude,
        dropoffAddress,
        status,
        type,
      ];
}
