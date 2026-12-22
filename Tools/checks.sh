#!/bin/bash
set -euo pipefail
swiftc NailMeasure/{Geometry,Regions,Guidance,NailScan,NailSizingEngine,SizingSession,SizingOptics}.swift \
  Tests/OpticsChecks.swift Tests/ScreenChecks.swift Tests/main.swift -o checks
./checks
python3 -m unittest discover -s Tests
