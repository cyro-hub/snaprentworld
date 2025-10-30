// snaprent/core/models/enums/payment_option.dart

import 'package:flutter/material.dart';

enum PaymentOption { MTN_MOMO_PAY, PAYPAL }

extension PaymentOptionExtension on PaymentOption {
  String get displayName {
    switch (this) {
      case PaymentOption.MTN_MOMO_PAY:
        return 'MTN MoMo Pay';
      case PaymentOption.PAYPAL:
        return 'Pay with PayPal';
    }
  }

  IconData get iconData {
    switch (this) {
      case PaymentOption.MTN_MOMO_PAY:
        return Icons.phone_android;
      case PaymentOption.PAYPAL:
        return Icons.payment;
    }
  }

  Color get primaryColor {
    switch (this) {
      case PaymentOption.MTN_MOMO_PAY:
        return const Color(0xFFFFCC00);
      case PaymentOption.PAYPAL:
        return const Color(0xFF003087);
    }
  }

  Color get textColor {
    switch (this) {
      case PaymentOption.MTN_MOMO_PAY:
        return Colors.white;
      case PaymentOption.PAYPAL:
        return const Color(0xFF003087);
    }
  }
}

extension PaymentOptionHelper on PaymentOption {
  static PaymentOption? fromString(String paymentString) {
    try {
      return PaymentOption.values.byName(paymentString);
    } on ArgumentError {
      return null;
    }
  }
}
