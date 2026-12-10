#!/usr/bin/env bash
# Runs the device flows on the attached Android emulator or iOS simulator.
#
# Every frame comes from the test itself (binding.takeScreenshot in the
# integration test, written out by test_driver/integration_test.dart), so this
# script only has to run the driver and keep the device log for diagnosis.
# It used to pull an adb screencap every three seconds as well, which was both
# noise and a hang: screencap on a software-rendered emulator can block forever,
# and with no timeout around it the whole job sat there.
#
# The watchdog is hand rolled on purpose: GNU timeout does not exist on the macOS
# runners, so the driver is started in the background and stopped here.
set -uo pipefail
PLATFORM="${1:?usage: device_run.sh android|ios}"
DEVICE="${2:-}"
OUT=artifacts
LIMIT="${DEVICE_RUN_LIMIT:-900}"
mkdir -p "$OUT/screens"

if [ -z "$DEVICE" ]; then
  if [ "$PLATFORM" = "android" ]; then DEVICE="emulator-5554"; else DEVICE="booted"; fi
fi

echo "---- driving $PLATFORM on $DEVICE ----"
flutter drive \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/app_flows_test.dart \
  -d "$DEVICE" > "$OUT/test.log" 2>&1 &
DRIVER=$!

TIMED_OUT=0
DEADLINE=$(( $(date +%s) + LIMIT ))
while kill -0 "$DRIVER" 2>/dev/null; do
  if [ "$(date +%s)" -ge "$DEADLINE" ]; then
    echo "---- still running after ${LIMIT}s, stopping the driver ----" >> "$OUT/test.log"
    TIMED_OUT=1
    kill "$DRIVER" 2>/dev/null || true
    sleep 10
    kill -9 "$DRIVER" 2>/dev/null || true
    break
  fi
  sleep 5
done
wait "$DRIVER" || true
STATUS=$?

# A green job has to mean the flows really ran. The flutter wrapper can exit 0
# when it is signalled, so the exit status alone is not trusted: a run we cut
# short fails, and so does a run whose log never reached the end of the suite.
if [ "$TIMED_OUT" -eq 1 ]; then
  echo "---- the driver was stopped at the ${LIMIT}s limit ----"
  STATUS=124
elif ! grep -q "All tests passed." "$OUT/test.log"; then
  echo "---- the driver did not report a passing run ----"
  [ "$STATUS" -eq 0 ] && STATUS=1
fi

if [ "$PLATFORM" = "android" ]; then
  # logcat -d dumps and exits, so it cannot block the job.
  adb -s "$DEVICE" logcat -d > "$OUT/logcat.txt" 2>/dev/null || true
fi

echo "---- test log ----"
cat "$OUT/test.log"
echo "---- test exit $STATUS ----"
exit "$STATUS"
