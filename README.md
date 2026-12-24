# flutter_imobile_bridge

> **Note:** This is an unofficial package. It is not affiliated with, endorsed by, or supported by i-mobile Co., Ltd.

An unofficial Flutter plugin for i-mobile ads on Android and iOS.

- SDK initialization
- Interstitial ad loading and display
- Banner / inline ads through a Flutter widget
- Ad lifecycle events

## Important: native SDK binaries are not bundled

`flutter_imobile_bridge` does not redistribute the proprietary i-mobile native SDK. Each user must obtain the SDK directly from i-mobile, review the applicable terms, and install it in the consuming app.

Never commit or publish these files in this plugin repository or its pub.dev archive:

- `imobileSdkAds.jar`
- `ImobileSdkAds.xcframework`
- i-mobile SDK ZIP files, samples, or other vendor archives

## Requirements and compatibility (v0.0.5)

- **Flutter:** `>=3.44.0`
- **Dart:** `^3.12.0` (Dart 3.12 or later, but below 4.0)
- **Android:** minSdk 24, JDK 17 or later, Java and Kotlin JVM target 17
- **iOS:** iOS 15.0+, Swift Package Manager or CocoaPods (unchanged)
- **Native SDKs:** obtain the i-mobile Android/iOS SDKs separately; proprietary SDK binaries are not included

### Android Kotlin compatibility

The example also uses `android.newDsl=false` to retain compatibility with the legacy AGP DSL. This setting is independent of `android.builtInKotlin=true`.

| Consuming app | Flutter | Android build requirements |
| --- | --- | --- |
| `android.builtInKotlin=false` (legacy compatibility) | 3.44+ | Use an AGP/Gradle/KGP combination supported by the app's Flutter version; Flutter manages the legacy KGP integration. |
| `android.builtInKotlin=true` (built-in Kotlin) | 3.47+ | AGP 9+ and a matching Gradle version. The app and other plugins must also support built-in Kotlin. |

This plugin no longer applies `kotlin-android` or pins a Kotlin Gradle Plugin version. The **consuming Flutter app** determines its AGP, Gradle and (when necessary) KGP versions. Setting `android.builtInKotlin=true` in the plugin itself is not required: configure it in your **app's** `android/gradle.properties`.

For Flutter 3.50 specifically, the minimum Android build toolchain is **AGP 9.1.1, Gradle 9.3.1 and JDK 17**. If legacy KGP is applied, Flutter 3.50 requires KGP 2.4.10 or later. AGP 10 is not supported by Flutter 3.50. The plugin's example app uses AGP 9.1.1 / Gradle 9.3.1 and `android.builtInKotlin=true`, so its built-in Kotlin configuration requires Flutter 3.47+; Flutter 3.50 is the primary validation target. The **plugin** minimum remains Flutter 3.44.

Upgrading from v0.0.4: Flutter 3.41–3.43 are no longer supported by v0.0.5. There are no changes to the Dart API, Android ad functionality, iOS SwiftPM or CocoaPods support. See the [Flutter plugin migration guide](https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin/for-plugin-authors) and [Flutter 3.50 Android toolchain requirements](https://docs.flutter.dev/release/breaking-changes/android-build-tool-minimum-versions).

Web, macOS, Windows, and Linux are not supported.

## Installation

```yaml
dependencies:
  flutter_imobile_bridge: ^0.0.5
```

```bash
flutter pub get
```

## Native SDK setup

### Android

1. Obtain the official Android SDK directly from i-mobile.
2. Copy `imobileSdkAds.jar` into the consuming Flutter app, not into this plugin:

```text
<Flutter app>/android/app/libs/imobileSdkAds.jar
```

Create the directory when necessary:

```bash
mkdir -p android/app/libs
cp /path/to/imobileSdkAds.jar android/app/libs/imobileSdkAds.jar
```

The plugin detects that path automatically. An absolute path can also be supplied with the Gradle property `imobileSdkJar` or the `IMOBILE_ANDROID_SDK_JAR` environment variable.

```bash
export IMOBILE_ANDROID_SDK_JAR=/absolute/path/imobileSdkAds.jar
flutter build apk --debug
```

If the SDK terms prohibit committing the binary, add `android/app/libs/imobileSdkAds.jar` to the app repository's `.gitignore` and distribute it through an approved internal channel.

### iOS

The consuming app must provide a local CocoaPod named `ImobileSdkAds`.

1. Obtain the official iOS SDK directly from i-mobile.
2. Copy the framework to:

```text
<Flutter app>/ios/Frameworks/ImobileSdkAds.xcframework
```

3. Copy this package's `tool/ImobileSdkAds.podspec` to:

```text
<Flutter app>/ios/ImobileSdkAds.podspec
```

To create it manually, save the following content. Adjust `s.version` to match the SDK release you installed when appropriate.

```ruby
Pod::Spec.new do |s|
  s.name = 'ImobileSdkAds'
  s.version = '2.3.4'
  s.summary = 'Local wrapper for the official i-mobile iOS SDK.'
  s.description = 'References an SDK obtained directly by the app developer.'
  s.homepage = 'https://sppartner.i-mobile.co.jp/sdk_download.aspx'
  s.license = { :type => 'Proprietary' }
  s.author = { 'i-mobile Co., Ltd.' => 'https://www.i-mobile.co.jp/' }
  s.source = { :path => '.' }
  s.platform = :ios, '15.0'
  s.static_framework = true
  s.vendored_frameworks = 'Frameworks/ImobileSdkAds.xcframework'
  s.frameworks = 'AdSupport', 'SystemConfiguration', 'CoreLocation', 'WebKit', 'StoreKit'
  s.weak_frameworks = 'UIKit', 'Foundation'
  s.pod_target_xcconfig = {
    'CLANG_ALLOW_NON_MODULAR_INCLUDES_IN_FRAMEWORK_MODULES' => 'YES'
  }
  s.user_target_xcconfig = {
    'CLANG_ALLOW_NON_MODULAR_INCLUDES_IN_FRAMEWORK_MODULES' => 'YES'
  }
end
```

4. Add the local pod inside the `Runner` target in the app's `ios/Podfile`:

```ruby
target 'Runner' do
  pod 'ImobileSdkAds', :path => '.'

  flutter_install_all_ios_pods File.dirname(File.realpath(__FILE__))
end
```

5. Reinstall Pods:

```bash
cd ios
rm -rf Pods Podfile.lock
pod install
cd ..
```

If the SDK terms prohibit committing the binary, add `ios/Frameworks/ImobileSdkAds.xcframework/` to the app repository's `.gitignore`.

### iOS with Swift Package Manager (Flutter 3.44+)

The plugin supports Swift Package Manager and CocoaPods. **The proprietary i-mobile SDK
is not distributed.** SwiftPM requires the app developer to install the vendor-provided
`ImobileSdkAds.xcframework` before the Xcode/Flutter iOS build resolves the package.

1. Enable SwiftPM in the Flutter environment: `flutter config --enable-swift-package-manager`.
2. Obtain the official i-mobile iOS SDK directly from i-mobile and review its terms.
3. Run the script included in **this plugin** (the resolved plugin directory, e.g. in the pub cache):

```bash
bash /path/to/flutter_imobile_bridge/scripts/setup_ios_sdk.sh /path/to/imobile_for_SP_app_iOS_SDK_x.x.x
```

This copies the vendor binary into the local plugin directory at
`ios/flutter_imobile_bridge/Frameworks/ImobileSdkAds.xcframework` and adds an umbrella
header and `module.modulemap` in each framework slice. The SDK archive is never added to
this repository or distributed through pub.dev. The destination plugin directory must be
writable. If the pub cache is refreshed, the setup step may need to be repeated.

4. Run `flutter pub get`, then build/run the consuming iOS app with Xcode or `flutter run`.
5. For apps such as **hibireco**, an app-owned `tool/setup_imobile_ios_sdk.sh` may automate
   step 3 by locating the installed plugin and calling its `scripts/setup_ios_sdk.sh`.
   That app-owned script is not provided here.

**Important:** SPM cannot resolve the local binary target while the xcframework is
absent. This is intentional; run SDK setup *before* the first SPM-enabled iOS build.
For CocoaPods, continue to follow the local `ImobileSdkAds` Podfile instructions above.
Before contributing or publishing a new plugin version, remove the locally installed
xcframework, then run `bash tool/check_publish_contents.sh` and `dart pub publish --dry-run`.

## Initialize

Valid `publisherId`, `mediaId`, and `spotId` values issued by i-mobile are required.

```dart
import 'package:flutter/material.dart';
import 'package:flutter_imobile_bridge/flutter_imobile_bridge.dart';

const publisherId = 'publisherId';
const mediaId = 'mediaId';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await MobileAdNetwork.initialize(
    publisherId: publisherId,
    mediaId: mediaId,
    isTest: true,
  );

  runApp(const MyApp());
}
```

## Interstitial ads

```dart
await MobileAdNetwork.loadInterstitialAd('interstitialSpotId');
await MobileAdNetwork.showInterstitialAd('interstitialSpotId');
```

## Banner / inline ads

```dart
const MobileAdWidget(spotId: 'bannerSpotId')
```

## Events

```dart
MobileAdNetwork.adEventStream.listen((AdEvent event) {
  debugPrint('event=${event.name}, spotId=${event.spotId}');
});
```

Emitted event names:

- `onAdReady`
- `onAdShow`
- `onAdClosed`
- `onAdClick`
- `onFailed`

## Publication safety check

Maintainers must run this before publishing:

```bash
bash tool/check_publish_contents.sh
```

It checks the working tree, Git index, and the file list produced by `flutter pub publish --dry-run`.

## License

The plugin source is released under the MIT License. The native i-mobile SDK is governed by separate terms supplied by i-mobile.
