import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:asdasd/src/data/models/cart_item.dart';
import 'package:asdasd/src/data/providers/cart_providers.dart';
import 'package:asdasd/src/presentation/screens/cart/cart_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  _CheckoutScreenState createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _phoneNumberController = TextEditingController();

  @override
  void dispose() {
    _phoneNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartAsync = ref.watch(cartProvider);

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                controller: _phoneNumberController,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: cartAsync.when(
                  data: (items) => items.isEmpty
                      ? const Center(
                          child: Text(
                            "Your cart is empty",
                            style: TextStyle(fontSize: 18),
                          ),
                        )
                      : _buildCartList(items),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text("Error: $err")),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => _submitOrder(ref),
                child: const Text('Submit Order'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCartList(List<CartItem> items) {
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return CartItemCard(item: item);
      },
    );
  }

  void _submitOrder(WidgetRef ref) async {
    final cartItems = await ref.read(cartProvider.future);
    if (cartItems.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Your cart is empty')));
      return;
    }

    final phoneNumber = _phoneNumberController.text;
    if (phoneNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your phone number')),
      );
      return;
    }

    final confirmed = await _showConfirmationDialog();
    if (confirmed != true) {
      return;
    }

    String message = 'New Order:\n\n';
    for (var item in cartItems) {
      message += '${item.product.name} - ${item.quantity}x\n';
      if (item.variation.isNotEmpty) {
        message +=
            '  ${item.variation.entries.map((e) => '${e.key}: ${e.value}').join(', ')}\n';
      }
      message += 'Price: ${item.price.toStringAsFixed(2)}\n\n';
    }

    final whatsappUrl =
        "whatsapp://send?phone=+4531223388&text=${Uri.encodeComponent(message)}";

    try {
      await launchUrl(Uri.parse(whatsappUrl));
      final repo = ref.read(cartRepositoryProvider);
      await repo.clearCart();
      ref.invalidate(cartProvider);

      GoRouter.of(context).go('/');
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not launch WhatsApp: $e')));
    }
  }

  Future<bool?> _showConfirmationDialog() {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Open WhatsApp'),
          content: const Text(
            'You will be redirected to WhatsApp to send your order details.',
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop(false);
              },
            ),
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.of(context).pop(true);
              },
            ),
          ],
        );
      },
    );
  }
}
