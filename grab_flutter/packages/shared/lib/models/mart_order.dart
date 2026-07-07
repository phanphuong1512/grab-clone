import 'package:equatable/equatable.dart';

enum MartOrderStatus {
  pending,
  confirmed,
  shopping,
  readyForPickup,
  outForDelivery,
  delivered,
  cancelled,
}

class MartOrderItem extends Equatable {
  const MartOrderItem({
    required this.id,
    required this.productId,
    required this.name,
    required this.quantity,
    required this.price,
    this.imageUrl,
    this.unit,
  });

  final String id;
  final String productId;
  final String name;
  final int quantity;
  final double price;
  final String? imageUrl;
  final String? unit;

  double get totalPrice => price * quantity;

  factory MartOrderItem.fromJson(Map<String, dynamic> json) {
    return MartOrderItem(
      id: json['id'] as String,
      productId: json['productId'] as String,
      name: json['name'] as String,
      quantity: json['quantity'] as int,
      price: (json['price'] as num).toDouble(),
      imageUrl: json['imageUrl'] as String?,
      unit: json['unit'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'name': name,
      'quantity': quantity,
      'price': price,
      'imageUrl': imageUrl,
      'unit': unit,
    };
  }

  @override
  List<Object?> get props => [id, productId, name, quantity, price];
}

class MartOrder extends Equatable {
  const MartOrder({
    required this.id,
    required this.customerId,
    required this.storeId,
    required this.storeName,
    required this.items,
    this.status = MartOrderStatus.pending,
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
  final String storeId;
  final String storeName;
  final List<MartOrderItem> items;
  final MartOrderStatus status;
  final double? subtotal;
  final double? deliveryFee;
  final double? totalAmount;
  final String? deliveryAddress;
  final String? driverName;
  final String? driverPhone;
  final int? estimatedDeliveryTime;
  final DateTime? createdAt;
  final DateTime? deliveredAt;

  factory MartOrder.fromJson(Map<String, dynamic> json) {
    return MartOrder(
      id: json['id'] as String,
      customerId: json['customerId'] as String,
      storeId: json['storeId'] as String,
      storeName: json['storeName'] as String,
      items: (json['items'] as List<dynamic>)
          .map((e) => MartOrderItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      status: MartOrderStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => MartOrderStatus.pending,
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
      'storeId': storeId,
      'storeName': storeName,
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
  List<Object?> get props => [id, customerId, storeId, items, status];
}
