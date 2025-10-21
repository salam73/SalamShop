import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:asdasd/src/data/models/product.dart';
import 'package:asdasd/src/data/providers/cart_providers.dart';
import 'package:asdasd/src/data/providers/product_providers.dart';
import 'package:go_router/go_router.dart';
import 'package:asdasd/src/presentation/utils/image_utils.dart';
import 'package:asdasd/src/presentation/utils/product_image_slider.dart';

/// Builds the toggle buttons for switching between category and shop name filters.
Widget buildFilterToggle(WidgetRef ref) {
  final filterMode = ref.watch(filterModeProvider);

  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: ToggleButtons(
      isSelected: [
        filterMode == FilterMode.category,
        filterMode == FilterMode.shopname,
      ],
      onPressed: (index) {
        final notifier = ref.read(filterModeProvider.notifier);
        notifier.state = index == 0 ? FilterMode.category : FilterMode.shopname;
      },
      borderRadius: BorderRadius.circular(8.0),
      children: const [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0),
          child: Text("Categories"),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0),
          child: Text("Shops"),
        ),
      ],
    ),
  );
}

/// Builds the filter chips for categories or shop names.
Widget buildFilterChips(WidgetRef ref, {Axis axis = Axis.horizontal}) {
  final filterMode = ref.watch(filterModeProvider);
  final asyncItems = filterMode == FilterMode.category
      ? ref.watch(uniqueCategoriesProvider)
      : ref.watch(uniqueShopNamesProvider);
  final selectedItem = filterMode == FilterMode.category
      ? ref.watch(selectedCategoryProvider)
      : ref.watch(selectedShopNameProvider);

  return asyncItems.when(
    data: (items) {
      return axis == Axis.horizontal
          ? _buildHorizontalChipList(ref, items, selectedItem)
          : _buildVerticalChipList(ref, items, selectedItem);
    },
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (err, stack) => Center(child: Text("Error loading filters: $err")),
  );
}

Widget _buildHorizontalChipList(
  WidgetRef ref,
  List<String> items,
  String selectedItem,
) {
  return Container(
    height: 50, // Fixed height for the horizontal list
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _buildChip(ref, item, item == selectedItem);
      },
    ),
  );
}

Widget _buildVerticalChipList(
  WidgetRef ref,
  List<String> items,
  String selectedItem,
) {
  return ListView.builder(
    itemCount: items.length,
    itemBuilder: (context, index) {
      final item = items[index];
      return _buildChip(ref, item, item == selectedItem);
    },
  );
}

Widget _buildChip(WidgetRef ref, String item, bool isSelected) {
  final filterMode = ref.watch(filterModeProvider);
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 0.0),
    child: ChoiceChip(
      label: Text(item),
      selected: isSelected,
      selectedColor: Theme.of(ref.context).primaryColor,
      onSelected: (selected) {
        if (selected) {
          if (filterMode == FilterMode.category) {
            ref.read(selectedCategoryProvider.notifier).state = item;
          } else {
            ref.read(selectedShopNameProvider.notifier).state = item;
          }
        }
      },
      labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
    ),
  );
}

/// Builds the grid of products.
Widget buildProductGrid(WidgetRef ref, int crossAxisCount) {
  final productsAsync = ref.watch(productsProvider);
  final filteredProducts = ref.watch(filteredProductsProvider);

  return productsAsync.when(
    data: (_) {
      if (filteredProducts.isEmpty) {
        return const Center(child: Text("No products found"));
      }

      return MasonryGridView.count(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        padding: const EdgeInsets.all(8),
        itemCount: filteredProducts.length,
        itemBuilder: (context, index) {
          final product = filteredProducts[index];
          return ProductCard(product: product);
        },
      );
    },
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (err, stack) => Center(child: Text("Error: $err")),
  );
}

/// A card that displays a single product.
class ProductCard extends ConsumerWidget {
  final Product product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imageUrls = getProductImageURLs(product.images.toList());
    final price = product.price.isNotEmpty
        ? double.tryParse(product.price.first) ?? 0.0
        : 0.0;

    return InkWell(
      onTap: () {
        context.go('/products/${product.id}');
      },
      borderRadius: BorderRadius.circular(12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        elevation: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (imageUrls.isNotEmpty)
              ProductImageSlider(
                imageURLs: imageUrls,
                onImageTap: (idx) {
                  context.go('/products/${product.id}');
                },
              )
            else
              Image.asset('assets/placeholder.png', fit: BoxFit.cover),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: _buildProductInfo(context, ref, price),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductInfo(BuildContext context, WidgetRef ref, double price) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.name,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          price.toStringAsFixed(2),
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(color: Colors.green),
        ),
        if (product.description.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            product.description,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: 8),
        _buildProductButton(context, ref),
      ],
    );
  }

  Widget _buildProductButton(BuildContext context, WidgetRef ref) {
    final hasVariations = product.sizes.isNotEmpty || product.colors.isNotEmpty;

    return SizedBox(
      width: double.infinity,
      child: hasVariations
          ? _buildChooseVariationButton(context, ref)
          : _buildAddToCartButton(context, ref),
    );
  }

  Widget _buildChooseVariationButton(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () {
        context.go('/products/${product.id}');
      },
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 8),
        textStyle: const TextStyle(fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: const Text("Choose a variation"),
    );
  }

  Widget _buildAddToCartButton(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () async {
        final repo = ref.read(cartRepositoryProvider);
        final price = product.price.isNotEmpty
            ? double.tryParse(product.price.first) ?? 0.0
            : 0.0;
        await repo.addToCart(product, {}, price);
        ref.invalidate(cartProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("${product.name} added to cart")),
        );
      },
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 8),
        textStyle: const TextStyle(fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: const Text("Add to Cart"),
    );
  }
}
