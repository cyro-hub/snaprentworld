import 'package:snaprent/core/models/receipts/base_receipt.dart';

class PaypalReceipt implements BaseReceipt {
  @override
  final String orderId;
  @override
  final String status;
  @override
  final String amount;
  @override
  final String currency;
  @override
  final String payerName;
  @override
  final String payerEmail;
  @override
  final DateTime createTime;

  PaypalReceipt({
    required this.orderId,
    required this.status,
    required this.amount,
    required this.currency,
    required this.payerName,
    required this.payerEmail,
    required this.createTime,
  });

  factory PaypalReceipt.fromMap(Map<String, dynamic> map) {
    return PaypalReceipt(
      orderId: map['orderId'] as String,
      status: map['status'] as String,
      amount: map['amount'] as String,
      currency: map['currency'] as String,
      payerName: map['payerName'] as String,
      payerEmail: map['payerEmail'] as String,
      createTime: DateTime.parse(map['createTime'] as String),
    );
  }
}
