#!/bin/bash
set -euo pipefail
curl --retry 3 -fsSL https://github.com/yonaskolb/XcodeGen/releases/download/2.49.1/xcodegen.zip -o "$RUNNER_TEMP/xcodegen.zip"
echo "85a9fc411a8d0c1679093b9cd56f6cc4d6b360758eb8a0819cc730e10730f63b  $RUNNER_TEMP/xcodegen.zip" | shasum -a 256 -c -
unzip -q "$RUNNER_TEMP/xcodegen.zip" -d "$RUNNER_TEMP"
"$RUNNER_TEMP/xcodegen/bin/xcodegen" generate
