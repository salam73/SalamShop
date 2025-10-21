import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:asdasd/src/data/models/cart_item.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'src/data/models/product.dart';
import 'src/presentation/screens/product_list/product_list_screen.dart';
import 'src/presentation/screens/product_detail/product_detail_screen.dart';

//
/// The entry point of the application.
void main() async {
  // Ensure that the Flutter binding is initialized.
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for local storage.
  await Hive.initFlutter();

  // Register Hive adapters for the data models.
  Hive.registerAdapter(ProductAdapter());
  Hive.registerAdapter(CartItemAdapter());

  // Run the app within a [ProviderScope] to enable Riverpod.
  runApp(const ProviderScope(child: MyApp()));
}

/// The root widget of the application.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: "Product App",
      theme: ThemeData(primarySwatch: Colors.green),
      routerConfig: _router,
      builder: (context, child) {
        // Force right-to-left text direction for the entire app.
        return Directionality(textDirection: TextDirection.rtl, child: child!);
      },
    );
  }
}

final _router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const ProductListScreen()),
    GoRoute(
      path: '/products/:productId',
      builder: (context, state) {
        final productId = state.pathParameters['productId'];
        return ProductDetailScreen(productId: productId!);
      },
    ),
  ],
);
