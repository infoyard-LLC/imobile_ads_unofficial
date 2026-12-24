/// Platform view widget for showing i-mobile banner and inline ads.
library;

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Displays an i-mobile banner or inline advertisement for a [spotId].
///
/// Uses an Android platform view on Android and a UIKit platform view on iOS.
/// The surrounding layout must provide the space required by the ad format.
class MobileAdWidget extends StatefulWidget {
  /// Creates an ad view for the configured i-mobile [spotId].
  const MobileAdWidget({super.key, required this.spotId});

  /// The i-mobile advertising spot to display in this view.
  final String spotId;

  @override
  State<MobileAdWidget> createState() => _MobileAdWidgetState();
}

class _MobileAdWidgetState extends State<MobileAdWidget> {
  final String viewType = 'mobile-ad-network-view';

  @override
  Widget build(BuildContext context) {
    if (Platform.isAndroid) {
      return PlatformViewLink(
        viewType: viewType,
        surfaceFactory: (context, controller) {
          return AndroidViewSurface(
            controller: controller as AndroidViewController,
            hitTestBehavior: PlatformViewHitTestBehavior.opaque,
            gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
          );
        },
        onCreatePlatformView: (params) {
          return PlatformViewsService.initExpensiveAndroidView(
              id: params.id,
              viewType: viewType,
              layoutDirection: TextDirection.ltr,
              creationParams: {'spotId': widget.spotId},
              creationParamsCodec: const StandardMessageCodec(),
            )
            ..addOnPlatformViewCreatedListener(params.onPlatformViewCreated)
            ..create();
        },
      );
    } else if (Platform.isIOS) {
      return UiKitView(
        viewType: viewType,
        layoutDirection: TextDirection.ltr,
        creationParams: {'spotId': widget.spotId},
        creationParamsCodec: StandardMessageCodec(),
      );
    }
    return Text('サポートされていません');
  }
}
