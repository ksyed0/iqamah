#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# scripts/duo-smoke.sh — iPhone Duo adaptive-layout smoke (spec §6.7, i18n Task 13)
#
# Runs IqamahAdaptiveLayoutUITests on the iPhone Duo simulator in three postures:
#   phase 1  closed    (outer screen ≈466×678 pt)  → testDuoOuterScreenSingle must PASS
#   phase 2  open flat (inner screen ≈669×951 pt)  → testDuoInnerScreenTwoPanels must PASS
#   phase 3  half-open (whichever screen is lit)   → testDuoHalfOpenArrangementMatchesLitScreen must PASS
#
# Posture: Xcode 27's `xcrun simctl` has no posture/hinge command (only `io … screenConfig power`,
# which does not move the hinge). So the script changes posture through a command you supply,
# or pauses for you to change it by hand:
#   DUO_POSTURE_CMD='my-tool set-posture {posture}'   # {posture} → closed | open | half_open
#   (interactive)  the script prompts; change the posture in the Simulator (or the Claude Code
#                  simulator panel) and press Return.
# Phase 1 uses the posture the Duo boots in (closed). Without a TTY and without DUO_POSTURE_CMD
# the run FAILS after phase 1 — a test that skipped
# because the wrong screen was lit never counts as a pass.
#
# Other overrides:
#   DUO_UDID=<udid>                 default: first available device named exactly "iPhone Duo"
#   DUO_DERIVED_DATA=<path>         default: /tmp/iqamah-duo-smoke
#   DUO_SKIP_HALF_OPEN=1            stop after phase 2
#
# Usage: ./scripts/duo-smoke.sh
# ─────────────────────────────────────────────────────────────────────────────
set -euo pipefail

PROJECT="iqamah.xcodeproj"
SCHEME="iqamah-iOS"
SUITE="iqamahiOSUITests/IqamahAdaptiveLayoutUITests"
DERIVED="${DUO_DERIVED_DATA:-/tmp/iqamah-duo-smoke}"
LOG_DIR="$DERIVED/logs"

die() { echo "❌ $*" >&2; exit 1; }

pick_duo() {
    xcrun simctl list devices available --json | python3 -c '
import json, sys
for devs in json.load(sys.stdin)["devices"].values():
    for d in devs:
        if d.get("isAvailable") and d.get("name") == "iPhone Duo":
            print(d["udid"]); sys.exit(0)
sys.exit(1)'
}

UDID="${DUO_UDID:-}"
if [[ -z "$UDID" ]]; then
    UDID=$(pick_duo) || die "No 'iPhone Duo' simulator (needs the iOS 27.2 iPhone19,4 runtime)"
fi
mkdir -p "$LOG_DIR"
echo "▶ iPhone Duo: $UDID"
xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b >/dev/null

DEST="platform=iOS Simulator,id=$UDID"

echo "▶ Building for testing…"
xcodebuild build-for-testing -project "$PROJECT" -scheme "$SCHEME" -destination "$DEST" \
    -derivedDataPath "$DERIVED" CODE_SIGNING_ALLOWED=NO >"$LOG_DIR/build.log" 2>&1 \
    || die "build-for-testing failed — see $LOG_DIR/build.log"

# run_phase <name> <required test> [more -only-testing tests…]
run_phase() {
    local name="$1" required="$2"; shift 2
    local log="$LOG_DIR/$name.log" args=(-only-testing:"$SUITE/$required")
    for t in "$@"; do args+=(-only-testing:"$SUITE/$t"); done
    echo "▶ Phase $name: $required"
    if ! xcodebuild test-without-building -project "$PROJECT" -scheme "$SCHEME" -destination "$DEST" \
        -derivedDataPath "$DERIVED" CODE_SIGNING_ALLOWED=NO "${args[@]}" >"$log" 2>&1; then
        grep -E "error:|failed" "$log" | tail -5 >&2 || true
        die "phase $name: tests failed — see $log"
    fi
    grep -q "$required\]' passed" "$log" \
        || die "phase $name: $required did not PASS (skipped: wrong screen lit?) — see $log"
    echo "✅ phase $name"
}

# set_posture <closed|open|half_open> <human description>
set_posture() {
    local posture="$1" what="$2"
    if [[ -n "${DUO_POSTURE_CMD:-}" ]]; then
        echo "▶ Posture → $posture"
        eval "${DUO_POSTURE_CMD//\{posture\}/$posture}" || die "DUO_POSTURE_CMD failed for $posture"
        sleep 3
    elif [[ -t 0 ]]; then
        read -r -p "⏸  Set the iPhone Duo simulator to $what, then press Return… " _
    else
        die "no posture control: set DUO_POSTURE_CMD or run from a terminal to change posture by hand"
    fi
}

# Phase 1 runs in the posture the simulator boots in (closed, outer screen lit).
run_phase closed testDuoOuterScreenSingle testDuoHalfOpenArrangementMatchesLitScreen

set_posture open "OPEN FLAT (inner screen lit)"
run_phase open testDuoInnerScreenTwoPanels testDuoHalfOpenArrangementMatchesLitScreen

if [[ "${DUO_SKIP_HALF_OPEN:-0}" != "1" ]]; then
    set_posture half_open "HALF-OPEN (laptop posture)"
    run_phase half_open testDuoHalfOpenArrangementMatchesLitScreen
fi

set_posture closed "CLOSED again (restore the starting posture)"
echo "✅ Duo smoke passed — logs in $LOG_DIR"
