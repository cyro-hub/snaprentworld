import 'package:in_app_purchase/in_app_purchase.dart';

class BuyTokenState {
  final bool isPurchasing;
  final String? error;
  final String? success;
  final List<ProductDetails> products;
  final ProductDetails? selectedProduct;
  final int availableTokens;

  const BuyTokenState({
    this.isPurchasing = false,
    this.error,
    this.success,
    this.products = const [],
    this.selectedProduct,
    this.availableTokens = 0,
  });

  BuyTokenState copyWith({
    bool? isPurchasing,
    String? error,
    String? success,
    List<ProductDetails>? products,
    ProductDetails? selectedProduct,
    int? availableTokens,
  }) {
    return BuyTokenState(
      isPurchasing: isPurchasing ?? this.isPurchasing,
      error: error,
      success: success,
      products: products ?? this.products,
      selectedProduct: selectedProduct ?? this.selectedProduct,
      availableTokens: availableTokens ?? this.availableTokens,
    );
  }
}
