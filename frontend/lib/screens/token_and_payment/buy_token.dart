import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:snaprent/core/controllers/buy_token_controller.dart';

class BuyTokenScreen extends ConsumerWidget {
  const BuyTokenScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(buyTokenControllerProvider);
    final controller = ref.read(buyTokenControllerProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: state.products.isEmpty
              ? Center(
                  child: state.error != null
                      ? Text(
                          state.error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        )
                      : const CircularProgressIndicator(),
                )
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- Available Tokens ---
                      Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        margin: const EdgeInsets.only(bottom: 20),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 20,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Available Tokens",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.indigo,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    '🏡 One SnapRent token equals one property! '
                                    'Each token lasts for 6 weeks, so take your time to explore and enjoy your property experience.',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.military_tech,
                                    color: Colors.amber,
                                    size: 28,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${state.availableTokens}',
                                    style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      // --- Token Packs ---
                      const Text(
                        "Select a token pack",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      ...state.products.map(
                        (product) => Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          color: state.selectedProduct?.id == product.id
                              ? Colors.indigo.shade50
                              : Colors.white,
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: const Icon(
                              Icons.military_tech,
                              color: Colors.amber,
                            ),
                            title: Text(
                              product.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            subtitle: Text(
                              product.price,
                              style: const TextStyle(color: Colors.black54),
                            ),
                            trailing: Radio<ProductDetails>(
                              value: product,
                              groupValue: state.selectedProduct,
                              onChanged: (p) => controller.selectProduct(p!),
                              activeColor: Colors.indigo,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // --- Purchase Button ---
                      if (state.isPurchasing)
                        const Center(child: CircularProgressIndicator())
                      else
                        ElevatedButton.icon(
                          onPressed: controller.buySelectedProduct,
                          icon: const Icon(Icons.payment),
                          label: const Text(
                            "Buy Now",
                            style: TextStyle(fontSize: 18),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.indigo,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 4,
                          ),
                        ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
