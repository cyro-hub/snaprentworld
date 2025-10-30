import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:http/http.dart' as http;
import 'package:snaprent/core/models/buy_token_state.dart';
import 'package:snaprent/core/providers/auth_provider.dart';
import 'package:snaprent/core/providers/snackbar_provider.dart';

class BuyTokenController extends StateNotifier<BuyTokenState> {
  final Ref ref;
  final InAppPurchase _iap = InAppPurchase.instance;

  BuyTokenController(this.ref) : super(const BuyTokenState()) {
    initStoreInfo();
    fetchAvailableTokens();
  }

  final List<String> _productIds = [
    'token_pack_2',
    'token_pack_5',
    'token_pack_10',
  ];

  Future<void> fetchAvailableTokens() async {
    final userId = ref.read(authProvider).value?.userId;
    if (userId == null) return;

    const backendUrl = "https://your-api.com/api/v1/tokens/user";

    try {
      final response = await http.get(Uri.parse("$backendUrl/$userId"));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final tokens = data['availableTokens'] ?? 0;
        state = state.copyWith(availableTokens: tokens);
      } else {
        state = state.copyWith(error: "Failed to load tokens");
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> initStoreInfo() async {
    final bool available = await _iap.isAvailable();
    if (!available) {
      state = state.copyWith(error: "Store not available");
      return;
    }

    final response = await _iap.queryProductDetails(_productIds.toSet());
    if (response.error != null) {
      state = state.copyWith(error: response.error!.message);
    } else {
      state = state.copyWith(products: response.productDetails);
    }
  }

  void selectProduct(ProductDetails product) {
    state = state.copyWith(selectedProduct: product);
  }

  Future<void> buySelectedProduct() async {
    final userId = ref.read(authProvider).value?.userId;
    if (userId == null) {
      ref
          .read(snackbarNotifierProvider.notifier)
          .show("Please log in first", type: SnackbarType.error);
      return;
    }

    final product = state.selectedProduct;
    if (product == null) {
      ref
          .read(snackbarNotifierProvider.notifier)
          .show("Please select a token pack", type: SnackbarType.warning);
      return;
    }

    state = state.copyWith(isPurchasing: true);

    final purchaseParam = PurchaseParam(productDetails: product);
    _iap.buyConsumable(purchaseParam: purchaseParam);
    _listenToPurchaseUpdated(userId);
  }

  void _listenToPurchaseUpdated(String userId) {
    _iap.purchaseStream.listen((purchases) async {
      for (final PurchaseDetails purchase in purchases) {
        switch (purchase.status) {
          case PurchaseStatus.purchased:
            await _verifyPurchase(purchase, userId);
            break;
          case PurchaseStatus.error:
            state = state.copyWith(
              error: purchase.error?.message,
              isPurchasing: false,
            );
            break;
          case PurchaseStatus.canceled:
            state = state.copyWith(
              error: "Purchase canceled",
              isPurchasing: false,
            );
            break;
          default:
            break;
        }
      }
    });
  }

  Future<void> _verifyPurchase(PurchaseDetails purchase, String userId) async {
    const backendUrl = "https://your-api.com/api/v1/tokens/verify";

    final body = {
      "purchaseToken": purchase.verificationData.serverVerificationData,
      "productId": purchase.productID,
      "packageName": "com.snaprent.app",
      "userId": userId,
    };

    try {
      final response = await http.post(
        Uri.parse(backendUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        state = state.copyWith(
          success: "Purchase verified successfully",
          isPurchasing: false,
        );
      } else {
        final err = jsonDecode(response.body);
        state = state.copyWith(
          error: err["error"] ?? "Failed to verify purchase",
          isPurchasing: false,
        );
      }
    } catch (e) {
      state = state.copyWith(error: e.toString(), isPurchasing: false);
    }
  }
}

final buyTokenControllerProvider =
    StateNotifierProvider<BuyTokenController, BuyTokenState>(
      (ref) => BuyTokenController(ref),
    );
