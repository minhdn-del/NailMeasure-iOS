#!/bin/bash
set -euo pipefail
id=$(xcrun simctl list devices available -j | python3 -c 'import json,sys; print(next(d["udid"] for k,ds in sorted(json.load(sys.stdin)["devices"].items(),reverse=True) if "iOS" in k for d in ds if "iPhone" in d["name"] and "Pro" in d["name"]))')
xcrun simctl boot "$id"
xcodebuild -quiet -project NailMeasure.xcodeproj -scheme NailMeasure -configuration Debug \
  -destination "id=$id" -derivedDataPath build/DD CODE_SIGNING_ALLOWED=NO build
xcrun simctl bootstatus "$id" -b
xcrun simctl install "$id" build/DD/Build/Products/Debug-iphonesimulator/NailMeasure.app
app=com.minhdndel.nailmeasure
xcrun simctl launch "$id" "$app" --fixture
data=$(xcrun simctl get_app_container "$id" "$app" data)
for step in {1..50}; do
  if [ -f "$data/Documents/simulator-pass.txt" ]; then break; fi
  sleep 1
done
sleep 3
xcrun simctl io "$id" screenshot build/rectangle.png
cat "$data/Documents/simulator-pass.txt"
xcrun simctl terminate "$id" "$app"
xcrun simctl privacy "$id" grant camera "$app"
xcrun simctl launch "$id" "$app"
sleep 4
xcrun simctl io "$id" screenshot build/unavailable.png
