import 'package:flutter/material.dart';
import 'package:snaprent/core/countries.dart';
import 'package:snaprent/l10n/app_localizations.dart';

String formatNumber(num price) {
  if (price >= 1000000000000) {
    return '${(price / 1000000000000).toStringAsFixed((price % 1000000000000 == 0) ? 0 : 2)}tril';
  } else if (price >= 1000000000) {
    return '${(price / 1000000000).toStringAsFixed((price % 1000000000 == 0) ? 0 : 2)}bil';
  } else if (price >= 1000000) {
    return '${(price / 1000000).toStringAsFixed((price % 1000000 == 0) ? 0 : 2)}mil';
  } else if (price >= 1000) {
    return '${(price / 1000).toStringAsFixed((price % 1000 == 0) ? 0 : 2)}k';
  } else {
    return price.toString();
  }
}

String shorten(String text, {int maxLength = 100}) {
  if (text.length <= maxLength) return text;
  return '${text.substring(0, maxLength)}...';
}

String formatCameroonPhone(String phone, BuildContext context) {
  String digits = phone.replaceAll(RegExp(r'\D'), '');

  if (digits.startsWith('237')) {
    digits = digits.substring(3);
  }

  if (digits.length != 9 || !digits.startsWith('6')) {
    return 'Invalid number';
  }

  String formatted =
      '+237${digits.substring(0, 3)}${digits.substring(3, 6)}${digits.substring(6, 9)}';

  return formatted;
}

DateTime parseExpiry(String expiresIn) {
  final now = DateTime.now();

  if (expiresIn.endsWith('m')) {
    final minutes = int.tryParse(expiresIn.replaceAll('m', '')) ?? 15;
    return now.add(Duration(minutes: minutes));
  } else if (expiresIn.endsWith('h')) {
    final hours = int.tryParse(expiresIn.replaceAll('h', '')) ?? 1;
    return now.add(Duration(hours: hours));
  } else if (expiresIn.endsWith('d')) {
    final days = int.tryParse(expiresIn.replaceAll('d', '')) ?? 7;
    return now.add(Duration(days: days));
  }

  return now.add(const Duration(minutes: 15));
}

String getCurrencySymbol(String countryName) {
  for (var country in countryCodes) {
    if (country['name'] == countryName) {
      return country['symbol'] ?? 'N/A';
    }
  }
  return 'N/A'; // Return a default value if not found
}

String getLocalizedPropertyType(AppLocalizations l10n, String key) {
  switch (key) {
    case 'apartment':
      return l10n.apartment;
    case 'house':
      return l10n.house;
    case 'studio':
      return l10n.studio;
    case 'office':
      return l10n.office;
    case 'shop':
      return l10n.shop;
    case 'land':
      return l10n.land;
    case 'duplex':
      return l10n.duplex;
    case 'villa':
      return l10n.villa;
    default:
      return key;
  }
}

String getLocalizedPaymentFrequency(AppLocalizations l10n, String key) {
  switch (key) {
    case 'quarterly':
      return l10n.quarterly;
    case 'monthly':
      return l10n.monthly;
    case 'yearly':
      return l10n.yearly;
    default:
      return key;
  }
}

String getLocalizedAmenityAccess(AppLocalizations l10n, String key) {
  switch (key) {
    case 'private':
      return l10n.private;
    case 'shared':
      return l10n.shared;
    default:
      return key;
  }
}

String getLocalizedStatus(AppLocalizations l10n, String key) {
  switch (key) {
    case 'active':
      return l10n.active;
    case 'inactive':
      return l10n.inactive;
    // case 'all':
    //   return l10n.all;
    default:
      return key;
  }
}

String formatDistance(double distanceInMeters) {
  if (distanceInMeters >= 800) {
    double distanceInKm = distanceInMeters / 1000;
    return "${distanceInKm.toStringAsFixed(1)} km";
  } else {
    return "${distanceInMeters.toStringAsFixed(0)} m";
  }
}
