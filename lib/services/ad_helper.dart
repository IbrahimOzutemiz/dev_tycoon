import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdHelper {
  // Google'ın sağladığı TEST ID'leri.
  // Yayınlarken bunları kendi AdMob ID'lerinle değiştirmelisin.
  static String get rewardedAdUnitId {
    if (Platform.isAndroid) return 'ca-app-pub-3940256099942544/5224354917';
    return 'ca-app-pub-3940256099942544/1712485313';
  }

  static String get interstitialAdUnitId {
    if (Platform.isAndroid) return 'ca-app-pub-3940256099942544/1033173712';
    return 'ca-app-pub-3940256099942544/4411468910';
  }

  InterstitialAd? _interstitialAd;

  // "Reklamları Kaldır" satın alındıysa bu true olacak
  bool isNoAdsPurchased = false;

  // --- INTERSTITIAL (Geçiş Reklamı) ---
  void loadInterstitial() {
    if (isNoAdsPurchased) return;

    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _interstitialAd!.fullScreenContentCallback =
              FullScreenContentCallback(
                onAdDismissedFullScreenContent: (ad) {
                  ad.dispose();
                  loadInterstitial(); // Kapatılınca yenisini yükle
                },
                onAdFailedToShowFullScreenContent: (ad, err) {
                  ad.dispose();
                  loadInterstitial();
                },
              );
        },
        onAdFailedToLoad: (error) {
          debugPrint('Interstitial failed to load: $error');
          _interstitialAd = null;
        },
      ),
    );
  }

  void showInterstitial() {
    if (isNoAdsPurchased) return;

    if (_interstitialAd != null) {
      _interstitialAd!.show();
      _interstitialAd = null; // Gösterdikten sonra null yap
    } else {
      loadInterstitial(); // Hazırda yoksa yüklemeyi dene
    }
  }

  // --- REWARDED (Ödüllü Reklam) ---
  void showRewardedAd({
    required Function onRewardEarned,
    required Function onError,
  }) {
    // Eğer "Reklamları Kaldır" paketi varsa, reklam gösterme, direkt ödülü ver
    if (isNoAdsPurchased) {
      onRewardEarned();
      return;
    }

    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          ad.show(
            onUserEarnedReward: (adWithoutView, reward) {
              onRewardEarned();
            },
          );
        },
        onAdFailedToLoad: (error) {
          debugPrint('Rewarded failed to load: $error');
          onError();
        },
      ),
    );
  }
}
