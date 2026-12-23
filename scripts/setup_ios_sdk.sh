#!/usr/bin/env bash
# i-mobile iOS SDK をプラグインに配置し、SPM 用の module.modulemap を追加します。
# 使い方: ./scripts/setup_ios_sdk.sh /path/to/imobile_for_SP_app_iOS_SDK_x.x.x
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "Usage: $0 <path-to-imobile-iOS-SDK-directory>"
  exit 1
fi

SDK_DIR="$1"
SRC="$SDK_DIR/lib/ImobileSdkAds.xcframework"
if [ ! -d "$SRC" ]; then
  # zip 直下に xcframework がある形式にも対応
  SRC="$SDK_DIR/ImobileSdkAds.xcframework"
fi
if [ ! -d "$SRC" ]; then
  echo "ERROR: ImobileSdkAds.xcframework が見つかりません: $SDK_DIR"
  exit 1
fi

PLUGIN_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
if [ ! -f "$PLUGIN_ROOT/ios/flutter_imobile_bridge/Package.swift" ]; then
  echo "ERROR: Expected flutter_imobile_bridge Package.swift was not found." >&2
  exit 1
fi
DEST="$PLUGIN_ROOT/ios/flutter_imobile_bridge/Frameworks/ImobileSdkAds.xcframework"

echo "Copying $SRC -> $DEST"
rm -rf "$DEST"
cp -R "$SRC" "$DEST"

# SPM で `import ImobileSdkAds` を可能にするアンブレラヘッダと module.modulemap を各スライスに追加
# 注意: SDK のヘッダは Foundation/UIKit を自身で import していないため、
#       ヘッダ列挙方式ではなくアンブレラヘッダ方式でなければコンパイルできません。
for HEADERS in "$DEST"/*/Headers; do
  [ -d "$HEADERS" ] || continue
  for required in ImobileSdkAds.h ImobileSdkAdsAdParams.h ImobileSdkAdsNativeObject.h ImobileSdkAdsTableController.h; do
    if [ ! -f "$HEADERS/$required" ]; then
      echo "ERROR: SDK slice is missing $HEADERS/$required. SDK structure differs from tested template." >&2
      exit 1
    fi
  done
  cat > "$HEADERS/ImobileSdkAdsUmbrella.h" <<'UMBRELLA'
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "ImobileSdkAds.h"
#import "ImobileSdkAdsAdParams.h"
#import "ImobileSdkAdsNativeObject.h"
#import "ImobileSdkAdsTableController.h"
UMBRELLA
  cat > "$HEADERS/module.modulemap" <<'MODMAP'
module ImobileSdkAds {
    umbrella header "ImobileSdkAdsUmbrella.h"
    export *
}
MODMAP
  echo "Added umbrella header and module.modulemap to $HEADERS"
done

echo "Done. iOS SDK setup completed."
