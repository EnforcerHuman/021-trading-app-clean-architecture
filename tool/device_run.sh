#!/usr/bin/env bash
# Runs the device flows on the attached Android emulator or iOS simulator while
# pulling a screenshot off the device every few seconds, so the CI artifacts
# carry both the assertion log and the frames the app actually rendered.
set -u
PLATFORM="${1:?usage: device_run.sh android|ios}"
DEVICE="${2:-}"
OUT=artifacts
mkdir -p "$OUT/screens"

if [ -z "$DEVICE" ]; then
  if [ "$PLATFORM" = "android" ]; then DEVICE="emulator-5554"; else DEVICE="booted"; fi
fi

shot() {
  local n="$1"
  if [ "$PLATFORM" = "android" ]; then
    adb -s "$DEVICE" exec-out screencap -p > "$OUT/screens/android-$n.png" 2>/dev/null || true
  else
    xcrun simctl io "$DEVICE" screenshot "$OUT/screens/ios-$n.png" >/dev/null 2>&1 || true
  fi
}

flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_flows_test.dart -d "$DEVICE" > "$OUT/test.log" 2>&1 &
TESTPID=$!
n=0
while kill -0 "$TESTPID" 2>/dev/null; do
  n=$((n+1))
  shot "$n"
  sleep 3
done
wait "$TESTPID"
STATUS=$?

if [ "$PLATFORM" = "android" ]; then
  adb -s "$DEVICE" logcat -d > "$OUT/logcat.txt" 2>/dev/null || true
fi

echo "---- test log ----"
cat "$OUT/test.log"
echo "---- $n screenshots captured, test exit $STATUS ----"
exit "$STATUS"
