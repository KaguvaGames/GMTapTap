#!/bin/bash
# Fetches TapSDK iOS (TapTap's tapsdk-frameworks repo) into the extension's third_party/tapsdk_ios folder.
# The extension compiles against its headers only; a game gets TapSDK from CocoaPods (the pods in GMTapTap.yy), so keep both
# on the same version. The libraries are needed just by tools/mac/tt_ios_app.sh, which links them by hand.
#     bash tools/mac/fetch_tapsdk_ios.sh [version]
set -euo pipefail
VERSION="${1:-4.11.3}"
HERE="$(cd "$(dirname "$0")" && pwd)"
TP="$HERE/../../source/GMTapTap_gml/extensions/GMTapTap/source/third_party"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
git -c advice.detachedHead=false clone -q --depth 1 --filter=blob:none --sparse -b "$VERSION" https://github.com/taptap/tapsdk-frameworks.git "$TMP/r"
git -C "$TMP/r" sparse-checkout set iOS/Frameworks
rm -rf "$TP/tapsdk_ios"
mv "$TMP/r/iOS/Frameworks" "$TP/tapsdk_ios"
echo "TapSDK iOS $VERSION -> $TP/tapsdk_ios"
