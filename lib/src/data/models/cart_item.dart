import 'package:hive/hive.dart';
import 'product.dart';

part 'cart_item.g.dart';

/// Represents an item in the shopping cart.
@HiveType(typeId: 1)
class CartItem extends HiveObject {
  /// The product in the cart.
  @HiveField(0)
  final Product product;

  /// The quantity of the product in the cart.
  @HiveField(1)
  int quantity;

  @HiveField(2)
  final Map<String, String> variation;

  @HiveField(3)
  final double price;

  CartItem({
    required this.product,
    this.quantity = 1,
    required this.variation,
    required this.price,
  });
}
