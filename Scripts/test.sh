#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

# Prefer a booted iPhone, then the newest available iOS runtime.
device_id=$(xcrun simctl list devices available --json | python3 -c '
import json, os, re, sys

requested = os.environ.get("SIMULATOR_ID")
candidates = []
for runtime, devices in json.load(sys.stdin)["devices"].items():
    match = re.search(r"\.iOS-(\d+(?:-\d+)*)", runtime)
    if not match:
        continue
    version = tuple(map(int, match.group(1).split("-")))
    for device in devices:
        if version < (18,) or ".iPhone-" not in device.get("deviceTypeIdentifier", ""):
            continue
        if requested and device["udid"].lower() != requested.lower():
            continue
        candidates.append((device["state"] == "Booted", version, device))

if not candidates:
    sys.exit("No matching iPhone simulator. Install iOS 18 or later in Xcode and check SIMULATOR_ID.")
_, version, device = max(candidates, key=lambda item: item[:2])
print("Testing on", device["name"], "iOS", ".".join(map(str, version)), device["udid"], file=sys.stderr)
print(device["udid"])
')

exec xcodebuild test \
    -project FounderKit.xcodeproj \
    -scheme FounderKit \
    -destination "platform=iOS Simulator,id=$device_id" \
    -parallel-testing-enabled NO \
    "$@"
