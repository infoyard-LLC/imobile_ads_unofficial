# i-mobile iOS SDK の配置

ライセンス上の理由により、i-mobile iOS SDK (ImobileSdkAds.xcframework) は
このリポジトリに含まれていません。

https://sppartner.i-mobile.co.jp/sdk_download.aspx から SDK をダウンロードし、
以下のように配置してください:

```
ios/flutter_imobile_bridge/Frameworks/
└── ImobileSdkAds.xcframework/
    ├── Info.plist
    ├── ios-arm64/
    └── ios-arm64_x86_64-simulator/
```

配置後、Swift Package Manager でビルドする場合は各スライスの Headers に
module.modulemap の追加が必要です。リポジトリ直下で以下を実行すると
配置とモジュールマップ追加を自動で行えます:

```sh
./scripts/setup_ios_sdk.sh /path/to/imobile_for_SP_app_iOS_SDK_x.x.x
```

Do not commit or publish the xcframework. Its presence is required only when
building with Swift Package Manager and must be removed before publication.
