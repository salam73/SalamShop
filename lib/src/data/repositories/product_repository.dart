import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:asdasd/src/data/providers/product_providers.dart';
import 'package:http/http.dart' as http;
import 'package:hive/hive.dart';
import 'package:asdasd/src/data/models/product.dart';

/// A repository for fetching products from a remote API and caching them locally.
class ProductRepository {
  /// The URL of the API to fetch products from.
  final String apiUrl;

  /// The name of the Hive box used for caching products.
  static const String boxName = "productsBox";

  ProductRepository(this.apiUrl);

  /// Fetches products from the API or from the local cache.
  ///
  /// If [forceRefresh] is true, it will always fetch from the API.
  /// Otherwise, it will return cached data if available.
  Future<List<Product>> fetchProducts({bool forceRefresh = false}) async {
    final box = await Hive.openBox<Product>(boxName);

    // If cached and not forced, return cache
    if (!forceRefresh && box.isNotEmpty) {
      return box.values.toList();
    }

    // Otherwise fetch from API
    final response = await http.get(Uri.parse(apiUrl));
    if (response.statusCode != 200) {
      throw Exception("Failed to load products");
    }

    final List<dynamic> data = jsonDecode(response.body);
    final products = data.map((json) => Product.fromJson(json)).toList();

    // Cache the new data
    await box.clear();
    await box.addAll(products);

    return products;
  }

  /// Refreshes the products in the background.
  ///
  /// This method fetches the latest products from the API and updates the
  /// local cache. It does not block the UI.
  Future<void> refreshProducts(WidgetRef ref) async {
    try {
      await fetchProducts(forceRefresh: true);
      // Invalidate the provider to reload from Hive
      ref.invalidate(productsProvider);
    } catch (e) {
      debugPrint("Background refresh failed: $e");
    }
  }
}
