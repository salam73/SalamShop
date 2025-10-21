import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:go_router/go_router.dart';
import 'package:asdasd/src/data/providers/product_providers.dart';
import 'package:asdasd/src/presentation/screens/product_detail/layouts/product_detail_desktop.dart';
import 'package:asdasd/src/presentation/screens/product_detail/layouts/product_detail_mobile.dart';

final selectedSizeProvider = StateProvider.autoDispose<String?>((ref) => null);
final selectedColorProvider = StateProvider.autoDispose<String?>((ref) => null);

class ProductDetailScreen extends ConsumerWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider);

    return productsAsync.when(
      data: (products) {
        final product = products.firstWhere(
          (p) => p.id.toString() == productId,
        );

        return SafeArea(
          child: Scaffold(
            appBar: AppBar(
              //  title: Text(product.name),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  context.go(''); // Use go_router to pop the screen
                },
              ),
            ),
            body: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 600) {
                  return ProductDetailMobile(product: product);
                } else {
                  return ProductDetailDesktop(product: product);
                }
              },
            ),
            // SingleChildScrollView(
            //   child: Padding(
            //     padding: const EdgeInsets.all(16.0),
            //     child: Column(
            //       crossAxisAlignment: CrossAxisAlignment.start,
            //       children: [
            //         _buildImageSlider(context, product),
            //         const SizedBox(height: 16),
            //         _buildProductInfo(context, ref, product),
            //         const SizedBox(height: 24),
            //         _buildAddToCartButton(context, ref, product),
            //       ],
            //     ),
            //   ),
            // ),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text("Error: $err")),
    );
  }
}
