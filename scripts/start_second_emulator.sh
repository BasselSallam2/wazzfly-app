#!/usr/bin/env bash
# Start the second AVD (default: Pixel_8_B) for two-device / chat testing.
# Requires a different AVD name than the first (e.g. Pixel_8 on 5554 + Pixel_8_B on 5556).
#
# If you see "FATAL: same AVD" — do not start two processes with the same -avd;
#   use -read-only on the second only if you intentionally clone one AVD.
#
# If emulator-5556 stays "offline" for a long time, try once (wipes that AVD’s data):
#   FIRST_RUN=1 ./scripts/start_second_emulator.sh

set -euo pipefail

export JAVA_HOME="${JAVA_HOME:-/opt/android-studio/jbr}"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}"
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/emulator:$ANDROID_HOME/platform-tools:$PATH"

SECOND_AVD="${SECOND_AVD:-Pixel_8_B}"

if adb devices 2>/dev/null | grep -qE "emulator-5556[[:space:]]+device"; then
  echo "OK: second emulator already online (emulator-5556)"
  adb devices -l
  exit 0
fi

# Stop a stuck / duplicate second-instance qemu for this AVD only
if pgrep -f "qemu.*-avd ${SECOND_AVD}" >/dev/null 2>&1; then
  echo "Stopping existing ${SECOND_AVD} emulator process..."
  pkill -f "qemu.*-avd ${SECOND_AVD}" || true
  sleep 2
  adb kill-server
  sleep 1
  adb start-server
fi

EXTRA_FLAGS=()
if [[ "${FIRST_RUN:-}" == "1" ]]; then
  echo "Using -wipe-data (FIRST_RUN=1) for a clean second AVD; next runs omit FIRST_RUN=1"
  EXTRA_FLAGS+=(-wipe-data)
fi

nohup "$ANDROID_HOME/emulator/emulator" -avd "$SECOND_AVD" \
  -gpu swiftshader_indirect \
  -no-snapshot-save \
  "${EXTRA_FLAGS[@]}" \
  > /tmp/second_emulator_wazzfly.log 2>&1 &

echo "Started ${SECOND_AVD} (log: /tmp/second_emulator_wazzfly.log). Wait 30–60s, then:"
echo "  adb devices"
echo "  ./scripts/run_on_second_emulator.sh"
