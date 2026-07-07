import 'package:equatable/equatable.dart';

enum ExpressOrderStatus {
  pending,
  accepted,
  pickup,
  inTransit,
  delivered,
  cancelled,
}

class ExpressOrder extends Equatable {
  const ExpressOrder({
    required this.id,
    required this.customerId,
    this.driverId,
    required this.pickupAddress,
    required this.pickupLatitude,
    required this.pickupLongitude,
    required this.dropoffAddress,
    required this.dropoffLatitude,
    required this.dropoffLongitude,
    this.itemDescription,
    this.itemWeightKg,
    this.status = ExpressOrderStatus.pending,
    this.estimatedFee,
    this.actualFee,
    this.senderName,
    this.senderPhone,
    this.recipientName,
    this.recipientPhone,
    this.notes,
    this.driverName,
    this.driverPhone,
    this.createdAt,
    this.deliveredAt,
  });

  final String id;
  final String customerId;
  final String? driverId;
  final String pickupAddress;
  final double pickupLatitude;
  final double pickupLongitude;
  final String dropoffAddress;
  final double dropoffLatitude;
  final double dropoffLongitude;
  final String? itemDescription;
  final double? itemWeightKg;
  final ExpressOrderStatus status;
  final double? estimatedFee;
  final double? actualFee;
  final String? senderName;
  final String? senderPhone;
  final String? recipientName;
  final String? recipientPhone;
  final String? notes;
  final String? driverName;
  final String? driverPhone;
  final DateTime? createdAt;
  final DateTime? deliveredAt;

  factory ExpressOrder.fromJson(Map<String, dynamic> json) {
    return ExpressOrder(
      id: json['id'] as String,
      customerId: json['customerId'] as String,
      driverId: json['driverId'] as String?,
      pickupAddress: json['pickupAddress'] as String,
      pickupLatitude: (json['pickupLatitude'] as num).toDouble(),
      pickupLongitude: (json['pickupLongitude'] as num).toDouble(),
      dropoffAddress: json['dropoffAddress'] as String,
      dropoffLatitude: (json['dropoffLatitude'] as num).toDouble(),
      dropoffLongitude: (json['dropoffLongitude'] as num).toDouble(),
      itemDescription: json['itemDescription'] as String?,
      itemWeightKg: (json['itemWeightKg'] as num?)?.toDouble(),
      status: ExpressOrderStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => ExpressOrderStatus.pending,
      ),
      estimatedFee: (json['estimatedFee'] as num?)?.toDouble(),
      actualFee: (json['actualFee'] as num?)?.toDouble(),
      senderName: json['senderName'] as String?,
      senderPhone: json['senderPhone'] as String?,
      recipientName: json['recipientName'] as String?,
      recipientPhone: json['recipientPhone'] as String?,
      notes: json['notes'] as String?,
      driverName: json['driverName'] as String?,
      driverPhone: json['driverPhone'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      deliveredAt: json['deliveredAt'] != null
          ? DateTime.parse(json['deliveredAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'driverId': driverId,
      'pickupAddress': pickupAddress,
      'pickupLatitude': pickupLatitude,
      'pickupLongitude': pickupLongitude,
      'dropoffAddress': dropoffAddress,
      'dropoffLatitude': dropoffLatitude,
      'dropoffLongitude': dropoffLongitude,
      'itemDescription': itemDescription,
      'itemWeightKg': itemWeightKg,
      'status': status.name,
      'estimatedFee': estimatedFee,
      'actualFee': actualFee,
      'senderName': senderName,
      'senderPhone': senderPhone,
      'recipientName': recipientName,
      'recipientPhone': recipientPhone,
      'notes': notes,
      'driverName': driverName,
      'driverPhone': driverPhone,
      'createdAt': createdAt?.toIso8601String(),
      'deliveredAt': deliveredAt?.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, customerId, status, pickupAddress, dropoffAddress];
}
