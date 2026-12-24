/// Flutter API for integrating the native i-mobile advertising SDK.
///
/// Initialize the SDK, load and show interstitial ads, and listen for
/// [AdEvent] notifications. Banner ads are provided by `MobileAdWidget`.
library;

import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_imobile_bridge/ad_event.dart';

export 'package:flutter_imobile_bridge/ad_event.dart';
export 'package:flutter_imobile_bridge/mobile_ad_widget.dart';

// TODO: 現状の作り上複数広告を同時に出せない

/// Provides i-mobile SDK setup, interstitial ads, and lifecycle events.
///
/// Call [initialize] before loading or displaying ads. Subscribe to
/// [adEventStream] to observe the results of native SDK operations.
class MobileAdNetwork {
  static const MethodChannel _method = MethodChannel(
    'jp.infoyard.flutter_imobile_bridge/channel',
  );
  static const EventChannel _events = EventChannel(
    'jp.infoyard.flutter_imobile_bridge/events',
  );

  /// Initializes the native advertising SDK.
  ///
  /// [publisherId] and [mediaId] are assigned by i-mobile. Set [isTest] to
  /// `true` when testing with the i-mobile test configuration.
  /// Invoke this once before using ad loading or display APIs.
  static Future<void> initialize({
    required String publisherId,
    required String mediaId,
    bool isTest = false,
  }) async {
    await _method.invokeMethod('initialize', {
      'publisherId': publisherId,
      'mediaId': mediaId,
      'isTest': isTest,
    });
  }

  // イベント通知用のストリーム
  /// A broadcast stream of ad lifecycle events from the native SDK.
  ///
  /// Events are converted into [AdEvent] objects. The SDK may send
  /// `onAdReady`, `onAdShow`, `onAdClosed`, `onAdClick`, or `onFailed`.
  static Stream<AdEvent> get adEventStream {
    return _events.receiveBroadcastStream().map(
      (dynamic event) => AdEvent.fromMap(event as Map<dynamic, dynamic>),
    );
  }

  /// Requests an interstitial ad for the given i-mobile [spotId].
  ///
  /// Wait for an `onAdReady` event for the same spot before displaying it.
  static Future<void> loadInterstitialAd(String spotId) =>
      _method.invokeMethod('loadInterstitialAd', {"spotId": spotId});

  /// Requests display of the previously loaded interstitial for [spotId].
  ///
  /// Calling this before the ad is ready may result in an `onFailed` event.
  static Future<void> showInterstitialAd(String spotId) =>
      _method.invokeMethod('showInterstitialAd', {"spotId": spotId});
}
