import 'package:cloud_firestore/cloud_firestore.dart';

class OrderLineItem {
  final String foodId;
  final String name;
  final double price;
  final int quantity;
  final double subtotal;

  OrderLineItem({
    required this.foodId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.subtotal,
  });

  factory OrderLineItem.fromMap(Map<String, dynamic> map) {
    return OrderLineItem(
      foodId: (map['foodId'] ?? '') as String,
      name: (map['name'] ?? '') as String,
      price: ((map['price'] ?? 0) as num).toDouble(),
      quantity: (map['quantity'] ?? 1) as int,
      subtotal: ((map['subtotal'] ?? 0) as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'foodId': foodId,
      'name': name,
      'price': price,
      'quantity': quantity,
      'subtotal': subtotal,
    };
  }
}

class CanteenOrder {
  final String id;
  final String tokenNumber;
  final String studentUid;
  final String studentName;
  final String studentRollNumber;
  final List<OrderLineItem> items;
  final double totalAmount;
  final String status; // Order Received, Preparing, Ready For Pickup, Delivered
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  CanteenOrder({
    required this.id,
    required this.tokenNumber,
    required this.studentUid,
    required this.studentName,
    this.studentRollNumber = '',
    required this.items,
    required this.totalAmount,
    required this.status,
    this.notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  bool get isActive => status != 'Delivered';

  factory CanteenOrder.fromMap(Map<String, dynamic> map, String id) {
    final rawItems = (map['items'] ?? const []) as List<dynamic>;
    return CanteenOrder(
      id: id,
      tokenNumber: (map['tokenNumber'] ?? 'SC-000') as String,
      studentUid: (map['studentUid'] ?? '') as String,
      studentName: (map['studentName'] ?? 'Student') as String,
      studentRollNumber: (map['studentRollNumber'] ?? '') as String,
      items: rawItems
          .map((e) => OrderLineItem.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      totalAmount: ((map['totalAmount'] ?? 0) as num).toDouble(),
      status: (map['status'] ?? 'Order Received') as String,
      notes: map['notes'] as String?,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: map['updatedAt'] is Timestamp
          ? (map['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'tokenNumber': tokenNumber,
      'studentUid': studentUid,
      'studentName': studentName,
      'studentRollNumber': studentRollNumber,
      'items': items.map((e) => e.toMap()).toList(),
      'totalAmount': totalAmount,
      'status': status,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
