import 'package:equatable/equatable.dart';

enum BookingStatus {
  pending,
  confirmed,
  checkedIn,
  checkedOut,
  cancelled,
}

class HotelBooking extends Equatable {
  const HotelBooking({
    required this.id,
    required this.customerId,
    required this.hotelId,
    required this.hotelName,
    required this.roomTypeName,
    required this.checkInDate,
    required this.checkOutDate,
    this.status = BookingStatus.pending,
    this.numberOfGuests = 1,
    this.numberOfRooms = 1,
    this.pricePerNight,
    this.totalAmount,
    this.specialRequests,
    this.hotelAddress,
    this.hotelImageUrl,
    this.hotelRating,
    this.createdAt,
  });

  final String id;
  final String customerId;
  final String hotelId;
  final String hotelName;
  final String roomTypeName;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final BookingStatus status;
  final int numberOfGuests;
  final int numberOfRooms;
  final double? pricePerNight;
  final double? totalAmount;
  final String? specialRequests;
  final String? hotelAddress;
  final String? hotelImageUrl;
  final double? hotelRating;
  final DateTime? createdAt;

  int get nights => checkOutDate.difference(checkInDate).inDays;

  factory HotelBooking.fromJson(Map<String, dynamic> json) {
    return HotelBooking(
      id: json['id'] as String,
      customerId: json['customerId'] as String,
      hotelId: json['hotelId'] as String,
      hotelName: json['hotelName'] as String,
      roomTypeName: json['roomTypeName'] as String,
      checkInDate: DateTime.parse(json['checkInDate'] as String),
      checkOutDate: DateTime.parse(json['checkOutDate'] as String),
      status: BookingStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => BookingStatus.pending,
      ),
      numberOfGuests: json['numberOfGuests'] as int? ?? 1,
      numberOfRooms: json['numberOfRooms'] as int? ?? 1,
      pricePerNight: (json['pricePerNight'] as num?)?.toDouble(),
      totalAmount: (json['totalAmount'] as num?)?.toDouble(),
      specialRequests: json['specialRequests'] as String?,
      hotelAddress: json['hotelAddress'] as String?,
      hotelImageUrl: json['hotelImageUrl'] as String?,
      hotelRating: (json['hotelRating'] as num?)?.toDouble(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'hotelId': hotelId,
      'hotelName': hotelName,
      'roomTypeName': roomTypeName,
      'checkInDate': checkInDate.toIso8601String(),
      'checkOutDate': checkOutDate.toIso8601String(),
      'status': status.name,
      'numberOfGuests': numberOfGuests,
      'numberOfRooms': numberOfRooms,
      'pricePerNight': pricePerNight,
      'totalAmount': totalAmount,
      'specialRequests': specialRequests,
      'hotelAddress': hotelAddress,
      'hotelImageUrl': hotelImageUrl,
      'hotelRating': hotelRating,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, customerId, hotelId, checkInDate, checkOutDate, status];
}
