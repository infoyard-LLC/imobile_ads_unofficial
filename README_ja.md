# flutter_imobile_bridge

> **注意:** 本パッケージは非公式です。株式会社アイモバイル（i-mobile Co., Ltd.）とは関係なく、同社による保証・承認・サポートもありません。

Flutter から i-mobile 広告を利用するための非公式プラグインです。

- SDK 初期化
- インタースティシャル広告の読み込み・表示
- バナー／インライン広告の Flutter Widget 表示
- 広告イベントの購読

## 重要: ネイティブ SDK は同梱されていません

`flutter_imobile_bridge` は i-mobile のネイティブ SDK を再配布しません。利用者自身が i-mobile の公式配布元から SDK を取得し、利用条件を確認したうえでアプリ側へ配置してください。

プラグインの GitHub リポジトリや pub.dev パッケージへ、次のファイルをコミット・同梱しないでください。

- `imobileSdkAds.jar`
- `ImobileSdkAds.xcframework`
- i-mobile SDK の ZIP、サンプル一式、その他の配布アーカイブ

## v0.0.5 の必要環境と互換性

- **Flutter:** `>=3.44.0`
- **Dart:** `^3.12.0`（Dart 3.12以上、4.0未満）
- **Android:** `minSdk 24`、JDK 17以上、Java/KotlinのJVMターゲット17
- **iOS:** iOS 15.0以上、Swift Package ManagerまたはCocoaPods（従来どおり）
- **ネイティブSDK:** i-mobile公式Android/iOS SDKは利用者が別途取得・配置（本パッケージには同梱しません）

### AndroidのBuilt-in Kotlin互換性

Exampleでは従来のAGP DSLとの互換性を維持するため、`android.newDsl=false` も設定しています。この設定は `android.builtInKotlin=true` とは独立しています。

| アプリ側の設定 | Flutter | Androidビルド要件 |
| --- | --- | --- |
| `android.builtInKotlin=false`（従来互換モード） | 3.44以降 | アプリのFlutterバージョンと互換性のあるAGP/Gradle/KGPの組み合わせ。従来方式のKGP適用はFlutter側で管理します。 |
| `android.builtInKotlin=true`（Built-in Kotlin） | 3.47以降 | AGP 9以上と対応するGradle。アプリと他のプラグインもBuilt-in Kotlinに対応している必要があります。 |

本プラグインは `kotlin-android` を自ら適用せず、KGPのバージョンも固定しません。AGP・Gradle・（必要な場合の）KGPバージョンは、**利用するFlutterアプリ側**が決定します。`android.builtInKotlin=true` は、プラグイン内部ではなく**アプリの** `android/gradle.properties` に設定してください。

**Flutter 3.50の場合**は、Androidビルド環境として **AGP 9.1.1以上、Gradle 9.3.1以上、JDK 17以上** が必要です。従来KGPを使用する場合はKGP 2.4.10以上が必要です。Flutter 3.50はAGP 10に未対応です。サンプルアプリはAGP 9.1.1 / Gradle 9.3.1 / `android.builtInKotlin=true` を使用するため、そのBuilt-in Kotlin構成でのビルドにはFlutter 3.47以降が必要であり、Flutter 3.50を主な検証対象とします。一方、**プラグイン自体の最低要件はFlutter 3.44**です。

v0.0.4からの変更点：Flutter 3.41～3.43はv0.0.5のサポート対象外です。Dart API、Androidの広告機能、iOS SwiftPM/CocoaPods対応は変更しません。参考：[Flutter公式：プラグイン向け移行ガイド](https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin/for-plugin-authors)、[Flutter 3.50のAndroidツール要件](https://docs.flutter.dev/release/breaking-changes/android-build-tool-minimum-versions)。

Web、macOS、Windows、Linux には対応していません。

## インストール

```yaml
dependencies:
  flutter_imobile_bridge: ^0.0.5
```

```bash
flutter pub get
```

## ネイティブ SDK の配置

### Android

1. i-mobile の公式配布元から Android SDK を取得します。
2. SDK に含まれる `imobileSdkAds.jar` を、**このプラグイン内ではなく、利用する Flutter アプリ側**の次の場所へコピーします。

```text
<Flutterアプリ>/android/app/libs/imobileSdkAds.jar
```

`libs` フォルダがなければ作成してください。

```bash
mkdir -p android/app/libs
cp /path/to/imobileSdkAds.jar android/app/libs/imobileSdkAds.jar
```

通常は上記の場所を自動検出します。別の場所を使う場合は、Gradle プロパティまたは環境変数で絶対パスを指定できます。

環境変数で指定する場合:

```bash
export IMOBILE_ANDROID_SDK_JAR=/absolute/path/imobileSdkAds.jar
flutter build apk --debug
```

Gradle プロパティを使う場合は、ユーザー単位の `~/.gradle/gradle.properties` などへ次を設定します。

```properties
imobileSdkJar=/absolute/path/imobileSdkAds.jar
```

> SDK の利用条件上、リポジトリへの格納が認められていない場合は、アプリ側の `.gitignore` に `android/app/libs/imobileSdkAds.jar` を追加し、社内の許可された保管先から各開発環境へ配布してください。

### iOS

iOS では、アプリ側にローカル CocoaPod `ImobileSdkAds` を用意します。

1. i-mobile の公式配布元から iOS SDK を取得します。
2. `ImobileSdkAds.xcframework` を次の場所へコピーします。

```text
<Flutterアプリ>/ios/Frameworks/ImobileSdkAds.xcframework
```

3. このパッケージに含まれる `tool/ImobileSdkAds.podspec` を、Flutter アプリの `ios` 直下へコピーします。

```text
<Flutterアプリ>/ios/ImobileSdkAds.podspec
```

手作業で作成する場合は、次の内容を保存してください。`s.version` は利用する SDK のバージョンに合わせて変更できます。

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

4. Flutter アプリの `ios/Podfile` の `target 'Runner' do` 内へ、次の行を追加します。

```ruby
target 'Runner' do
  pod 'ImobileSdkAds', :path => '.'

  flutter_install_all_ios_pods File.dirname(File.realpath(__FILE__))
end
```

5. Pods を再作成します。

```bash
cd ios
rm -rf Pods Podfile.lock
pod install
cd ..
```

> SDK の利用条件上、リポジトリへの格納が認められていない場合は、アプリ側の `.gitignore` に `ios/Frameworks/ImobileSdkAds.xcframework/` を追加してください。

### iOS — Swift Package Manager（Flutter 3.44以降）

本プラグインは SwiftPM と CocoaPods の両方の構成を用意しています。
**i-mobile のネイティブSDKは本プラグインに同梱・再配布しません。**

1. Flutterで `flutter config --enable-swift-package-manager` を実行します。
2. i-mobile公式からiOS SDKを取得し、ライセンス条件を確認します。
3. 導入アプリが参照する本プラグイン（pub cache 等）内のスクリプトを実行します。

```bash
bash /path/to/flutter_imobile_bridge/scripts/setup_ios_sdk.sh /path/to/imobile_for_SP_app_iOS_SDK_x.x.x
```

これによりSDKを `ios/flutter_imobile_bridge/Frameworks/ImobileSdkAds.xcframework`
に配置し、各スライスにアンブレラヘッダと `module.modulemap` を追加します。
プラグインの配置先に書き込み権限が必要です。pub cache の更新後は再配置が必要になる場合があります。

4. `flutter pub get` を実行し、Xcode または `flutter run` でアプリをビルドします。
5. hibireco 等で既存の `tool/setup_imobile_ios_sdk.sh` を利用する場合、アプリ側から本スクリプトを呼び出せます。
   そのアプリ側のスクリプトは本パッケージには含みません。

**重要:** xcframeworkが無い状態ではSwiftPMのローカルbinaryTargetを解決できません。
SwiftPMがiOS依存を解決する前にSDKを配置してください。
従来のCocoaPods方式は上記Podfileの手順を引き続き使用します。
公開前には配置済みのxcframeworkを削除したうえで、
`bash tool/check_publish_contents.sh` と `dart pub publish --dry-run` を実施します。

## ID の設定と初期化

利用には i-mobile から発行された `publisherId`、`mediaId`、`spotId` が必要です。

```dart
import 'package:flutter/material.dart';
import 'package:flutter_imobile_bridge/flutter_imobile_bridge.dart';

const publisherId = 'publisherId';
const mediaId = 'mediaId';
const interstitialSpotId = 'interstitialSpotId';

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

## インタースティシャル広告

```dart
await MobileAdNetwork.loadInterstitialAd(interstitialSpotId);
await MobileAdNetwork.showInterstitialAd(interstitialSpotId);
```

## バナー／インライン広告

```dart
const MobileAdWidget(
  spotId: 'bannerSpotId',
)
```

## イベント購読

```dart
MobileAdNetwork.adEventStream.listen((AdEvent event) {
  debugPrint('event=${event.name}, spotId=${event.spotId}');
});
```

通知されるイベント名:

- `onAdReady`
- `onAdShow`
- `onAdClosed`
- `onAdClick`
- `onFailed`

## 公開前の安全確認

メンテナーは公開前に必ず次を実行してください。

```bash
bash tool/check_publish_contents.sh
```

この処理は、作業ツリー、Git 管理対象、および `flutter pub publish --dry-run` の公開予定一覧を検査し、i-mobile SDK バイナリが見つかった場合に失敗します。

## ライセンス

プラグイン本体は MIT License です。i-mobile のネイティブ SDK には、プラグインとは別の利用条件が適用されます。
