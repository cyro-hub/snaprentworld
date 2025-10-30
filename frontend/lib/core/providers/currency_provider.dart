import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snaprent/core/models/currency_state.dart';
import 'package:snaprent/core/services/api_service.dart';

final currencyRatesProvider = FutureProvider<List<CurrencyRate>>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  final apiService = ref.read(apiServiceProvider);

  const String lastFetchKey = 'currency_last_fetch_timestamp';
  const String cachedDataKey = 'currency_cached_data';

  final lastFetchString = prefs.getString(lastFetchKey);

  if (lastFetchString != null) {
    final lastFetchDate = DateTime.parse(lastFetchString);
    final now = DateTime.now();

    if (now.difference(lastFetchDate).inHours < 24) {
      final cachedDataString = prefs.getString(cachedDataKey);
      if (cachedDataString != null) {
        final List<dynamic> jsonList = jsonDecode(cachedDataString);
        return jsonList.map((json) => CurrencyRate.fromJson(json)).toList();
      }
    }
  }

  try {
    final response = await apiService.get('exchange_rates');

    if (response["success"]) {
      final exchangeRates = ExchangeRatesResponse.fromJson(response);

      final List<Map<String, dynamic>> dataToCache = exchangeRates.data
          .map((e) => e.toJson())
          .toList();
      await prefs.setString(cachedDataKey, jsonEncode(dataToCache));
      await prefs.setString(lastFetchKey, DateTime.now().toIso8601String());

      return exchangeRates.data;
    } else {
      throw Exception('Failed to load currency rates from API');
    }
  } catch (e) {
    final cachedDataString = prefs.getString(cachedDataKey);
    if (cachedDataString != null) {
      final List<dynamic> jsonList = jsonDecode(cachedDataString);
      return jsonList.map((json) => CurrencyRate.fromJson(json)).toList();
    }
    throw Exception(
      'Failed to load currency rates from both API and cache: $e',
    );
  }
});
