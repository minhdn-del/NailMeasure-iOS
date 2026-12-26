#!/bin/bash
set -euo pipefail
swiftc NailMeasure/{Geometry,Regions,Guidance,NailScan,ScanCoach,NailSizingEngine,SizingSession,SizingOptics,Placement,PersonalFit}.swift \
  Tests/OpticsChecks.swift Tests/ScreenChecks.swift Tests/CoachChecks.swift Tests/main.swift -o checks
export OPTICS_TEST_EXPORT="$(mktemp)"
trap 'rm -f "$OPTICS_TEST_EXPORT"' EXIT
./checks
python3 -m unittest discover -s Tests
