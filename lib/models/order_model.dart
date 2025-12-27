import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class OrderItemModel extends Equatable {
  final String productId;
  final String productName;
  final int quantity;
  final double price;
  final double subtotal;

  const OrderItemModel({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    required this.subtotal,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'price': price,
      'subtotal': subtotal,
    };
  }

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      quantity: map['quantity'] ?? 0,
      price: (map['price'] ?? 0.0).toDouble(),
      subtotal: (map['subtotal'] ?? 0.0).toDouble(),
    );
  }

  OrderItemModel copyWith({
    String? productId,
    String? productName,
    int? quantity,
    double? price,
    double? subtotal,
  }) {
    return OrderItemModel(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      subtotal: subtotal ?? this.subtotal,
    );
  }

  @override
  List<Object?> get props => [productId, productName, quantity, price, subtotal];
}

class OrderModel extends Equatable {
  final String orderId;
  final String customerId;
  final List<OrderItemModel> items;
  final double shippingFee;
  final double total;
  final DateTime orderDate;
  final String shippingAddress;
  final String status; // pending, confirmed, processing, shipped, delivered, cancelled
  final String paymentMethod; // cash, card, bank_transfer
  final String paymentStatus; // pending, paid, failed
  final String? notes;

  const OrderModel({
    required this.orderId,
    required this.customerId,
    required this.items,
    required this.shippingFee,
    required this.total,
    required this.orderDate,
    required this.shippingAddress,
    required this.status,
    required this.paymentMethod,
    required this.paymentStatus,
    this.notes,
  });

  // Calculate subtotal from items
  double get subtotal {
    return items.fold(0.0, (sum, item) => sum + item.subtotal);
  }

  // Convert to JSON for Firestore
  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'customerId': customerId,
      'items': items.map((item) => item.toMap()).toList(),
      'shippingFee': shippingFee,
      'total': total,
      'orderDate': orderDate,
      'shippingAddress': shippingAddress,
      'status': status,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'notes': notes,
    };
  }

  // Create from Firestore document
  factory OrderModel.fromMap(Map<String, dynamic> map) {
    List<OrderItemModel> items = [];
    if (map['items'] != null) {
      items = List<OrderItemModel>.from(
        (map['items'] as List).map(
          (item) => OrderItemModel.fromMap(item as Map<String, dynamic>),
        ),
      );
    }

    return OrderModel(
      orderId: map['orderId'] ?? '',
      customerId: map['customerId'] ?? '',
      items: items,
      shippingFee: (map['shippingFee'] ?? 0.0).toDouble(),
      total: (map['total'] ?? 0.0).toDouble(),
      orderDate: map['orderDate'] is Timestamp
          ? (map['orderDate'] as Timestamp).toDate()
          : DateTime.now(),
      shippingAddress: map['shippingAddress'] ?? '',
      status: map['status'] ?? 'pending',
      paymentMethod: map['paymentMethod'] ?? 'cash',
      paymentStatus: map['paymentStatus'] ?? 'pending',
      notes: map['notes'],
    );
  }

  // Create from Firestore snapshot
  factory OrderModel.fromSnapshot(DocumentSnapshot snapshot) {
    final raw = snapshot.data() as Map<String, dynamic>? ?? {};
    final data = Map<String, dynamic>.from(raw);
    // Ensure orderId is populated (use doc id if field missing)
    data['orderId'] = (data['orderId'] ?? '').toString().isNotEmpty
        ? data['orderId']
        : snapshot.id;
    return OrderModel.fromMap(data);
  }

  // CopyWith for updating
  OrderModel copyWith({
    String? orderId,
    String? customerId,
    List<OrderItemModel>? items,
    double? shippingFee,
    double? total,
    DateTime? orderDate,
    String? shippingAddress,
    String? status,
    String? paymentMethod,
    String? paymentStatus,
    String? notes,
  }) {
    return OrderModel(
      orderId: orderId ?? this.orderId,
      customerId: customerId ?? this.customerId,
      items: items ?? this.items,
      shippingFee: shippingFee ?? this.shippingFee,
      total: total ?? this.total,
      orderDate: orderDate ?? this.orderDate,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [
        orderId,
        customerId,
        items,
        shippingFee,
        total,
        orderDate,
        shippingAddress,
        status,
        paymentMethod,
        paymentStatus,
        notes,
      ];

  @override
  String toString() =>
      'OrderModel(orderId: $orderId, customerId: $customerId, total: $total, status: $status)';
}
