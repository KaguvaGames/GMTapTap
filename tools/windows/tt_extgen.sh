#!/bin/bash
# Regenerates GMTapTap's glue with extgen on the Windows PC (the Mac's ~/tools/extgen works the same way), copies the
# results back here and re-applies the HTML5 ExtensionCore patch. Run from Git Bash on the laptop:
#     bash tools/windows/tt_extgen.sh
# extgen: C:\SDKs\tools\extgen (YoYoGames/GM-ExtensionGenerator nightly, win-x64, v1.eadec11).
set -e
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
PARENT="$(dirname "$ROOT")"
TMP="${TMPDIR:-/tmp}/gmtaptap_extgen.tar"
tar --exclude=GMTapTap/_sdk --exclude=GMTapTap/.git --exclude='GMTapTap/source/*/extensions/GMTapTap/source/out' \
    -cf - -C "$PARENT" GMTapTap | ssh windowspc "powershell -NoProfile -Command \"New-Item -ItemType Directory -Force C:\gmx\gmtaptap | Out-Null; Remove-Item -Recurse -Force C:\gmx\gmtaptap\GMTapTap -ErrorAction SilentlyContinue\"; tar -xf - -C C:/gmx/gmtaptap"
ssh windowspc "cd /d C:\gmx\gmtaptap\GMTapTap\source\GMTapTap_gml\extensions\GMTapTap\source && C:\SDKs\tools\extgen\extgen.exe --config config.json" | grep -v "^\[extgen\] [A-Z]* ->"
ssh windowspc "tar -cf - -C C:/gmx/gmtaptap/GMTapTap source docs" > "$TMP"
tar -xf "$TMP" -C "$ROOT"
# extgen appends a bare " -ObjC" to maclinkerflags on every run; unquoted, it makes the Xcode project unreadable
sed -i '/"maclinkerflags"/s/\(swift\(\\u0022\|\\"\)\) -ObjC"/\1"/' "$ROOT/source/GMTapTap_gml/extensions/GMTapTap/GMTapTap.yy"
perl "$ROOT/tools/patch_extcore_web.pl" "$ROOT/source/GMTapTap_gml/scripts/ExtensionCore_api/ExtensionCore_api.gml"
echo "extgen done"
