import 'package:hive/hive.dart';
import 'package:asdasd/src/data/models/cart_item.dart';
import 'package:asdasd/src/data/models/product.dart';

/// A repository for managing the shopping cart.
class CartRepository {
  /// The name of the Hive box used for storing cart items.
  static const String boxName = "cartBox";

  /// Opens the cart box.
  Future<Box<CartItem>> _openBox() async {
    return await Hive.openBox<CartItem>(boxName);
  }

  /// Returns all items in the cart in reverse order.
  Future<List<CartItem>> getCartItems() async {
    final box = await _openBox();
    return box.values.toList().reversed.toList();
  }

  /// Adds a product to the cart.
  ///
  /// If the product is already in the cart, its quantity is increased.
  Future<void> addToCart(
    Product product,
    Map<String, String> variation,
    double price,
  ) async {
    final box = await _openBox();
    CartItem? existingItem;
    dynamic existingItemKey;

    for (var key in box.keys) {
      final item = box.get(key);
      if (item != null &&
          item.product.id == product.id &&
          _areVariationsEqual(item.variation, variation)) {
        existingItem = item;
        existingItemKey = key;
        break;
      }
    }

    if (existingItem != null) {
      existingItem.quantity++;
      await box.put(existingItemKey, existingItem);
    } else {
      await box.add(
        CartItem(
          product: product,
          variation: variation,
          price: price,
          quantity: 1,
        ),
      );
    }
  }

  bool _areVariationsEqual(Map<String, String> v1, Map<String, String> v2) {
    if (v1.length != v2.length) return false;
    for (var key in v1.keys) {
      if (v1[key] != v2[key]) return false;
    }
    return true;
  }

  /// Removes a product from the cart.
  Future<void> removeFromCart(
    String productId,
    Map<String, String> variation,
  ) async {
    final box = await _openBox();
    final itemKey = _findItemKeyByProductIdAndVariation(
      box,
      productId,
      variation,
    );
    if (itemKey != null) {
      await box.delete(itemKey);
    }
  }

  /// Increases the quantity of a product in the cart.
  Future<void> increaseQuantity(
    String productId,
    Map<String, String> variation,
  ) async {
    final box = await _openBox();
    final itemKey = _findItemKeyByProductIdAndVariation(
      box,
      productId,
      variation,
    );
    if (itemKey != null) {
      final item = box.get(itemKey)!;
      item.quantity++;
      await box.put(itemKey, item);
    }
  }

  /// Decreases the quantity of a product in the cart.
  ///
  /// If the quantity becomes 0, the item is removed from the cart.
  Future<void> decreaseQuantity(
    String productId,
    Map<String, String> variation,
  ) async {
    final box = await _openBox();
    final itemKey = _findItemKeyByProductIdAndVariation(
      box,
      productId,
      variation,
    );
    if (itemKey != null) {
      final item = box.get(itemKey)!;
      if (item.quantity > 1) {
        item.quantity--;
        await box.put(itemKey, item);
      } else {
        await box.delete(itemKey);
      }
    }
  }

  dynamic _findItemKeyByProductIdAndVariation(
    Box<CartItem> box,
    String productId,
    Map<String, String> variation,
  ) {
    for (var key in box.keys) {
      final item = box.get(key);
      if (item != null &&
          item.product.id == productId &&
          _areVariationsEqual(item.variation, variation)) {
        return key;
      }
    }
    return null;
  }

  /// Clears all items from the cart.
  Future<void> clearCart() async {
    final box = await _openBox();
    await box.clear();
  }
}
