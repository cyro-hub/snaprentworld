import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

BannerAd createBannerAd() {
  final ad = BannerAd(
    size: AdSize.mediumRectangle,
    adUnitId: kDebugMode
        ? (Platform.isAndroid
              ? 'ca-app-pub-3940256099942544/6300978111'
              : 'ca-app-pub-3940256099942544/2934735716')
        : 'YOUR_PRODUCTION_BANNER_AD_UNIT_ID',
    request: const AdRequest(),
    listener: BannerAdListener(onAdFailedToLoad: (ad, error) => ad.dispose()),
  );

  ad.load();
  return ad;
}
