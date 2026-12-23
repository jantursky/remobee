#!/bin/sh
# Builds "build/RemoBee.app". SIGN_IDENTITY defaults to ad-hoc signing.
set -eu
cd "$(dirname "$0")"
swift build -c release --product RemoBee
app=build/RemoBee.app
rm -rf "$app" build/AppIcon.iconset
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" build/AppIcon.iconset
cp "$(swift build -c release --show-bin-path)/RemoBee" "$app/Contents/MacOS/"
cp Support/Info.plist "$app/Contents/"
# Replace Support/AppIcon.png (1024 x 1024) to change the icon.
for size in 16 32 128 256 512; do
  sips -z $size $size Support/AppIcon.png --out "build/AppIcon.iconset/icon_${size}x${size}.png" >/dev/null
  sips -z $((size * 2)) $((size * 2)) Support/AppIcon.png --out "build/AppIcon.iconset/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns build/AppIcon.iconset -o "$app/Contents/Resources/AppIcon.icns"
identity="${SIGN_IDENTITY:--}"
# Notarization needs a secure timestamp, which an ad-hoc signature cannot have.
timestamp=--timestamp
[ "$identity" = "-" ] && timestamp=--timestamp=none
codesign --force --options runtime "$timestamp" --sign "$identity" "$app"
echo "Built $app"
