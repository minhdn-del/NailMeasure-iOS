#!/bin/bash
set -euo pipefail
suite=${SIM_SUITE:-full}
build_action=build-for-testing
case "$suite" in
  full) tests=(-only-testing:NailMeasureUITests) ;;
  smoke|photo|scan) build_action=build ;;
  ruler) tests=(
    -only-testing:NailMeasureUITests/ScreenSizingTests/testMeasureAndReopen
    -only-testing:NailMeasureUITests/ScreenSizingTests/testHandsStayUpright
    -only-testing:NailMeasureUITests/ScreenSizingTests/testPersonalFit
    -only-testing:NailMeasureUITests/ScreenSizingTests/testSecondLook
    -only-testing:NailMeasureUITests/ScreenSizingTests/testPauseAndResume
  ) ;;
  optics) tests=(
    -only-testing:NailMeasureUITests/ScreenSizingTests/testPhaseTwo
    -only-testing:NailMeasureUITests/ScreenSizingTests/testCombinedOption
    -only-testing:NailMeasureUITests/ScreenSizingTests/testCalibrationAndTrial
  ) ;;
  studio) tests=(
    -only-testing:NailMeasureUITests/ScreenSizingTests/testStudioSelection
    -only-testing:NailMeasureUITests/ScreenSizingTests/testScanIntro
    -only-testing:NailMeasureUITests/ScreenSizingTests/testStudioSettings
  ) ;;
  *) echo "::error::Unknown simulator suite"; exit 2 ;;
esac
echo "Simulator suite: $suite"
last=$SECONDS
timing() {
  local duration=$((SECONDS-last))
  last=$SECONDS
  echo "$1: ${duration}s"
  if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
    printf '| %s | %s s |\n' "$1" "$duration" >> "$GITHUB_STEP_SUMMARY"
  fi
}
results="$RUNNER_TEMP/Sizing.xcresult"
export_attachments() {
  if [ -d "$results" ]; then
    xcrun xcresulttool export attachments --path "$results" --output-path "$RUNNER_TEMP/captures" || return
    python3 - "$RUNNER_TEMP/captures" <<'PY'
import json, pathlib, shutil, sys
root = pathlib.Path(sys.argv[1])
for test in json.loads((root/'manifest.json').read_text()):
    for entry in test['attachments']:
        name = entry.get('suggestedHumanReadableName', '')
        for scene in ['ruler', 'centered', 'adjusted', 'learn', 'prediction', 'doubt', 'arch', 'results', 'details', 'tipchart', 'journal', 'record', 'second-look', 'settled', 'resume', 'both', 'calibration', 'trial', 'optics', 'eyes', 'photo', 'points', 'comparison', 'thumb-left', 'thumb-right', 'studio', 'choose-left', 'choose-right', 'camera-menu', 'intro', 'profile-start', 'trace', 'double', 'combined', 'pinned', 'fieldlog', 'references']:
            if 'sizer-' + scene in name:
                shutil.copyfile(root/entry['exportedFileName'], 'build/sizer-' + scene + '.png')
PY
  fi
}
# Someone who can read the job log but cannot download its artifact can still look at a few screens.
print_images() {
  [[ -n "${SIM_LOG_IMAGES:-}" ]] || return 0
  local file name
  for file in build/*.png; do
    [[ -f "$file" ]] || continue
    name=$(basename "$file" .png)
    if [[ "$SIM_LOG_IMAGES" != all && ",$SIM_LOG_IMAGES," != *",$name,"* ]]; then continue; fi
    sips -s format jpeg -s formatOptions 60 -Z 1100 "$file" --out "$RUNNER_TEMP/$name.jpg" >/dev/null || continue
    echo "::group::Image $name"
    base64 -b 160 -i "$RUNNER_TEMP/$name.jpg"
    echo "::endgroup::"
  done
}
trap 'export_attachments || true; print_images || true' EXIT
if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
  printf '### Simulator · %s · %s\n\n| Stage | Time on Mac |\n| --- | ---: |\n' "$suite" "$(uname -m)" >> "$GITHUB_STEP_SUMMARY"
fi
sdk=$(xcrun --sdk iphonesimulator --show-sdk-version)
xcrun simctl list devices available -j > "$RUNNER_TEMP/devices.json"
id=$(python3 - "$sdk" "$RUNNER_TEMP/devices.json" <<'PY'
import json, sys
version = tuple(map(int,sys.argv[1].split(".")))[:2]
devices = json.load(open(sys.argv[2]))["devices"]
options = []
for runtime, group in devices.items():
    if ".iOS-" not in runtime:
        continue
    os = tuple(map(int, runtime.split(".iOS-")[1].split("-")))[:2]
    if os > version:
        continue
    for device in group:
        if "iPhone" in device["name"] and "Pro" in device["name"]:
            options.append((os, device["udid"]))
print(max(options)[1])
PY
)
echo "Testing iOS $sdk on $id"
xcrun simctl boot "$id"
if [[ "$suite" == full || "$build_action" == build ]]; then
  # Compile the pixel checks while Xcode builds the app. The checks inspect
  # millions of pixels for every screen, so use optimized Swift.
  swiftc -O Tools/VerifyGuide.swift -o "$RUNNER_TEMP/verify-guide" &
  verifier=$!
fi
xcodebuild -quiet -project NailMeasure.xcodeproj -scheme NailMeasure -configuration Debug \
  -destination "id=$id" -derivedDataPath build/DD "$build_action"
if [[ -n "${verifier:-}" ]]; then wait "$verifier"; fi
xcrun simctl bootstatus "$id" -b
xcrun simctl install "$id" build/DD/Build/Products/Debug-iphonesimulator/NailMeasure.app
app=com.minhdndel.nailmeasure
timing "Boot, build and install"
if [[ "$suite" == full || "$suite" == smoke ]]; then
  xcrun simctl launch "$id" "$app" --fixture
  data=$(xcrun simctl get_app_container "$id" "$app" data)
  for step in {1..100}; do
    if [ -f "$data/Documents/simulator-pass.txt" ]; then break; fi
    sleep 1
  done
  sleep 3
  xcrun simctl io "$id" screenshot build/rectangle.png
  cat "$data/Documents/simulator-pass.txt"
  # The probe must have run the model on its picture, not stopped for want of it.
  grep -q "model proposals" "$data/Documents/simulator-pass.txt"
  xcrun simctl terminate "$id" "$app"
  xcrun simctl privacy "$id" grant camera "$app"
  xcrun simctl launch "$id" "$app"
  for attempt in {1..12}; do
    sleep 3
    xcrun simctl io "$id" screenshot build/home.png
    if "$RUNNER_TEMP/verify-guide" build/home.png 0 --home; then break; fi
    if [ "$attempt" = 12 ]; then
      echo "::error::Launch did not reach the ruler menu"
      exit 1
    fi
  done
  timing "Core ML, measurements, storage and home"
else
  xcrun simctl privacy "$id" grant camera "$app"
fi
if [[ "$suite" == full || "$suite" == photo ]]; then
  for step in 0 1 2 3; do
    xcrun simctl launch --terminate-running-process "$id" "$app" --guide "$step"
    file="build/guide-$step.png"
    for attempt in {1..12}; do
      sleep 3
      xcrun simctl io "$id" screenshot "$file"
      if "$RUNNER_TEMP/verify-guide" "$file" "$step"; then break; fi
      if [ "$attempt" = 12 ]; then
        echo "::error::Missing guide for step $step"
        exit 1
      fi
    done
  done

  timing "Four hand guides"
fi
if [[ "$suite" == full || "$suite" == scan ]]; then
  # The scan fixture feeds observations through NailScan, without camera access.
  # 0 search, 1 hold, 2 saved, 3 confirm the finger, 4 trouble on the hold, 5 distance.
  for step in 0 1 2 3 4 5; do
    xcrun simctl launch --terminate-running-process "$id" "$app" --scan "$step"
    file="build/scan-$step.png"
    for attempt in {1..12}; do
      sleep 2
      xcrun simctl io "$id" screenshot "$file"
      if "$RUNNER_TEMP/verify-guide" "$file" "$step" --scan; then break; fi
      if [ "$attempt" = 12 ]; then
        echo "::error::Missing scan preview $step"
        exit 1
      fi
    done
  done
  test "$(cat build/scan-2.png.count)" -gt "$(cat build/scan-1.png.count)"
  test "$(cat build/scan-3.png.count)" -gt "$(cat build/scan-1.png.count)"
  echo "Four stable samples, with a confirmation for uncertain finger identity"

  for scene in results large-type review; do
    xcrun simctl launch --terminate-running-process "$id" "$app" "--$scene"
    file="build/$scene.png"
    for attempt in {1..12}; do
      sleep 3
      xcrun simctl io "$id" screenshot "$file"
      if "$RUNNER_TEMP/verify-guide" "$file" 1 "--$scene"; then break; fi
      if [ "$attempt" = 12 ]; then
        echo "::error::Missing $scene screen"
        exit 1
      fi
    done
  done
  timing "Scan, results and large text"
fi
if [[ "$build_action" == build ]]; then exit 0; fi
if [[ "$suite" == full ]]; then xcrun simctl terminate "$id" "$app"; fi
xcodebuild -project NailMeasure.xcodeproj -scheme NailMeasure -destination "id=$id" \
  -derivedDataPath build/DD -parallel-testing-enabled NO "${tests[@]}" \
  -resultBundlePath "$results" test-without-building
timing "UI tests"
