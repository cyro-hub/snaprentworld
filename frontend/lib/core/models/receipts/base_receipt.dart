sealed class ReceiptStatus {
  const ReceiptStatus();
}

class ReceiptInitial extends ReceiptStatus {
  const ReceiptInitial();
}

class ReceiptLoading extends ReceiptStatus {
  const ReceiptLoading();
}

abstract class BaseReceipt {
  String get orderId;
  String get status;
  String get amount;
  String get currency;
  String get payerName;
  String get payerEmail;
  DateTime get createTime;
}

class ReceiptLoaded<T extends BaseReceipt> extends ReceiptStatus {
  final T receipt;
  ReceiptLoaded(this.receipt);
}

class ReceiptError extends ReceiptStatus {
  final String message;
  ReceiptError(this.message);
}
