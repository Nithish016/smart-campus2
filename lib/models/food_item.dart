import 'package:cloud_firestore/cloud_firestore.dart';

class FoodItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final String category; // Snacks, Meals, Beverages
  final String? imageUrl;
  final int stock;
  final bool isAvailable;
  final int prepTimeMinutes;
  final int orderCount;
  final DateTime updatedAt;

  FoodItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    this.imageUrl,
    this.stock = 50,
    this.isAvailable = true,
    this.prepTimeMinutes = 10,
    this.orderCount = 0,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  bool get canOrder => isAvailable && stock > 0;

  factory FoodItem.fromMap(Map<String, dynamic> map, String id) {
    return FoodItem(
      id: id,
      name: (map['name'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      price: ((map['price'] ?? 0) as num).toDouble(),
      category: (map['category'] ?? 'Snacks') as String,
      imageUrl: map['imageUrl'] as String?,
      stock: (map['stock'] ?? 0) as int,
      isAvailable: (map['isAvailable'] ?? true) as bool,
      prepTimeMinutes: (map['prepTimeMinutes'] ?? 10) as int,
      orderCount: (map['orderCount'] ?? 0) as int,
      updatedAt: map['updatedAt'] is Timestamp
          ? (map['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'imageUrl': imageUrl,
      'stock': stock,
      'isAvailable': isAvailable,
      'prepTimeMinutes': prepTimeMinutes,
      'orderCount': orderCount,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  FoodItem copyWith({
    String? name,
    String? description,
    double? price,
    String? category,
    String? imageUrl,
    int? stock,
    bool? isAvailable,
    int? prepTimeMinutes,
    int? orderCount,
  }) {
    return FoodItem(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      stock: stock ?? this.stock,
      isAvailable: isAvailable ?? this.isAvailable,
      prepTimeMinutes: prepTimeMinutes ?? this.prepTimeMinutes,
      orderCount: orderCount ?? this.orderCount,
      updatedAt: DateTime.now(),
    );
  }
}
