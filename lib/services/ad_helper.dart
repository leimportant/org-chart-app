import 'package:flutter/foundation.dart';
import '../config/env.dart';

class AdHelper {
  static bool get isSupported => !kIsWeb;

  static String get bannerAdUnitId {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return Env.get('ADMOB_BANNER_ANDROID', 'ca-app-pub-3940256099942544/6300978111');
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      return Env.get('ADMOB_BANNER_IOS', 'ca-app-pub-3940256099942544/2934735716');
    }
    return '';
  }

  static String get interstitialAdUnitId {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return Env.get('ADMOB_INTERSTITIAL_ANDROID', 'ca-app-pub-3940256099942544/1033173712');
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      return Env.get('ADMOB_INTERSTITIAL_IOS', 'ca-app-pub-3940256099942544/4411468910');
    }
    return '';
  }
}
