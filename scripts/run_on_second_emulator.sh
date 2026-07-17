#!/usr/bin/env bash
# Run the Wazzfly app on the second Android emulator (typically emulator-5556 / Pixel_8_B).
# Use after the first emulator is already running with the app, or run both in parallel.
#
# Usage: ./scripts/run_on_second_emulator.sh
# Override device: DEVICE_ID=emulator-5556 ./scripts/run_on_second_emulator.sh
#
# API base URL comes from lib/core/config/env.dart defaults. Override when needed:
#   flutter run ... --dart-define=API_BASE_URL=http://10.0.2.2:3000/api

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

DEVICE="${DEVICE_ID:-emulator-5556}"

exec flutter run -d "$DEVICE" --no-dds
