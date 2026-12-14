#!/bin/bash
# Builds GMTapTap.xcframework and the demo app for the iOS SIMULATOR: proves that the extension and TapSDK link in a game.
#     bash tools/mac/tt_ios_app.sh [work folder]
# No signing and no device. The Mac has no CocoaPods, so instead of the pods the app links TapTap's static frameworks from
# third_party/tapsdk_ios (tools/mac/fetch_tapsdk_ios.sh) by hand, the same ones the pods in GMTapTap.yy bring.
# It does not run the app: the iOS 27 simulator refuses GameMaker 2024.14 games ("UIScene life cycle is required").
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="${1:-/tmp/gmtaptap_ios_app}"
export PATH="$HOME/tools/bin:$PATH"
RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
IGOR="$RT/bin/igor/osx/arm64/Igor"
UF=$(dirname "$(ls -t "$HOME/Library/Application Support/GameMakerStudio2"/*/licence.plist | head -1)")
OUT="$WORK/out"
rm -rf "$WORK"; mkdir -p "$WORK/proj" "$OUT"
EXT="$ROOT/source/GMTapTap_gml/extensions/GMTapTap"
SDK="$EXT/source/third_party/tapsdk_ios"
[ -d "$SDK/TapTapCoreSDK.xcframework" ] || { echo "no TapSDK in $SDK: run tools/mac/fetch_tapsdk_ios.sh"; exit 1; }

echo "== xcframework"
(cd "$EXT/source" && cmake --preset ios-xcframework-release > "$OUT/cmake.log" 2>&1 \
    && cmake --build out/build/ios-xcframework-release --config Release --target package_ios_xcframework >> "$OUT/cmake.log" 2>&1) \
    || { echo "XCFRAMEWORK BUILD FAILED"; grep -E "error:" "$OUT/cmake.log" | sort -u | head -20; exit 1; }
grep -E "warning: " "$OUT/cmake.log" | grep -v "has no symbols\|tapsdk_ios/" | sort -u | head -10

echo "== igor ($(basename "$RT"))"
# build a copy of the project, never the repo folder (Igor writes beside it)
tar -C "$ROOT/source/GMTapTap_gml" --exclude=extensions/GMTapTap/source -cf - . | tar -xf - -C "$WORK/proj"
(cd "$WORK" && "$IGOR" -j=4 "--project=$WORK/proj/GMTapTap.yyp" --config=Autotest "--rp=$RT" "--uf=$UF" \
    "--cache=$WORK/cache" "--temp=$WORK/temp" "--of=$WORK/bin/game.ios" "--tf=$WORK/bin/GMTapTap.ipa" -r=VM -- ios Package \
    > "$OUT/igor.log" 2>&1)
XP="$WORK/bin/GMTapTap"
[ -d "$XP/GMTapTap.xcodeproj" ] || { echo "IGOR MADE NO XCODE PROJECT"; grep -iE "error" "$OUT/igor.log" | head -20; exit 1; }
echo "-- Podfile"; cat "$XP/Podfile" 2>/dev/null
# Igor leaves Fw/ empty when it runs on the Mac itself (the IDE unzips the framework when it builds remotely)
unzip -q -o "$EXT/iOSSourceFromMac/GMTapTap.zip" -d "$XP/Fw"
rm -f "$XP/Podfile"

echo "== xcodebuild (simulator, no signing, TapSDK linked by hand)"
# the set that the pods TapTapSDK/{Core,Login,Compliance,Achievement,Leaderboard,CloudSave,Moment} pull in (4.11.3 podspec)
PATHS=""; LIBS=""
for f in TapTapBasicToolsSDK THEMISLite TapTapNetworkSDK TapTapGidSDK tapsdkcorecpp TapTapSDKBridgeCore TapTapCoreSDK TapTapLoginSDK \
         TapTapComplianceSDK TapTapAchievementSDK TapTapProfileSDK TapTapKingfisher TapTapLeaderboardSDK TapTapCloudSaveSDK cloudsave_sdk TapTapMomentSDK; do
    PATHS="$PATHS $SDK/$f.xcframework/ios-arm64_x86_64-simulator"; LIBS="$LIBS -framework $f"
done
(cd "$XP" && xcodebuild -project GMTapTap.xcodeproj -scheme GMTapTap -configuration Release -sdk iphonesimulator \
    -destination "generic/platform=iOS Simulator" -derivedDataPath "$WORK/dd" CODE_SIGNING_ALLOWED=NO ARCHS=arm64 \
    IPHONEOS_DEPLOYMENT_TARGET=15.0 "FRAMEWORK_SEARCH_PATHS=\$(inherited)$PATHS" \
    "LIBRARY_SEARCH_PATHS=\$(inherited) \$(TOOLCHAIN_DIR)/usr/lib/swift/\$(PLATFORM_NAME) \$(SDKROOT)/usr/lib/swift" \
    "OTHER_LDFLAGS=\$(inherited) -ObjC$LIBS -lc++ -lz -framework CoreTelephony -framework SystemConfiguration -framework AdSupport -framework GameController -framework WebKit" \
    build > "$OUT/xcodebuild.log" 2>&1)
APP="$WORK/dd/Build/Products/Release-iphonesimulator/GMTapTap.app"
if ! grep -q "BUILD SUCCEEDED" "$OUT/xcodebuild.log"; then
    echo "XCODEBUILD FAILED"; grep -E "error:|Undefined symbols|referenced from|\", |duplicate symbol" "$OUT/xcodebuild.log" | sort -u | cut -c1-300 | head -40; exit 1
fi
echo "build ok: $APP ($(du -sh "$APP" | cut -f1))"
nm -j "$APP/GMTapTap" 2>/dev/null | grep -cE "OBJC_CLASS.*(TapTap|GMTapTap)" | sed 's/^/TapTap classes in the app: /'
echo "-- Info.plist"
plutil -extract CFBundleURLTypes json -o - "$APP/Info.plist"; echo
plutil -extract LSApplicationQueriesSchemes json -o - "$APP/Info.plist"; echo
echo "output: $OUT"
