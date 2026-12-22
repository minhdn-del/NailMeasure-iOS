#!/bin/bash
set -euo pipefail
xcodebuild -quiet -project NailMeasure.xcodeproj -scheme NailMeasure -configuration Release \
  -destination 'generic/platform=iOS' -derivedDataPath build/DD \
  CURRENT_PROJECT_VERSION="$GITHUB_RUN_NUMBER" CODE_SIGNING_ALLOWED=NO build
cd build
mkdir -p Payload
app=Payload/NailMeasure.app
ditto DD/Build/Products/Release-iphoneos/NailMeasure.app "$app"
plutil -extract NSCameraUsageDescription raw "$app/Info.plist"
test -d "$app/NailMask.mlmodelc"
test -f "$app/Assets.car"
lipo "$app/NailMeasure" -verify_arch arm64
ditto -c -k --keepParent Payload NailMeasure.ipa
unzip -tq NailMeasure.ipa
shasum -a 256 NailMeasure.ipa | tee NailMeasure.ipa.sha256
