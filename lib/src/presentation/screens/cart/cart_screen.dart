import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:asdasd/src/data/models/cart_item.dart';
import 'package:asdasd/src/data/providers/cart_providers.dart';
import 'package:asdasd/src/presentation/screens/checkout/checkout_screen.dart';

import 'package:asdasd/src/presentation/utils/image_utils.dart';
import 'package:asdasd/src/presentation/utils/product_image_slider.dart';

/// A screen that displays the items in the shopping cart.
class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartAsync = ref.watch(cartProvider);

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(title: const Text("Your Cart")),
        body: cartAsync.when(
          data: (items) => items.isEmpty
              ? const Center(
                  child: Text(
                    "Your cart is empty",
                    style: TextStyle(fontSize: 18),
                  ),
                )
              : _buildCartList(items),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text("Error: $err")),
        ),
        bottomNavigationBar: cartAsync.when(
          data: (items) => items.isEmpty
              ? const SizedBox.shrink()
              : _buildCheckoutSection(context, items),
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        ),
      ),
    );
  }

  /// Builds the list of cart items.
  Widget _buildCartList(List<CartItem> items) {
    return ListView.builder(
      // reverse: true,
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return CartItemCard(item: item);
      },
    );
  }

  /// Builds the checkout section at the bottom of the screen.
  Widget _buildCheckoutSection(BuildContext context, List<CartItem> items) {
    final total = items.fold<double>(
      0,
      (sum, item) => sum + (item.price * item.quantity),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTotalRow(context, total),
          const SizedBox(height: 16),
          _buildCheckoutButton(context),
        ],
      ),
    );
  }

  Widget _buildTotalRow(BuildContext context, double total) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text("Total:", style: Theme.of(context).textTheme.headlineSmall),
        Text(
          total.toStringAsFixed(2),
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildCheckoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CheckoutScreen()),
          );
        },
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          "Proceed to Checkout",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}

/// A card that displays a single item in the cart.
class CartItemCard extends ConsumerWidget {
  final CartItem item;

  const CartItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imageUrls = getProductImageURLs(item.product.images.toList());

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            _buildProductImage(imageUrls),
            const SizedBox(width: 16),
            _buildItemDetails(context, ref, item.price),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage(List<String> imageUrls) {
    return SizedBox(
      width: 100,
      height: 100,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: imageUrls.isNotEmpty
            ? ProductImageSlider(imageURLs: [imageUrls.first])
            : const Icon(Icons.image, size: 50),
      ),
    );
  }

  Widget _buildItemDetails(BuildContext context, WidgetRef ref, double price) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.product.name,
            style: Theme.of(context).textTheme.titleLarge,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          _buildVariations(context),
          const SizedBox(height: 8),
          Text(
            price.toStringAsFixed(2),
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: Colors.green),
          ),
          const SizedBox(height: 8),
          _buildQuantityControls(context, ref),
        ],
      ),
    );
  }

  Widget _buildVariations(BuildContext context) {
    if (item.variation.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Variations:',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8.0,
          runSpacing: 4.0,
          children: item.variation.entries.map((entry) {
            return Text(
              '${entry.key}: ${entry.value}',
              style: Theme.of(context).textTheme.bodySmall,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildQuantityControls(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        _buildQuantityButton(
          icon: Icons.remove_circle_outline,
          onPressed: () => _decreaseQuantity(ref),
        ),
        Text(
          "${item.quantity}",
          style: Theme.of(context).textTheme.titleMedium,
        ),
        _buildQuantityButton(
          icon: Icons.add_circle_outline,
          onPressed: () => _increaseQuantity(ref),
        ),
        const Spacer(),
        _buildDeleteButton(context, ref),
      ],
    );
  }

  Widget _buildQuantityButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return IconButton(icon: Icon(icon), onPressed: onPressed);
  }

  Widget _buildDeleteButton(BuildContext context, WidgetRef ref) {
    return IconButton(
      icon: const Icon(Icons.delete_outline, color: Colors.red),
      onPressed: () => _removeFromCart(context, ref),
    );
  }

  void _increaseQuantity(WidgetRef ref) async {
    final repo = ref.read(cartRepositoryProvider);
    await repo.increaseQuantity(item.product.id, item.variation);
    ref.invalidate(cartProvider);
  }

  void _decreaseQuantity(WidgetRef ref) async {
    final repo = ref.read(cartRepositoryProvider);
    await repo.decreaseQuantity(item.product.id, item.variation);
    ref.invalidate(cartProvider);
  }

  void _removeFromCart(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(cartRepositoryProvider);
    await repo.removeFromCart(item.product.id, item.variation);
    ref.invalidate(cartProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("${item.product.name} removed from cart")),
    );
  }
}
