import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:asdasd/src/data/providers/product_providers.dart';
import 'package:asdasd/src/presentation/screens/product_list/widgets/product_list_widgets.dart';

/// The mobile layout for the product list screen.
class ProductListMobile extends ConsumerWidget {
  const ProductListMobile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        _buildSearchBar(ref),
        _buildFilterSection(ref),
        Expanded(child: buildProductGrid(ref, 2)),
      ],
    );
  }

  /// Builds the search bar.
  Widget _buildSearchBar(WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextField(
        decoration: const InputDecoration(
          hintText: "Search products...",
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        ),
        onChanged: (value) {
          ref.read(searchQueryProvider.notifier).state = value;
        },
      ),
    );
  }

  /// Builds the filter section, which is an [ExpansionTile].
  Widget _buildFilterSection(WidgetRef ref) {
    return ExpansionTile(
      title: const Text('Filters'),
      children: [buildFilterToggle(ref), buildFilterChips(ref)],
    );
  }
}
