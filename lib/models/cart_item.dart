import 'food_item.dart';

class CartItem {
  final FoodItem foodItem;
  int quantity;

  CartItem({
    required this.foodItem,
    this.quantity = 1,
  });

  double get subtotal => foodItem.price * quantity;

  Map<String, dynamic> toOrderItemMap() {
    return {
      'foodId': foodItem.id,
      'name': foodItem.name,
      'price': foodItem.price,
      'quantity': quantity,
      'subtotal': subtotal,
    };
  }
}
