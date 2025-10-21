import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:asdasd/src/data/repositories/cart_repository.dart';
import 'package:asdasd/src/data/models/cart_item.dart';

/// Provides an instance of [CartRepository].
final cartRepositoryProvider = Provider<CartRepository>((ref) {
  return CartRepository();
});

/// Provides the list of items in the cart.
final cartProvider = FutureProvider<List<CartItem>>((ref) async {
  final repo = ref.watch(cartRepositoryProvider);
  return repo.getCartItems();
});

/// Provides the total number of items in the cart.
final cartCountProvider = Provider<int>((ref) {
  final cartAsync = ref.watch(cartProvider);
  return cartAsync.maybeWhen(
    data: (items) => items.fold(0, (sum, item) => sum + item.quantity),
    orElse: () => 0,
  );
});
