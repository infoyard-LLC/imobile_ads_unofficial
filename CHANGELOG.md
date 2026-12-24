## 0.0.5

- Updates the minimum supported SDK version to Flutter 3.44/Dart 3.12.
- Migrates to built-in Kotlin.
- Removes direct application of KGP from the Android plugin and example; retains legacy-mode support through Flutter.
- Updates the Android example to AGP 9.1.1, Gradle 9.3.1, and built-in Kotlin.
- Documents Android toolchain requirements and compatibility modes in English and Japanese.
- No changes to public Dart APIs, iOS integrations, or proprietary SDK distribution policy.

## 0.0.4

- Added dartdoc comments for all public Dart APIs and libraries.
- Enabled the `public_member_api_docs` lint rule to prevent regressions.
- Documentation-only release; no API, runtime, or native SDK behavior changes.

## 0.0.3

- Added a Swift Package Manager manifest and local vendor SDK setup helper for iOS.
- Retained CocoaPods integration using shared Swift sources and the privacy manifest.
- Updated documentation and minimum Flutter/Dart SDK constraints for FlutterFramework.
- Kept proprietary i-mobile SDK binaries excluded from Git and pub.dev packages.
- Requires macOS/Xcode integration testing before release.

## 0.0.2

- Renamed the package to `flutter_imobile_bridge` for publication under a new pub.dev package name.
- Removed bundled proprietary i-mobile SDK binaries.
- Native i-mobile SDKs are now supplied by the consuming application.
- Added Android and iOS native SDK placement instructions.
- Added `.gitignore` and `.pubignore` safeguards.
- Added publication safety checks to prevent accidental SDK redistribution.

## 0.0.1

* Initial plugin release.
* Supports i-mobile SDK initialization, interstitial ads, banner / inline ads, and ad lifecycle events.
* The proprietary Android and iOS SDK binaries are not distributed with this package.
* Added app-side native SDK placement instructions for Android and iOS.
* Added `.pubignore`, `.gitignore`, a publication safety check, and GitHub Actions validation to prevent accidental SDK redistribution.
