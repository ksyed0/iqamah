# Device test checklist: Iqamah 1.9.0 (17)

For TestFlight testing on real devices. Builds uploaded 2026-12-07 from `develop` (iOS `cf8be22`, macOS `cb7de77`). Tick each box as you go and note any failure with the device, OS version and what you saw.

**Why real devices:** the simulator could not check some things, and those come first below. Everything else was checked on simulators only.

## 0. Before you start

- [ ] Both builds finished processing in App Store Connect (TestFlight tab) and you accepted any export-compliance prompt.
- [ ] You are an internal tester and the builds are added to your group.
- [ ] TestFlight shows **1.9.0 (17)** on every device (iPhone, iPad, Mac, Vision Pro). The watch app should show the same version.
- [ ] Test both a **fresh install** (delete the app first) and an **update over 1.6.0 or the last TestFlight build**. The upgrade path shows the one-time "Location accuracy improved" alert; choose **Keep current** the first time.

## 1. Only checkable on a real device (not verified in the simulator)

- [ ] **Home Screen widget shows real data.** Add it, confirm it shows your city's next prayer, not a "no data" placeholder. (AC-0436; the simulator has no app-group entitlement.)
- [ ] **Lock Screen widgets** (circular and rectangular) show real data.
- [ ] **Live Activity**: turn it on in Settings, wait for the pre-prayer start (US-0045, one hour before). Check the Lock Screen and the Dynamic Island, compact and expanded. Countdown reads correctly at both `mm:ss` and `H:MM:SS`, and the expanded Hijri date is not cut off.
- [ ] **Adhaan and alert notifications** fire at the right time with the right sound. Time-sensitive delivery works with Focus on.
- [ ] **Qibla compass** (BUG-0084, open): rotate the iPhone and iPad to landscape. Note whether the compass arrow is off by about 90 degrees.
- [ ] **GPS location**: use Auto-detect in Settings. The city and prayer times match your real location.
- [ ] **Apple Watch**: the watch app is installed from the iPhone, shows today's times, its complication/widgets show real data, and the version is 1.9.0 (17).

## 2. What changed in 1.9.0: check on each device

### iPhone (portrait)
- [ ] The header shows the **app icon**.
- [ ] **About** is an info button in the header row. There is no separate About row under the header.
- [ ] **Settings → city picker** shows the current city (not blank), and changing city updates the times.
- [ ] Prayer rows and the hero card look right (glass on iOS 26 and later, soft material on older iOS).
- [ ] The next-prayer row is highlighted; past prayers are dimmed on purpose.

### iPad and iPhone Duo-style wide layouts
- [ ] Landscape shows two panels side by side; portrait stacks them. Nothing is clipped (Sunnah rows included).
- [ ] Rotate repeatedly; the layout settles each time.

### Mac
- [ ] The menu bar item shows the next-prayer countdown. **On macOS 27 the item is hidden when the menu bar is full**; free up space if it is missing before reporting a bug.
- [ ] Main window header layout and glass look right; About and Settings open.
- [ ] Start on Login still works.

### Vision Pro
- [ ] The iOS build runs in compatibility mode. The window shows two panels with nothing clipped. (Whether App Store Connect offers it on Vision Pro depends on the availability toggle.)

## 3. Light and dark mode (both, on every device)

- [ ] Switch the system appearance to **Light**, then **Dark**. Text contrast, row backgrounds, the hero card and the header all stay legible.
- [ ] Not yet checked anywhere: **iOS Settings screen in light mode**, the **material fallback in light mode**, and the **watch in light mode**. Look at these first.

## 4. Languages (Beta)

- [ ] Change the app language to **Arabic**: right-to-left layout, the Latin and Arabic brand title, adhaan names and error text are translated.
- [ ] Pick two or three other languages you can read. Look for clipped or overlapping text, and for English mixed in. The preview (Beta) notice is shown.
- [ ] Switching back to English restores everything. No native-speaker review has happened for any language yet.

## 5. Regression quick pass

- [ ] Prayer times for your city match a trusted source to the minute (try two calculation methods and both Asr settings).
- [ ] Per-prayer minute adjustments persist after a relaunch.
- [ ] Fasting Mode banner appears when the trigger applies; Hilal Watch opens.
- [ ] Sunnah times (Tahajjud and Duha) display.
- [ ] No crash on launch, on rotation, or when resuming from the background.

## 6. Reporting

Use TestFlight's **Send Beta Feedback** (screenshot, then share) for visual problems. For anything else note: device model, OS version, app version (1.9.0 build 17), steps, and what you expected. Log confirmed bugs in `docs/BUGS.md` (next ID in `docs/ID_REGISTRY.md`).
