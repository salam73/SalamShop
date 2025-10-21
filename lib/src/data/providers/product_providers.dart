import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:asdasd/src/data/models/product.dart';
import 'package:asdasd/src/data/repositories/product_repository.dart';
import 'package:flutter_riverpod/legacy.dart';

/// Provides an instance of [ProductRepository].
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  // TODO: Move this URL to a configuration file.
  return ProductRepository(
    "https://script.google.com/macros/s/AKfycbwN6R_kyjB1mZ3vQzW4OYjdwDpoHfSnKERfLTwRZJUmWUKlfzfuvxfA_bUuxVwm2Wq_1Q/exec",
  );
});

/// Provides the current search query.
final searchQueryProvider = StateProvider<String>((ref) => "");

/// Defines the filter mode for the product list.
enum FilterMode { category, shopname }

/// Provides the current filter mode.
final filterModeProvider = StateProvider<FilterMode>(
  (ref) => FilterMode.category, // Default to category
);

/// Provides the currently selected category filter.
final selectedCategoryProvider = StateProvider<String>(
  (ref) => "All", // Default to "All"
);

/// Provides the currently selected shop name filter.
final selectedShopNameProvider = StateProvider<String>(
  (ref) => "All", // Default to "All"
);

/// Provides a list of unique categories from all products.
final uniqueCategoriesProvider = FutureProvider<List<String>>((ref) {
  final productsAsync = ref.watch(productsProvider);
  return productsAsync.maybeWhen(
    data: (products) {
      final categories = products
          .expand((p) => p.categories.split(","))
          .map((c) => c.trim())
          .where((c) => c.isNotEmpty)
          .toSet();
      return ["All", ...categories];
    },
    orElse: () => ["All"],
  );
});

/// Provides a list of unique shop names from all products.
final uniqueShopNamesProvider = FutureProvider<List<String>>((ref) {
  final productsAsync = ref.watch(productsProvider);
  return productsAsync.maybeWhen(
    data: (products) {
      final shopNames = products
          .map((p) => p.shopname.trim())
          .where((s) => s.isNotEmpty)
          .toSet();
      return ["All", ...shopNames];
    },
    orElse: () => ["All"],
  );
});

/// Provides the list of all products.
final productsProvider = FutureProvider<List<Product>>((ref) async {
  final repo = ref.watch(productRepositoryProvider);
  return repo.fetchProducts(forceRefresh: false);
});

/// Provides a filtered list of products based on the current search query and filters.
final filteredProductsProvider = Provider<List<Product>>((ref) {
  final query = ref.watch(searchQueryProvider).toLowerCase();
  final filterMode = ref.watch(filterModeProvider);
  final selectedCategory = ref.watch(selectedCategoryProvider);
  final selectedShopName = ref.watch(selectedShopNameProvider);
  final productsAsync = ref.watch(productsProvider);

  return productsAsync.maybeWhen(
    data: (products) {
      var filteredProducts = products;

      // Apply category or shop name filter
      if (filterMode == FilterMode.category && selectedCategory != "All") {
        filteredProducts = filteredProducts.where((p) {
          return p.categories
              .split(',')
              .any(
                (c) => c.trim().toLowerCase() == selectedCategory.toLowerCase(),
              );
        }).toList();
      } else if (filterMode == FilterMode.shopname &&
          selectedShopName != "All") {
        filteredProducts = filteredProducts
            .where(
              (p) => p.shopname.toLowerCase() == selectedShopName.toLowerCase(),
            )
            .toList();
      }

      // Apply search query filter
      if (query.isNotEmpty) {
        filteredProducts = filteredProducts.where((p) {
          return p.name.toLowerCase().contains(query) ||
              p.sizes.any((s) => s.toLowerCase().contains(query)) ||
              p.colors.any((c) => c.toLowerCase().contains(query)) ||
              p.description.toLowerCase().contains(query);
        }).toList();
      }

      return filteredProducts;
    },
    orElse: () => [],
  );
});
