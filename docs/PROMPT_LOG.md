# PROMPT_LOG.md — Session Audit Trail

All user prompts are logged here with timestamps to create a complete, replayable record of project evolution.

---

## 2026-03-12

**14:30** — User: "review the agents.md file in the root and initiatlize this project"
- Agent response: Reviewed AGENTS.md, identified macOS prayer times app, executing Protocol 0 initialization
- Action: Creating all required project files per Protocol 0
**15:00** — User provided answers to 5 Discovery Questions:
1. **North Star:** Find user location, calculate Islamic prayer times with configurable parameters, determine Hijri date and Qibla direction via compass
2. **Integrations:** No external integrations required
3. **Source of Truth:** Prayer times calculated locally; data stored on device with iCloud sync
4. **Delivery:** GitHub public repo → TestFlight beta → Mac App Store
5. **Behavioral Rules:** Clean modern design, request permissions explicitly, persist between sessions, English-only initially (i18n future), macOS 12.0+ compatibility
- Additional: Adhan alerts future, keep existing city selection and calculation methods, target general Muslim macOS users of all ages
- Agent response: Updating PROJECT.md, examining code files, creating Release Plan

## 2026-11-29

- Asked to merge PR 162, rerun the iOS unit tests locally, then polish the iPad layout and expand the tests; to show landscape and the iPad mini / iPad Pro 13"; to preview the Duo layouts, check Live Activities, widgets, the Dynamic Island and the lock screen widget, and fix the layout problem; then to bump the version to 1.8, update the session docs, and PR, monitor and merge.
- Agent response: merged #162 and #163, fixed the stacked-split and Live Activity timer defects, verified the Duo with posture control, bumped to 1.8.0 (16), updated `progress.md`, `LESSONS.md`, `RELEASE_PLAN.md`.

## 2026-12-07

- Asked to fix three iOS issues (About on its own row, missing header icon, blank Settings city picker) and to confirm glass on iOS 26+ with a material fallback; to check light mode on all platforms; then to push, open and merge PRs #167 and #168 once CI passed; then to delete the merged branch and update the session docs.
- Agent response: fixed the three issues, added glass with a material fallback, checked light mode on five simulators, fixed a SwiftFormat failure, merged #167 and #168, deleted `feat/macos-header-layout`, and updated `progress.md`, `LESSONS.md`, `BUGS.md`, `PROMPT_LOG.md`.

## 2026-12-07/08 (release)

- Asked to bump to 1.9.0 on develop; create TestFlight releases for all platforms from develop; then whether the visionOS and watchOS builds were submitted; to archive and upload visionOS; what to do next to test on devices; to write a device test checklist and open a docs PR; to delete the merged branches; to check whether the builds finished processing; and to update the session docs, commit, open a docs-only PR and merge it.
- Agent response: bumped to 1.9.0 (17) (#169); fixed hardcoded build 15 in four Info.plists (#170, #171); archived and uploaded iOS (includes the watch app) and macOS from develop; found there is no separate visionOS build (compat mode); wrote the device checklist (#172); could not check processing (not signed in to App Store Connect); updated `progress.md`, `LESSONS.md`, `PROMPT_LOG.md`, `RELEASE_PLAN.md`.

---
