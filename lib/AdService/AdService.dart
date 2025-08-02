import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter/material.dart';
import '../appConstants.dart';

class AdHelper {
  final Function()? onAdLoaded;
  final Map<int, BannerAd?> _bannerAds = {};
  final Map<int, bool> isBannerAdLoaded = {}..addAll({1: false, 2: false, 3: false, 4: false, 5: false, 6: false});
  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdLoaded = false;

  AdHelper({this.onAdLoaded});

  /// Generic method to load banner ads
  void loadBannerAd(int index, String adUnitId, AdSize size) {
    print("16 , AdService.dart , --------------------------");
    _bannerAds[index] = BannerAd(
      adUnitId: adUnitId,
      size: size,
      request: AdRequest(
        keywords: ['fashion', 'clothing', 'mobile', 'electronics', 'beauty', 'makeup', 'skincare', 'cosmetics'],
      ),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          isBannerAdLoaded[index] = true;
          onAdLoaded?.call();
          print("26 , AdService.dart, index : ${index}");
        },
        onAdFailedToLoad: (ad, error) {
          print('Banner Ad $index failed to load: $error');
          ad.dispose();
        },
      ),
    )..load();
  }

  /// Load different sizes of banner ads
  void loadAllBannerAds() {
    loadBannerAd(1, AppConstants.BannerUnitId1, AdSize.banner);
    loadBannerAd(2, AppConstants.BannerUnitId2, AdSize.largeBanner);
    loadBannerAd(3, AppConstants.BannerUnitId3, AdSize.mediumRectangle);
    loadBannerAd(4, AppConstants.BannerUnitId1, AdSize.fullBanner);
    loadBannerAd(5, AppConstants.BannerUnitId1, AdSize.leaderboard);
  }

  /// Get banner ad widget
  Widget getBannerAdWidget(int index) {
    final ad = _bannerAds[index];
    if (isBannerAdLoaded[index] == true && ad != null) {
      return Container(
        alignment: Alignment.center,
        width: ad.size.width.toDouble(),
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      );
    }
    return SizedBox.shrink(); // Safe fallback
  }

  /// Load Interstitial Ad
  void loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: AppConstants.InterstitialUnitId,
      request: AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialAdLoaded = true;
          onAdLoaded?.call();
        },
        onAdFailedToLoad: (error) {
          print('Interstitial Ad failed to load: $error');
          _isInterstitialAdLoaded = false;
        },
      ),
    );
  }

  /// Show Interstitial Ad
  void showInterstitialAd() {
    if (_isInterstitialAdLoaded && _interstitialAd != null) {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          print("Interstitial Ad Dismissed");
          ad.dispose();
          _isInterstitialAdLoaded = false; // Reset flag
          loadInterstitialAd(); // Reload for next use
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          print("Interstitial Ad Failed to Show: $error");
          ad.dispose();
        },
      );
      _interstitialAd!.show();
    } else {
      print("Interstitial Ad is not ready yet.");
    }
  }

  /// Dispose Ads
  void dispose() {
    _bannerAds.values.forEach((ad) => ad?.dispose());
    _interstitialAd?.dispose();
  }
}