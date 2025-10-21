import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:asdasd/src/data/providers/product_providers.dart';
import 'package:asdasd/src/presentation/screens/product_list/widgets/product_list_widgets.dart';

/// The desktop layout for the product list screen.
class ProductListDesktop extends ConsumerWidget {
  const ProductListDesktop({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(children: [_buildFilterPanel(ref), _buildProductGrid()]);
  }

  /// Builds the filter panel on the left side of the screen.
  Widget _buildFilterPanel(WidgetRef ref) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.all(8),
      child: Container(
        width: 250,
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Filters",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            _buildSearchBar(ref),
            const SizedBox(height: 16),
            const Text(
              "Filter by",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            buildFilterToggle(ref),
            const SizedBox(height: 16),
            Expanded(child: buildFilterChips(ref, axis: Axis.vertical)),
          ],
        ),
      ),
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

  /// Builds the product grid.
  Widget _buildProductGrid() {
    return Expanded(
      child: LayoutBuilder(
        builder: (context, constraints) {
          int crossAxisCount = 2;
          if (constraints.maxWidth > 900) {
            crossAxisCount = 4;
          } else if (constraints.maxWidth > 600) {
            crossAxisCount = 3;
          }
          return Consumer(
            builder: (context, ref, child) {
              return buildProductGrid(ref, crossAxisCount);
            },
          );
        },
      ),
    );
  }
}
