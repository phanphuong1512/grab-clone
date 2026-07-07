import 'package:equatable/equatable.dart';

enum FoodOrderStatus {
  pending,
  confirmed,
  preparing,
  readyForPickup,
  outForDelivery,
  delivered,
  cancelled,
}

class FoodOrderItem extends Equatable {
  const FoodOrderItem({
    required this.id,
    required this.menuItemId,
    required this.name,
    required this.quantity,
    required this.price,
    this.notes,
    this.imageUrl,
  });

  final String id;
  final String menuItemId;
  final String name;
  final int quantity;
  final double price;
  final String? notes;
  final String? imageUrl;

  double get totalPrice => price * quantity;

  factory FoodOrderItem.fromJson(Map<String, dynamic> json) {
    return FoodOrderItem(
      id: json['id'] as String,
      menuItemId: json['menuItemId'] as String,
      name: json['name'] as String,
      quantity: json['quantity'] as int,
      price: (json['price'] as num).toDouble(),
      notes: json['notes'] as String?,
      imageUrl: json['imageUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'menuItemId': menuItemId,
      'name': name,
      'quantity': quantity,
      'price': price,
      'notes': notes,
      'imageUrl': imageUrl,
    };
  }

  @override
  List<Object?> get props => [id, menuItemId, name, quantity, price, notes, imageUrl];
}

class FoodOrder extends Equatable {
  const FoodOrder({
    required this.id,
    required this.customerId,
    required this.restaurantId,
    required this.restaurantName,
    required this.items,
    this.status = FoodOrderStatus.pending,
    this.subtotal,
    this.deliveryFee,
    this.totalAmount,
    this.deliveryAddress,
    this.driverName,
    this.driverPhone,
    this.estimatedDeliveryTime,
    this.createdAt,
    this.deliveredAt,
  });

  final String id;
  final String customerId;
  final String restaurantId;
  final String restaurantName;
  final List<FoodOrderItem> items;
  final FoodOrderStatus status;
  final double? subtotal;
  final double? deliveryFee;
  final double? totalAmount;
  final String? deliveryAddress;
  final String? driverName;
  final String? driverPhone;
  final int? estimatedDeliveryTime;
  final DateTime? createdAt;
  final DateTime? deliveredAt;

  factory FoodOrder.fromJson(Map<String, dynamic> json) {
    return FoodOrder(
      id: json['id'] as String,
      customerId: json['customerId'] as String,
      restaurantId: json['restaurantId'] as String,
      restaurantName: json['restaurantName'] as String,
      items: (json['items'] as List<dynamic>)
          .map((e) => FoodOrderItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      status: FoodOrderStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => FoodOrderStatus.pending,
      ),
      subtotal: (json['subtotal'] as num?)?.toDouble(),
      deliveryFee: (json['deliveryFee'] as num?)?.toDouble(),
      totalAmount: (json['totalAmount'] as num?)?.toDouble(),
      deliveryAddress: json['deliveryAddress'] as String?,
      driverName: json['driverName'] as String?,
      driverPhone: json['driverPhone'] as String?,
      estimatedDeliveryTime: json['estimatedDeliveryTime'] as int?,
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
      'restaurantId': restaurantId,
      'restaurantName': restaurantName,
      'items': items.map((e) => e.toJson()).toList(),
      'status': status.name,
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'totalAmount': totalAmount,
      'deliveryAddress': deliveryAddress,
      'driverName': driverName,
      'driverPhone': driverPhone,
      'estimatedDeliveryTime': estimatedDeliveryTime,
      'createdAt': createdAt?.toIso8601String(),
      'deliveredAt': deliveredAt?.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, customerId, restaurantId, items, status];
}
