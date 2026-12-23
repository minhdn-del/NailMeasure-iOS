#!/bin/bash
set -euo pipefail
swiftc NailMeasure/{Geometry,Regions,Guidance,NailScan,NailSizingEngine,SizingSession,SizingOptics,Placement,TouchFit,CardGeometry,CardGuidance}.swift \
  Tests/GuideChecks.swift Tests/CardChecks.swift Tests/OpticsChecks.swift Tests/ScreenChecks.swift Tests/main.swift -o checks
export OPTICS_TEST_EXPORT="$(mktemp)"
trap 'rm -f "$OPTICS_TEST_EXPORT"' EXIT
./checks
python3 -m unittest discover -s Tests
