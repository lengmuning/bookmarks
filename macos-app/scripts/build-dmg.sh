#!/usr/bin/env bash
# Release build signed with the Apple Development certificate of the team in
# project.yml (or ad-hoc when ADHOC_SIGN=1), packaged as
# ../dist/Safari-Bookmarks-Sync-<version>.dmg.
set -euo pipefail
cd "$(dirname "$0")/.."
./scripts/generate.sh

BUILD_ARGS=(
  ARCHS="arm64 x86_64"
  ONLY_ACTIVE_ARCH=NO
)
if [[ "${ADHOC_SIGN:-0}" == "1" ]]; then
  BUILD_ARGS+=(
    CODE_SIGN_IDENTITY="-"
    DEVELOPMENT_TEAM=""
    ENABLE_HARDENED_RUNTIME=NO
  )
else
  [[ -n "${DEVELOPMENT_TEAM_OVERRIDE:-}" ]] && BUILD_ARGS+=(DEVELOPMENT_TEAM="$DEVELOPMENT_TEAM_OVERRIDE")
  [[ -n "${CODE_SIGN_IDENTITY_OVERRIDE:-}" ]] && BUILD_ARGS+=(CODE_SIGN_IDENTITY="$CODE_SIGN_IDENTITY_OVERRIDE")
fi

xcodebuild \
  -project BookmarksSync.xcodeproj \
  -scheme BookmarksSync \
  -configuration Release \
  -derivedDataPath build/DerivedData \
  "${BUILD_ARGS[@]}" \
  -quiet build
APP="build/DerivedData/Build/Products/Release/Safari Bookmarks Sync.app"
codesign --verify --deep --strict "$APP"
VERSION=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$APP/Contents/Info.plist")
STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
mkdir -p ../dist
DMG="../dist/Safari-Bookmarks-Sync-$VERSION.dmg"
rm -f "$DMG"
for attempt in 1 2 3; do
  if hdiutil create -volname "Safari Bookmarks Sync" -srcfolder "$STAGE" -ov -format UDZO "$DMG" >/dev/null; then
    break
  fi
  [[ "$attempt" -eq 3 ]] && exit 1
  sleep 2
done
echo "$DMG"
