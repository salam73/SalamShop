import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:asdasd/src/data/models/product.dart';
import 'package:asdasd/src/data/providers/cart_providers.dart';
import 'package:asdasd/src/presentation/screens/product_detail/product_detail_screen.dart';
import 'package:asdasd/src/presentation/utils/image_utils.dart';
import 'package:asdasd/src/presentation/utils/product_image_slider.dart';

class ProductDetailDesktop extends ConsumerWidget {
  final Product product;

  const ProductDetailDesktop({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImageSlider(context, product),
              const SizedBox(height: 16),
              _buildProductInfo(context, ref, product),
              const SizedBox(height: 24),
              _buildAddToCartButton(context, ref, product),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageSlider(BuildContext context, Product product) {
    final imageUrls = getProductImageURLs(product.images.toList());
    if (imageUrls.isNotEmpty) {
      return Center(
        child: SizedBox(
          height: MediaQuery.of(context).size.width * 0.5,
          //width: MediaQuery.of(context).size.width / 2,
          child: ProductImageSlider(imageURLs: imageUrls),
        ),
      );
    }
    return const Icon(Icons.image, size: 100); // Placeholder if no images
  }

  Widget _buildProductInfo(
    BuildContext context,
    WidgetRef ref,
    Product product,
  ) {
    final selectedSize = ref.watch(selectedSizeProvider);
    final selectedColor = ref.watch(selectedColorProvider);

    int sizeIndex = selectedSize != null
        ? product.sizes.indexOf(selectedSize)
        : 0;
    int colorIndex = selectedColor != null
        ? product.colors.indexOf(selectedColor)
        : 0;
    int priceIndex = (sizeIndex * product.colors.length) + colorIndex;

    final price = product.price.length > priceIndex
        ? double.tryParse(product.price[priceIndex]) ?? 0.0
        : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.name,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text("Categories: ${product.categories}"),
        const SizedBox(height: 8),
        if (product.sizes.isNotEmpty) _buildSizeSelector(context, ref, product),
        if (product.colors.isNotEmpty)
          _buildColorSelector(context, ref, product),
        const SizedBox(height: 8),
        Text(
          "Price: ${price.toStringAsFixed(2)}",
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(color: Colors.green),
        ),
        if (product.description.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            product.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ],
    );
  }

  Widget _buildSizeSelector(
    BuildContext context,
    WidgetRef ref,
    Product product,
  ) {
    final selectedSize = ref.watch(selectedSizeProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Sizes:", style: TextStyle(fontWeight: FontWeight.bold)),
        Wrap(
          spacing: 8.0,
          children: product.sizes.map((size) {
            return ChoiceChip(
              label: Text(size),
              selected: selectedSize == size,
              onSelected: (selected) {
                ref.read(selectedSizeProvider.notifier).state = selected
                    ? size
                    : null;
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildColorSelector(
    BuildContext context,
    WidgetRef ref,
    Product product,
  ) {
    final selectedColor = ref.watch(selectedColorProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Colors:", style: TextStyle(fontWeight: FontWeight.bold)),
        Wrap(
          spacing: 8.0,
          children: product.colors.map((color) {
            return ChoiceChip(
              label: Text(color),
              selected: selectedColor == color,
              onSelected: (selected) {
                ref.read(selectedColorProvider.notifier).state = selected
                    ? color
                    : null;
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildAddToCartButton(
    BuildContext context,
    WidgetRef ref,
    Product product,
  ) {
    final hasVariations = product.sizes.isNotEmpty || product.colors.isNotEmpty;
    final selectedSize = ref.watch(selectedSizeProvider);
    final selectedColor = ref.watch(selectedColorProvider);

    final isVariationSelected =
        (!product.sizes.isNotEmpty || selectedSize != null) &&
        (!product.colors.isNotEmpty || selectedColor != null);

    int sizeIndex = selectedSize != null
        ? product.sizes.indexOf(selectedSize)
        : 0;
    int colorIndex = selectedColor != null
        ? product.colors.indexOf(selectedColor)
        : 0;
    int priceIndex = (sizeIndex * product.colors.length) + colorIndex;

    final price = product.price.length > priceIndex
        ? double.tryParse(product.price[priceIndex]) ?? 0.0
        : 0.0;

    return Center(
      child: ElevatedButton.icon(
        onPressed: hasVariations && !isVariationSelected
            ? null
            : () async {
                final variation = <String, String>{};
                if (selectedSize != null) {
                  variation['Size'] = selectedSize;
                }
                if (selectedColor != null) {
                  variation['Color'] = selectedColor;
                }

                final repo = ref.read(cartRepositoryProvider);
                await repo.addToCart(product, variation, price);
                ref.invalidate(cartProvider); // refresh cart
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("${product.name} added to cart")),
                );
              },
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text("Add to Cart"),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
          textStyle: const TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
