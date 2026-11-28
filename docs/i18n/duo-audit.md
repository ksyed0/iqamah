# iPhone Duo / iPad two-panel audit (i18n Task 13, spec §6.7)

Date: 2026-11-27. Xcode 27, iOS 27.2 simulators, app launched with `--uitesting` (Toronto / ISNA).
Screenshots: `xcrun simctl io <udid> screenshot [--display=<id>]`, downscaled to 480 px for the repo
(`docs/i18n/duo-audit/`). The system notification-permission alert in some shots is the simulator's
first-launch prompt, not app UI.

## Simulators

| Device | UDID | Runtime | Screen (px) | Points |
|---|---|---|---|---|
| iPad mini (A20 Pro) | ACFD06D4-EEFF-4A95-A7FD-7844C5C1E46F | iOS 27.2 | 1512×2316 @2x | 756×1158 |
| iPad Pro 11-inch (M5) — created for this task | 5D39B913-F956-448C-B5F0-2DB687FD7518 | iOS 27.2 | 1668×2420 @2x | 834×1210 |
| iPhone Duo (`iPhone19,4`) | C75D8EE4-91C8-4A3C-8B0F-F7AE6CA73DFC | iOS 27.2 (iPhone19-4) | outer 1398×2034, inner 2007×2853 @3x | outer ≈466×678, inner ≈669×951 |
| iPhone 17 | 57093A00-4A83-41B5-973C-0B6A7925BB6A | iOS 27.2 | — | 402×874 |

The brief's UDIDs (`FAD299FB…` Duo, `77D5F4A4…` iPad mini) are stale; the table above is what is
installed. `scripts/smoke-test.sh` selects simulators by name pattern, so it is unaffected.

## Baseline (before Task 13)

| Device / posture | Lit screen (pt) | Layout | Shot |
|---|---|---|---|
| iPad mini portrait | 756×1158 | one column (hero, date, list, Sunnah); iPad top tab bar | `ipad-mini-portrait-before.png` |
| iPad Pro 11 portrait | 834×1210 | one column (same as iPhone) | `ipad-pro-11-portrait-before.png` |
| iPad landscape | — (not captured: simctl cannot rotate) | regular width + landscape → Today \| Tomorrow columns, Hijri/Hilal/countdown in a full-width header, no Sunnah | — |
| Duo closed | outer ≈466×678 (display "LCD", primary) | one column; the tab bar renders as a vertical rail on the trailing edge | `duo-closed-outer-before.png` |
| Duo open flat | inner ≈669×951 | **not captured** — see "Posture control" | — |
| Duo half-open | — | **not captured** | — |

## After (two-panel layout)

| Device / posture | Window (pt) | Arrangement | Evidence |
|---|---|---|---|
| iPad mini portrait | 756×1158 | `stacked` (Panel 1 prayers: Today \| Tomorrow + Sunnah; Panel 2: hero + Qibla compass + bearing) | `ipad-mini-portrait-after.png`, `testIPadMiniPortraitStacksPanels` PASS |
| iPad mini landscape | 1158×756 | `sideBySide` | `testIPadLandscapeSideBySide` PASS |
| iPad Pro 11 portrait | 834×1210 | `stacked` | `ipad-pro-11-portrait-after.png`, rotate-back step of `testIPadLandscapeSideBySide` PASS |
| iPad Pro 11 landscape | 1210×834 | `sideBySide` | `testIPadLandscapeSideBySide` PASS |
| Duo closed | outer ≈466×678 | `single` (unchanged), stays portrait when rotated | `duo-closed-outer-after.png`, `testDuoOuterScreenSingle` PASS, `testDuoHalfOpenArrangementMatchesLitScreen` PASS (outer lit) |
| Duo open flat | inner ≈669×951 (portrait) / 951×669 (landscape) | expected `stacked` / `sideBySide` | `testDuoInnerScreenTwoPanels` SKIPPED — inner screen could not be lit |
| Duo half-open | whichever screen is lit | follows the window size | covered by `testDuoHalfOpenArrangementMatchesLitScreen` once posture can be set |
| iPhone 17 | 402×874 | `single`, portrait-only | `testOrdinaryIPhoneStaysPortrait` PASS |

## Posture control

- `xcrun simctl` (Xcode 27) has **no posture/hinge command**. `simctl io <udid> enumerate` lists both
  Duo framebuffers (2007×2853 inner, 1398×2034 outer, both "Power state: On"); in the closed posture
  only the outer one has content and a screenshot of the inner one is black.
- `simctl io … screenConfig power off` on the outer display does **not** light the inner one (tried once;
  restored with `power on`, then the Duo was rebooted). After a reboot the display UUIDs change, so
  scripts must use `--display=1` (outer, primary) rather than stored UUIDs.
- The Claude Code simulator control (`set_posture closed|half_open|open`) can move the hinge, but access
  to the Duo was not granted during this session, so the open-flat and half-open captures and
  `testDuoInnerScreenTwoPanels` remain to be run: `scripts/duo-smoke.sh` runs phase 1 (closed) and then
  pauses for the posture change (or runs `DUO_POSTURE_CMD`).

## Not yet verified

- Duo inner screen: two panels, rotation without black bars (`UIRequiresFullScreen` is `false`; the app now
  allows landscape on phone windows whose shorter side ≥ 600 pt).
- Widget and Live Activity on both Duo screens (they build; not rendered here).
- visionOS compat window (1280×720 → `sideBySide`): build-only per instructions; not booted.
