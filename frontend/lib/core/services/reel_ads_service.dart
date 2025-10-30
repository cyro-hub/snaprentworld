import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'dart:io';

String get rewardedAdUnitId {
  if (kDebugMode) {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/5224354917';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/1712485313';
    }
  }
  return 'YOUR_PRODUCTION_REWARDED_AD_UNIT_ID';
}

class ReelAdService {
  final List<RewardedAd> _adQueue = [];
  bool _isLoading = false;

  bool get isAdReady => _adQueue.isNotEmpty;

  ReelAdService() {
    preloadAd();
  }

  void preloadAd() {
    if (_isLoading || _adQueue.isNotEmpty) return;

    _isLoading = true;

    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _adQueue.add(ad);
          _isLoading = false;
        },
        onAdFailedToLoad: (err) {
          _isLoading = false;
        },
      ),
    );
  }

  void showRewardedAd({
    required VoidCallback onUserRewarded,
    required VoidCallback onAdClosed,
  }) {
    if (_adQueue.isEmpty) {
      debugPrint('Ad queue empty. Calling onAdClosed immediately.');
      onAdClosed();
      preloadAd();
      return;
    }

    final ad = _adQueue.removeAt(0);

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (_) {
        onAdClosed();
        ad.dispose();
        preloadAd();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('Ad failed to show: $error');
        onAdClosed();
        ad.dispose();
        preloadAd();
      },
    );

    ad.show(
      onUserEarnedReward: (ad, reward) {
        debugPrint('User earned reward: ${reward.amount} ${reward.type}');
        onUserRewarded();
      },
    );
  }
}

final reelAdsProvider = Provider<ReelAdService>((ref) {
  final service = ReelAdService();

  ref.onDispose(() {
    for (final ad in service._adQueue) {
      ad.dispose();
    }
  });

  return service;
});
