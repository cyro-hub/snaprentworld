import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class TokenPurchaseService {
  final InAppPurchase _iap = InAppPurchase.instance;
  final Set<String> _productIds = {'custom_token_pack'};
  late List<ProductDetails> products;
  late Stream<List<PurchaseDetails>> _subscription;

  Future<void> init() async {
    final available = await _iap.isAvailable();
    if (!available) return;

    final response = await _iap.queryProductDetails(_productIds);
    products = response.productDetails;
    _subscription = _iap.purchaseStream;
  }

  Future<void> buyTokens(
    ProductDetails product,
    int quantity,
    String jwtToken,
  ) async {
    if (quantity < 2) throw Exception("Minimum 2 tokens required");

    final purchaseParam = PurchaseParam(productDetails: product);
    await _iap.buyConsumable(purchaseParam: purchaseParam);

    _subscription.listen((purchases) async {
      for (final purchase in purchases) {
        if (purchase.status == PurchaseStatus.purchased) {
          await verifyPurchaseWithServer(purchase, quantity, jwtToken);
          await _iap.completePurchase(purchase);
        } else if (purchase.status == PurchaseStatus.error) {
          print("Purchase error: ${purchase.error}");
        }
      }
    });
  }

  Future<void> verifyPurchaseWithServer(
    PurchaseDetails purchase,
    int quantity,
    String jwtToken,
  ) async {
    final res = await http.post(
      Uri.parse("https://your-api.com/api/v1/purchases/verify"),
      headers: {
        "Authorization": "Bearer $jwtToken",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "purchaseToken": purchase.verificationData.serverVerificationData,
        "productId": purchase.productID,
        "quantity": quantity,
      }),
    );

    if (res.statusCode != 200) {
      print("Verification failed: ${res.body}");
    }
  }
}
