import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:asdasd/src/data/providers/cart_providers.dart';
import 'package:asdasd/src/presentation/screens/cart/cart_screen.dart';
import 'package:asdasd/src/data/providers/product_providers.dart';
import 'package:asdasd/src/presentation/screens/product_list/layouts/product_list_desktop.dart';
import 'package:asdasd/src/presentation/screens/product_list/layouts/product_list_mobile.dart';
import 'package:flutter_riverpod/legacy.dart';

final selectedSizeProvider = StateProvider.autoDispose<String?>((ref) => null);
final selectedColorProvider = StateProvider.autoDispose<String?>((ref) => null);

/// The main screen that displays a list of products.
///
/// This screen uses a [LayoutBuilder] to switch between a mobile and a desktop layout.
class ProductListScreen extends ConsumerWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("البضائع"),
        actions: [
          _buildCartButton(context, ref),
          _buildCategoryDropdown(context, ref),
          _buildRefreshButton(context, ref),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 600) {
            return const ProductListMobile();
          } else {
            return const ProductListDesktop();
          }
        },
      ),
    );
  }

  Widget _buildCategoryDropdown(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(uniqueCategoriesProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);

    return categoriesAsync.when(
      data: (categories) {
        return DropdownButton<String>(
          value: selectedCategory,
          onChanged: (String? newValue) {
            ref.read(selectedCategoryProvider.notifier).state = newValue!;
          },
          items: categories.map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(value: value, child: Text(value));
          }).toList(),
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (err, stack) => const SizedBox.shrink(),
    );
  }

  Widget _buildRefreshButton(BuildContext context, WidgetRef ref) {
    return IconButton(
      icon: const Icon(Icons.refresh),
      onPressed: () {
        ref.read(productRepositoryProvider).refreshProducts(ref);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Refreshing products...")));
      },
    );
  }

  Widget _buildCartButton(BuildContext context, WidgetRef ref) {
    return IconButton(
      icon: Stack(
        children: [
          const Icon(Icons.shopping_cart),
          Positioned(
            right: 0,
            child: CircleAvatar(
              radius: 8,
              backgroundColor: Colors.red,
              child: Text(
                ref.watch(cartCountProvider).toString(),
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CartScreen()),
        );
      },
    );
  }
}
