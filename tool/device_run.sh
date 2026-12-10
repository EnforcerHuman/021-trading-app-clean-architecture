#!/usr/bin/env bash
# Runs the device flows on the attached Android emulator or iOS simulator.
#
# Every frame comes from the test itself (binding.takeScreenshot in the
# integration test, written out by test_driver/integration_test.dart), so this
# script only has to run the driver and keep the device log for diagnosis.
# It used to pull an adb screencap every three seconds as well, which was both
# noise and a hang: screencap on a software-rendered emulator can block forever,
# and with no timeout around it the whole job sat there.
set -uo pipefail
PLATFORM="${1:?usage: device_run.sh android|ios}"
DEVICE="${2:-}"
OUT=artifacts
mkdir -p "$OUT/screens"

if [ -z "$DEVICE" ]; then
  if [ "$PLATFORM" = "android" ]; then DEVICE="emulator-5554"; else DEVICE="booted"; fi
fi

echo "---- driving $PLATFORM on $DEVICE ----"
timeout --foreground 900 flutter drive \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/app_flows_test.dart \
  -d "$DEVICE" 2>&1 | tee "$OUT/test.log"
STATUS=${PIPESTATUS[0]}

if [ "$PLATFORM" = "android" ]; then
  timeout 120 adb -s "$DEVICE" logcat -d > "$OUT/logcat.txt" 2>/dev/null || true
fi

echo "---- test log ----"
cat "$OUT/test.log"
echo "---- test exit $STATUS ----"
exit "$STATUS"
