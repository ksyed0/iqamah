#!/usr/bin/env python3
"""Annotate the app's String Catalogs after `xcstringstool sync`.

ENH-0019 Step 0 (Task 9b; extension catalogs added in 9d). Each catalog in CATALOGS is
bundled by its own target(s) and is fed only by the sources those targets compile:

  iqamah/Localizable.xcstrings              iqamah (macOS) + iqamah-iOS   ← iqamah/**
  IqamahWidget/Localizable.xcstrings        IqamahWidget + IqamahWidgetMac ← IqamahWidget/**
  IqamahLiveActivity/Localizable.xcstrings  IqamahLiveActivity             ← IqamahLiveActivity/**
  IqamahWatch/Localizable.xcstrings         IqamahWatch                    ← IqamahWatch/**
  IqamahWatchWidget/Localizable.xcstrings   IqamahWatchWidget              ← IqamahWatchWidget/**

`xcodebuild` writes `.stringsdata` but never updates the source catalog, so the flow is:

  1. build the scheme(s) with SWIFT_EMIT_LOC_STRINGS=YES;
  2. `xcrun xcstringstool sync <catalog> --stringsdata <that target's files>
     --skip-marking-strings-stale` (SwiftUI LocalizedStringKey literals, extracted keys);
  3. run this script, which
       - adds every `L10n.string("key", …, bundle: .main, comment: "…")` key found in the
         app sources as a manual entry (comment taken from the call site, English value from
         MANUAL_EN below — fails if a key has no English value; a dict value is the whole
         `en` localization, used for plural substitutions);
       - fills an explicit `en` value (= the key) on extracted entries that have none;
       - applies COMMENTS to extracted entries that have no comment yet (never overwrites);
       - marks NO_TRANSLATE keys `shouldTranslate: false`;
       - exits non-zero if any entry still lacks a comment.

Translations are preserved: only the `en` localization of an entry is ever written, so
re-running after fr/ar/… values exist keeps them. A second run is byte-identical.

Usage: python3 scripts/i18n/annotate_app_catalog.py [repo-root] [--catalog <relative path>]
(default: every catalog in CATALOGS that exists under repo-root)
"""
import copy
import json
import pathlib
import re
import sys

DEFAULT_ROOT = pathlib.Path(__file__).resolve().parents[2]
# Catalog (repo-relative) → source directories compiled by the targets that bundle it.
# In an extension or the watch app `bundle: .main` is that target's own bundle, so its
# `.main` keys belong in its own catalog.
CATALOGS = {
    "iqamah/Localizable.xcstrings": ["iqamah"],
    "IqamahWidget/Localizable.xcstrings": ["IqamahWidget"],
    "IqamahLiveActivity/Localizable.xcstrings": ["IqamahLiveActivity"],
    "IqamahWatch/Localizable.xcstrings": ["IqamahWatch"],
    "IqamahWatchWidget/Localizable.xcstrings": ["IqamahWatchWidget"],
}

# English values for manual (L10n.string, bundle: .main) keys.
MANUAL_EN = {
    "a11y.listSeparator": ", ",
    "adhaan.option.noAdhaan": "No adhaan",
    "adhaan.option.noAlert": "No alert",
    "adhaanChip.a11y.selected": "%@, selected",
    "banner.arc.maghribShort": "Mghrb",
    "betaNotice.message": "This translation is a preview and may contain errors. Help us improve it by reporting anything that looks wrong.",
    "betaNotice.ok": "OK",
    "betaNotice.title": "Translation preview",
    "complication.countdown.hoursMinutes": "%1$lldh %2$lldm",
    "complication.countdown.minutes": "%lldm",
    "complication.countdown.now": "Now",
    "compass.E": "E",
    "compass.N": "N",
    "compass.NE": "NE",
    "compass.NW": "NW",
    "compass.S": "S",
    "compass.SE": "SE",
    "compass.SW": "SW",
    "compass.W": "W",
    "fasting.label.iftar": "Iftar",
    "fasting.label.suhoor": "Suhoor",
    "hilal.criterion.hmnao": "HMNAO",
    "hilal.criterion.odeh": "Odeh",
    "hilal.criterion.yallop": "Yallop",
    "hilal.evening.d29": "29th Evening",
    "hilal.evening.d30": "30th Evening",
    "hilal.monthLabel": "%@ — Confirms start of next Hijri month",
    "hilal.picker.criterion": "Criterion",
    "hilal.picker.evening": "Evening",
    "hilal.share.encodeFailed": "Could not encode image.",
    "hilal.share.snapshotFailed": "Could not generate map snapshot.",
    "hilal.share.text": "Hilal Watch · %1$@ · %2$@ of globe easily visible · via Iqamah",
    "hilal.sighting.arcl": "Arc of Light",
    "hilal.sighting.arcv": "Arc of Vision",
    "hilal.sighting.width": "Crescent Width",
    "main.hilalWatchTonight": "Hilal Watch tonight",
    "menu.about": "About Iqamah",
    "menu.moonSighting": "Moon Sighting…",
    "menu.openMainWindow": "Open Main Window",
    "menu.quit": "Quit Iqamah",
    "menu.settings": "Settings",
    # Plural substitution (Task 14 fix round 1): one/other are both today's text, so English
    # output is unchanged; translators fill every CLDR category their language needs.
    "moon.phase.a11y": {
        "stringUnit": {"state": "translated", "value": "%1$@, %2$#@days@"},
        "substitutions": {"days": {
            "argNum": 2, "formatSpecifier": "lld",
            "variations": {"plural": {
                "one": {"stringUnit": {"state": "translated", "value": "%arg days old"}},
                "other": {"stringUnit": {"state": "translated", "value": "%arg days old"}},
            }},
        }},
    },
    "moon.phase.firstQuarter": "First Quarter",
    "moon.phase.fullMoon": "Full Moon",
    "moon.phase.lastQuarter": "Last Quarter",
    "moon.phase.newMoon": "New Moon",
    "moon.phase.waningCrescent": "Waning Crescent",
    "moon.phase.waningGibbous": "Waning Gibbous",
    "moon.phase.waxingCrescent": "Waxing Crescent",
    "moon.phase.waxingGibbous": "Waxing Gibbous",
    "moveAlert.currentLocationFallback": "your current location",
    "popover.moon.firstQuarter": "1st Qtr",
    "popover.moon.full": "Full",
    "popover.moon.lastQuarter": "3rd Qtr",
    "popover.moon.new": "New",
    "popover.moon.waning": "Waning",
    "popover.moon.waxing": "Waxing",
    "prayerRow.a11y.adjusted": "adjusted %lld min",
    "prayerRow.a11y.atTime": "%1$@ at %2$@",
    "prayerRow.a11y.muted": "muted",
    "prayerRow.a11y.nextPrayer": "next prayer",
    "qiblah.panel.bearing": "Bearing",
    "qiblah.panel.from": "From",
    "qiblah.panel.makkah": "Makkah al-Mukarramah",
    "qiblah.panel.to": "To",
    "qibla.visionOS.worldTrackingUnsupported": "World tracking is not supported on this device.",
    "settings.language.beta": "Beta",
    "settings.language.betaRow": "%@ · Beta",
    "settings.language.dismissNotice": "Dismiss",
    "settings.language.fallbackNotice": "The language chosen on another device isn't available in this version, so Iqamah uses the system language.",
    "settings.language.nextLaunchNote.iOS": "The new language is used the next time you open Iqamah.",
    "settings.language.reportIssue": "Report a translation issue",
    "settings.language.restartAlert.later": "Later",
    "settings.language.restartAlert.message": "Iqamah uses the new language after it restarts.",
    "settings.language.restartAlert.restartNow": "Restart Now",
    "settings.language.restartAlert.title": "Restart to apply",
    "settings.language.restartNote.macOS": "Restart Iqamah to use the new language.",
    "settings.launchAtLogin.approvalInfo": "Iqamah is asking to launch at login. Please approve in System Settings → General → Login Items.",
    "settings.launchAtLogin.error": "Couldn't enable start at login: %@. Try opening System Settings → General → Login Items to enable Iqamah.",
    "settings.location.unavailable": "Location unavailable — select city manually",
    "prayer.asr": "Asr",
    "prayer.dhuhr": "Dhuhr",
    "prayer.duha": "Duha",
    "prayer.fajr": "Fajr",
    "prayer.isha": "Isha",
    "prayer.maghrib": "Maghrib",
    "prayer.sunrise": "Sunrise",
    "prayer.tahajjud": "Tahajjud",
    "sunnah.duha.subtitle": "Morning Prayer",
    "sunnah.tahajjud.subtitle": "Night Prayer",
    "watch.location.notSet": "Not set",
    "watch.locationSetup.detecting": "Detecting your location…",
    "watch.locationSetup.enableInSettings": "Enable location in Watch Settings",
    "watch.locationSetup.timedOut": "Couldn't detect location — open Settings to choose a city.",
    "watch.locationSetup.unavailable": "Location unavailable — tap to retry",
    "watch.qibla.distance": "Makkah · %.0f km",
    "watch.qibla.face": "Face %1$.0f° %2$@",
    "watch.qibla.facing": "You're facing Qibla ✓",
    "watch.qibla.turnLeft": "Turn %.0f° left",
    "watch.qibla.turnRight": "Turn %.0f° right",
    "widget.prayer.dhuhrShort": "Zuhr",
}

# Keys that are not prose: brand, author name, punctuation/glyphs, pure number formats,
# and the developer-only icon exporter (ContentView/WatchAppIconView).
NO_TRANSLATE = {
    "", "i", "·", "—", "⚠️", "✕", "إقامة", "Iqamah", "Kamal Syed", "GitHub",
    "%lld", "+%lld", "%lld%%", "±0", "%@ – %@",
    "Export ALL Watch Variants", "Export App Icons", "Export Watch — %@", "Export iOS Icons",
    "iOS Icons Exported", "Open Watch Icons Folder in Finder", "Watch Icon Variants — BUG-0068",
    "✅ Exported", "•", "%@ · %@",
    "IQAMAH", "IQAMAH · %@",
}

DEV = "Developer-only icon exporter (debug UI, not shipped to users); not translated."

# Translator context for extracted (SwiftUI literal) keys.
COMMENTS = {
    "": "Empty picker title (label hidden); not translated.",
    "%@ adjustment: %lld minutes": "Settings > Adjustments row, VoiceOver label: %1$@ is the prayer name, %2$lld the signed minute adjustment.",
    "%@ · finished": "Adhaan banner status line after playback ended: %@ is the adhaan recording name.",
    "%@ · playing": "Adhaan banner status line while the adhaan plays: %@ is the adhaan recording name.",
    "%@ – %@": "Sunnah Times row: time window, %1$@ start time, %2$@ end time (en dash). Not translated.",
    "%@, %@. Window: %@ to %@": "Sunnah Times row, VoiceOver label: %1$@ prayer name (Tahajjud/Duha), %2$@ its subtitle, %3$@ start time, %4$@ end time.",
    "%@: %@, %@": "Qiblah info panel row, VoiceOver label: %1$@ row label (Bearing/From/To), %2$@ value, %3$@ detail.",
    "%lld": "Prayer row adjustment badge: negative minute adjustment, e.g. -2. Not translated.",
    "%lld minute adjustment": "Prayer row adjustment badge, VoiceOver label: %lld is the absolute number of minutes adjusted.",
    "%lld%%": "Settings > Display size: current UI scale in percent, e.g. 110%. Not translated.",
    "+%lld": "Prayer row adjustment badge: positive minute adjustment, e.g. +2. Not translated.",
    "24-Hour Time": "Settings > Display: toggle title for showing times in 24-hour format.",
    "29th": "Hilal Watch header: segmented picker option, the 29th evening of the Hijri month.",
    "30th": "Hilal Watch header: segmented picker option, the 30th evening of the Hijri month.",
    "A Free App for the Community": "About sheet: heading of the charity message.",
    "A valid location is required to calculate the Qiblah direction.": "Qiblah sheet: explanation shown when no location is set.",
    "About": "Main window toolbar button title: opens the About sheet.",
    "About Hilal Watch": "Hilal Watch: title of the explanatory card / VoiceOver label of its info button.",
    "About Iqamah": "Main window toolbar About button tooltip and VoiceOver label. 'Iqamah' is the app name; do not translate it.",
    "Adhaan for %@: %@. Tap to change.": "Prayer row adhaan pill, VoiceOver label: %1$@ prayer name, %2$@ selected adhaan recording name.",
    "Adhaan muted — tap to unmute": "Main window mute button VoiceOver label while all adhaan sounds are muted.",
    "Adhaan on — tap to mute": "Main window mute button VoiceOver label while adhaan sounds are on.",
    "Adhaan: %@ — tap to change": "Prayer row adhaan pill tooltip: %@ is the selected adhaan recording name.",
    "Adj": "Settings > Adjustments table column header: abbreviation of 'Adjustment' (minutes). Keep very short.",
    "Adjustments": "Settings sheet: section header for per-prayer minute adjustments.",
    "Alert for Sunrise: %@. Tap to change.": "Sunrise row alert pill, VoiceOver label: %@ is the selected alert tone name.",
    "Alert tone": "Sunrise row: label above the alert-tone chip picker.",
    "All sounds": "Menu bar popover: caption under the global mute button (applies to all adhaan). Shown uppercased.",
    "Annual: 15 Sha'ban — Laylat al-Bara'ah": "Settings > Fasting Mode: toggle for the annual 15 Sha'ban fast (Laylat al-Bara'ah). Keep Islamic terms transliterated per glossary.",
    "Annual: 27 Rajab — Mab'ath an-Nabi": "Settings > Fasting Mode (Shia methods): toggle for the annual 27 Rajab fast (Mab'ath an-Nabi).",
    "Annual: 6 days of Shawwal": "Settings > Fasting Mode: toggle for the six voluntary fasts in the month of Shawwal.",
    "Annual: Ashura (9+10 Muharram)": "Settings > Fasting Mode (Sunni methods): toggle for the Ashura fast on 9 and 10 Muharram.",
    "Annual: Day of Arafah (9 Dhul-Hijjah)": "Settings > Fasting Mode: toggle for the Day of Arafah fast (9 Dhul-Hijjah).",
    "Annual: First 9 of Dhul-Hijjah": "Settings > Fasting Mode: toggle for fasting the first nine days of Dhul-Hijjah.",
    "Annual: Tasu'a (9 Muharram)": "Settings > Fasting Mode (Shia methods): toggle for the Tasu'a observance on 9 Muharram.",
    "Appearance": "Settings > Display: picker title for light/dark/system appearance.",
    "Approve in Login Items": "macOS Settings > Launch at Login: alert title asking the user to approve the login item in System Settings.",
    "Asr Calculation": "Calculation settings: heading / picker title for the Asr juristic method (Standard vs Hanafi).",
    "Asr Method": "Onboarding calculation step: hidden picker title for the Asr juristic method.",
    "Audio unavailable": "Adhaan banner: shown when the adhaan audio file could not be played.",
    "Auto-detect if I move > 25 km": "Settings > Location: toggle title; re-detect the city on launch when the user has moved more than 25 km.",
    "Auto-enable during Ramadan": "Settings > Fasting Mode: toggle to turn Fasting Mode on automatically during Ramadan.",
    "Back": "Onboarding: button that returns to the previous step.",
    "CLOSE": "Adhaan banner: uppercase button title that dismisses the banner after the adhaan finished.",
    "Calc'd": "Settings > Adjustments table column header: abbreviation of 'Calculated' (time before adjustment). Keep very short.",
    "Calc'd → adj → Final": "Settings > Adjustments: legend explaining the columns (calculated time, adjustment, final time).",
    "Calculation": "Settings sheet: section header for calculation method settings.",
    "Calculation Method": "Calculation settings: heading / picker title for the prayer-time calculation method.",
    "Calculation Settings": "Onboarding calculation step: screen title.",
    "Cancel": "Generic Cancel button (sheets and dialogs).",
    "City": "Location pickers: label / picker title for the city.",
    "Civil": "Settings > Hilal Watch > Hijri Calendar picker option: the civil (arithmetical) Islamic calendar.",
    "Clear all ± minute adjustments and return to calculated times": "Prayer table: tooltip of the Reset adjustments button.",
    "Close": "Generic Close button (About sheet, dialogs).",
    "Computing…": "Hilal Watch: progress label while the visibility map is computed.",
    "Continue": "Onboarding: button that goes to the next step.",
    "Country": "Location pickers: label / picker title for the country.",
    "Crescent visibility follows a characteristic S-shaped band across the globe. Near the equator, the crescent is easier to see due to a more vertical ecliptic. At high latitudes, the crescent is often below the horizon or at a shallow angle, making sighting difficult even when geometrically elongated.": "About Hilal Watch card: body text of 'The S-Curve' section (astronomy explanation).",
    "Criterion": "Hilal Watch: picker title for the crescent-visibility criterion.",
    "Current Location: %@": "Location city picker: first option, the GPS-detected locality; %@ is the locality name.",
    "Current adjustment: %lld minutes": "Prayer row ± buttons, VoiceOver hint: %lld is the current signed minute adjustment.",
    "Current moon phase": "Menu bar popover: VoiceOver label of the moon-phase icon.",
    "Day-before time": "Settings > Fasting Mode: label of the time picker for the night-before reminder.",
    "Decrease %@ adjustment": "Settings > Adjustments row minus button, VoiceOver label: %@ is the prayer name.",
    "Decrease %@ by 1 minute": "Prayer row minus button tooltip: %@ is the prayer name.",
    "Decrease %@ time by 1 minute": "Prayer row minus button VoiceOver label: %@ is the prayer name.",
    "Decrease display size": "Settings > Display size: VoiceOver label of the minus button.",
    "Detect my location": "Settings > Location: button that detects the location via GPS.",
    "Detecting location…": "Location setup: progress label while GPS detection runs.",
    "Different organisations use different angles for Fajr and Isha.": "Calculation settings: explanation under the Calculation Method heading.",
    "Dismiss": "Adhaan banner: tooltip of the close button after playback ended.",
    "Display": "Settings sheet: section header for display options.",
    "Display Size": "Settings > Display: label of the UI scale control.",
    "Display size %lld percent": "Settings > Display size: VoiceOver label of the current scale; %lld is the percentage.",
    "Done": "Generic Done button that closes a sheet.",
    "Easily visible": "Hilal Watch local sighting card: right end of the visibility scale legend.",
    "Enable Fasting Mode": "Settings > Fasting Mode: master toggle.",
    "Export ALL Watch Variants": DEV,
    "Export App Icons": DEV,
    "Export Watch — %@": DEV,
    "Export iOS Icons": DEV,
    "Fasting Mode": "Settings sheet: section header for Fasting Mode.",
    "Fasting is forbidden today": "Fasting banner: shown on days when fasting is prohibited (e.g. Eid).",
    "Final": "Settings > Adjustments table column header: final (adjusted) prayer time.",
    "Friday alone is discouraged. Consider adding Thursday or Saturday.": "Settings > Fasting Mode: warning when only Friday is chosen in the weekly schedule.",
    "Generating…": "Hilal Watch share dialog: Share button title while the image is generated.",
    "GitHub": "About sheet: link to the GitHub project page (product name; not translated).",
    "Have you moved?": "Alert title when the app detects the user is far from the saved city.",
    "Her Majesty's Nautical Almanac Office refinement of Yallop. Same q-value formula with a simplified 4-category scheme reflecting modern photometric estimates.": "About Hilal Watch card: description of the HMNAO criterion.",
    "Hi-res (3072 × 2304)": "Hilal Watch share dialog: toggle for exporting a high-resolution image (pixel size).",
    "Hijri Calendar": "Settings > Hilal Watch: picker title for the Hijri calendar variant.",
    "Hijri day offset: %@%lld": "Settings > Hilal Watch: stepper label; %1$@ is '+' for positive values or empty, %2$lld the day offset (-2…+2).",
    "Hilal Watch": "Name of the Hilal Watch (new-crescent sighting) feature: window title, section and screen headers.",
    "Hilal Watch ›": "Main window: button that opens Hilal Watch (chevron indicates navigation).",
    "Iftar at": "Fasting banner: label before the iftar (fast-breaking, sunset) time.",
    "Iftar lead time: %lld min": "Settings > Fasting Mode: stepper label; %lld minutes before iftar to notify.",
    "Implemented by": "About sheet: label before the developer's name.",
    "Increase %@ adjustment": "Settings > Adjustments row plus button, VoiceOver label: %@ is the prayer name.",
    "Increase %@ by 1 minute": "Prayer row plus button tooltip: %@ is the prayer name.",
    "Increase %@ time by 1 minute": "Prayer row plus button VoiceOver label: %@ is the prayer name.",
    "Increase display size": "Settings > Display size: VoiceOver label of the plus button.",
    "Iqamah": "App name (brand); not translated.",
    "Iqamah is free and open source. If it brings you benefit, please consider donating to a worthy cause in your community — your local mosque, a food bank, or any charity you trust.": "About sheet: charity message body. 'Iqamah' is the app name.",
    "Iqamah v1.6 uses your exact GPS position and authoritative timezone for prayer-time calculations. Re-detect your location now to apply the improvement?": "One-time alert after upgrading to v1.6 (message). 'Iqamah' is the app name.",
    "It looks like you're in %@, about %@ from %@. Switch your prayer-times city?": "'Have you moved?' alert message: %1$@ detected place, %2$@ distance (e.g. '42 km'), %3$@ saved city name.",
    "Ka'bah direction marker": "Qiblah compass: VoiceOver label of the Ka'bah marker on the ring.",
    "Kamal Syed": "About sheet: developer's name; not translated.",
    "Keep current": "Upgrade alert: cancel button that keeps the current city.",
    "Launch at Login": "macOS Settings > Display: toggle title and error alert title for starting the app at login.",
    "Live Activity (Dynamic Island)": "Settings > Hilal Watch (iOS): toggle for the prayer countdown Live Activity.",
    "Loading cities…": "Settings > Location: progress label while the city list loads.",
    "Local Sighting": "Hilal Watch: title of the local crescent sighting card.",
    "Location": "Settings sheet: section header for location settings.",
    "Location Unavailable": "Qiblah sheet: title shown when no location is set.",
    "Location accuracy improved": "One-time alert title after upgrading to v1.6.",
    "Location detected": "Location setup: badge shown after GPS detection when no locality name is known.",
    "Map cells show 2°×2° grid cells. At latitudes above 60°, cells appear stretched due to the Mercator projection — the underlying values remain accurate.": "About Hilal Watch card: footnote about the map grid.",
    "Method": "Settings > Calculation: picker title for the calculation method.",
    "Monthly: Ayyam al-Beed (13–15)": "Settings > Fasting Mode: toggle for the monthly 'white days' fasts (13th-15th of each Hijri month).",
    "Mute": "Main window mute button caption (tap to mute all adhaan).",
    "Mute %@ adhaan": "Per-prayer mute button tooltip / VoiceOver label: %@ is the prayer name.",
    "Mute Adhaan": "Main window mute button tooltip.",
    "Mute all adhaan": "Menu bar popover: tooltip of the global mute button.",
    "Mute all adhaan sounds": "Menu bar popover: VoiceOver label of the global mute button.",
    "NEXT": "Prayer row: small uppercase badge marking the next upcoming prayer.",
    "No adhaan set for %@. Tap to set.": "Prayer row adhaan pill, VoiceOver label when no adhaan is selected: %@ is the prayer name.",
    "No alert for Sunrise. Tap to set.": "Sunrise row alert pill, VoiceOver label when no alert tone is selected.",
    "No upcoming prayer": "Menu bar popover: VoiceOver label of the countdown when there is no next prayer.",
    "Not now": "'Have you moved?' alert: cancel button.",
    "Not visible": "Hilal Watch local sighting card: left end of the visibility scale legend.",
    "Notify me on Hilal Watch evening": "Settings > Hilal Watch: toggle for the crescent-sighting evening notification.",
    "Notify night before fasting day": "Settings > Fasting Mode: toggle for a reminder the evening before a fasting day.",
    "OK": "Generic OK button that dismisses an alert.",
    "On launch, check your current location and offer to switch cities if you've moved.": "Settings > Location: caption under the auto-detect toggle.",
    "On launch, check your current location and prompt to switch cities if you've moved more than 25 kilometers from your saved city.": "Settings > Location: tooltip of the auto-detect toggle.",
    "Open Watch Icons Folder in Finder": DEV,
    "Open main window →": "Menu bar popover footer: button that opens the main window (arrow indicates navigation).",
    "Open settings": "Main window toolbar Settings button VoiceOver label.",
    "Prayer": "Menu bar popover: column header for the prayer name. Shown uppercased.",
    "Prayer mat facing Qiblah direction": "Qiblah compass: VoiceOver label of the prayer-mat image.",
    "Privacy": "About sheet: link to the privacy policy.",
    "Qibla compass": "Qiblah sheet: VoiceOver label of the whole compass.",
    "Qiblah": "Main window toolbar button title: opens the Qiblah direction sheet.",
    "Qiblah Direction": "Qiblah sheet: title.",
    "Qiblah direction": "Main window toolbar Qiblah button tooltip.",
    "Re-detect": "Upgrade alert: button that re-detects the location now.",
    "Receive a notification ~30 min before sunset on the 29th of the Hijri month": "Settings > Hilal Watch: tooltip of the Hilal Watch notification toggle.",
    "Reset": "Settings > Display size: button that resets the UI scale to 100%.",
    "Reset adjustments": "Prayer table: button that clears all per-prayer minute adjustments.",
    "Reset all adjustments": "Settings > Adjustments: button that clears all per-prayer minute adjustments.",
    "Reset display size to default": "Settings > Display size: VoiceOver label of the Reset button.",
    "STOP": "Adhaan banner: uppercase button title that stops the playing adhaan.",
    "Saturday alone is discouraged. Consider adding Friday.": "Settings > Fasting Mode: warning when only Saturday is chosen in the weekly schedule.",
    "Save": "Settings sheet: button that saves changes.",
    "Select Your Location": "Onboarding location step: screen title.",
    "Select a city": "Location city picker: placeholder option when no city is chosen.",
    "Select a country": "Location country picker: placeholder option when no country is chosen.",
    "Select adhaan for %@": "Prayer row adhaan chip picker: heading; %@ is the prayer name.",
    "Select the calculation method used in your region.": "Onboarding calculation step: subtitle.",
    "Send system notifications": "Settings > Fasting Mode: toggle for suhoor/iftar notifications.",
    "Settings": "Settings: toolbar button title / tooltip, sheet title.",
    "Share": "Hilal Watch share dialog: button that shares the map image.",
    "Share Hilal Map": "Hilal Watch: share dialog title / VoiceOver label of the share button.",
    "Shia tradition: commemoration day": "Settings > Fasting Mode (Shia methods): caption under the Tasu'a toggle.",
    "Show Qiblah direction": "Main window toolbar Qiblah button VoiceOver label.",
    "Show Sunnah Times": "Settings > Display: toggle for showing the Sunnah Times section.",
    "Shows prayer countdown in Dynamic Island and on the lock screen all day": "Settings (iOS): tooltip of the Live Activity toggle.",
    "Sound": "Menu bar popover: column header for the per-prayer sound (mute) button. Shown uppercased.",
    "Start Iqamah automatically when you log in": "macOS Settings > Launch at Login: caption. 'Iqamah' is the app name.",
    "Step %lld of %lld": "Onboarding step indicator: %1$lld current step, %2$lld total steps.",
    "Stop": "Prayer row adhaan chip picker: button that stops the adhaan preview.",
    "Stop adhaan": "Adhaan banner: tooltip of the stop button while the adhaan plays.",
    "Suhoor ends": "Fasting banner: label before the suhoor end (Fajr) time.",
    "Suhoor lead time: %lld min": "Settings > Fasting Mode: stepper label; %lld minutes before suhoor ends to notify.",
    "Sunnah Times": "Main window: header of the collapsible Sunnah Times (Tahajjud/Duha) section. Shown uppercased.",
    "Sunnah Times, collapsed. Tap to expand.": "Sunnah Times header, VoiceOver label while collapsed.",
    "Sunnah Times, expanded. Tap to collapse.": "Sunnah Times header, VoiceOver label while expanded.",
    "Sunni Sunnah fast": "Settings > Fasting Mode (Sunni methods): caption under the Ashura toggle.",
    "Sunrise at %@": "Sunrise row VoiceOver label: %@ is the sunrise time.",
    "Support": "About sheet: link to the support page.",
    "Switch": "'Have you moved?' alert: button that switches to the detected city.",
    "TIME FOR PRAYER": "Adhaan banner: uppercase eyebrow title above the prayer name.",
    "Tabular": "Settings > Hilal Watch > Hijri Calendar picker option: the tabular Islamic calendar.",
    "Tahajjud and Duha prayer windows": "Settings > Display: caption under the Show Sunnah Times toggle.",
    "Tap to set adhaan for %@": "Prayer row adhaan pill tooltip when no adhaan is selected: %@ is the prayer name.",
    "The Hanafi school uses a different shadow length calculation.": "Calculation settings: explanation under the Asr Calculation heading.",
    "The S-Curve": "About Hilal Watch card: section title about the S-shaped visibility band.",
    "Time": "Menu bar popover: column header for the prayer time. Shown uppercased.",
    "Time until %@: %@": "Menu bar popover countdown VoiceOver label: %1$@ next prayer name, %2$@ remaining time.",
    "Time until next prayer": "iPad landscape header: VoiceOver label of the countdown timer.",
    "Today · %@": "iPad landscape: section header for today's prayer list; %@ is the Gregorian date.",
    "Tomorrow · %@": "iPad landscape: section header for tomorrow's prayer list; %@ is the Gregorian date.",
    "Try Again": "Location setup: button that retries GPS detection after an error.",
    "Umm Al-Qura": "Settings > Hilal Watch > Hijri Calendar picker option: the Umm al-Qura calendar (Saudi Arabia).",
    "Unmute": "Main window mute button caption (tap to unmute all adhaan).",
    "Unmute %@ adhaan": "Per-prayer mute button tooltip / VoiceOver label while muted: %@ is the prayer name.",
    "Unmute Adhaan": "Main window mute button tooltip while muted.",
    "Unmute all adhaan": "Menu bar popover: tooltip of the global mute button while muted.",
    "Unmute all adhaan sounds": "Menu bar popover: VoiceOver label of the global mute button while muted.",
    "Uses arc of light ARCL and ARCV to compute a q-value. Six categories (A–F) collapsed to A–D. Based on Indian Astronomical Ephemeris tabulations.": "About Hilal Watch card: description of the Yallop criterion (keep ARCL/ARCV/q as symbols).",
    "Uses crescent width W (arcminutes) and arc of vision ARCV. Validated against 737 ICOP observations. Categories A–D based on V = ARCV − f(W).": "About Hilal Watch card: description of the Odeh criterion (keep W/ARCV/V/ICOP as symbols).",
    "Version %@": "About sheet: app version line; %@ is the version, e.g. '1.6 (42)'.",
    "Visibility Scale": "Hilal Watch local sighting card: heading of the A-D visibility scale legend.",
    "Watch Icon Variants — BUG-0068": DEV,
    "We'll use your location to calculate accurate prayer times.": "Onboarding location step: subtitle.",
    "Weekly schedule": "Settings > Fasting Mode: heading above the weekday chips.",
    "e.g. 13:30": "Settings > Display: example caption under the 24-Hour Time toggle when it is on.",
    "e.g. 1:30 PM": "Settings > Display: example caption under the 24-Hour Time toggle when it is off.",
    "from %@": "Qiblah sheet: subtitle under the bearing; %@ is the user's city.",
    "i": DEV,
    "iOS Icons Exported": DEV,
    "until %@ at %@": "Menu bar popover: line under the countdown; %1$@ next prayer name, %2$@ its time.",
    "until next": "iPad landscape header: caption under the countdown timer.",
    "±0": "Settings > Adjustments row: zero adjustment indicator. Not translated.",
    "·": "Separator dot between links; not translated.",
    "إقامة": "App name in Arabic script (brand); not translated.",
    "—": "Em-dash placeholder for a missing value; not translated.",
    "⚠️": "Warning emoji glyph; not translated.",
    "%@ · %@": "Hilal Watch share card (iOS): subtitle, %1$@ evening ('29th Evening'), %2$@ criterion name. Not translated.",
    "29th Evening": "Hilal Watch (iOS): segmented picker option, the 29th evening of the Hijri month.",
    "30th Evening": "Hilal Watch (iOS): segmented picker option, the 30th evening of the Hijri month.",
    "Adhaan: %@. Tap to change.": "Prayer row adhaan pill (iOS), VoiceOver label: %@ is the selected adhaan recording name.",
    "Alert: %@. Tap to change.": "Sunrise row alert pill (iOS), VoiceOver label: %@ is the selected alert tone name.",
    "Calibrated": "visionOS Qibla volume: status shown once the user has set north.",
    "End Adhan": "visionOS adhan immersive space: button that stops the adhan and closes the space.",
    "Evening": "Hilal Watch (iOS): segmented picker title for the 29th/30th evening.",
    "Export Hilal Map": "Hilal Watch (iOS): VoiceOver label of the export (share) toolbar button.",
    "Face North, then tap to set Qibla direction": "visionOS Qibla volume: instruction shown before calibration.",
    "Global Summary": "Hilal Watch (iOS): list section header for the percentage breakdown of visibility categories.",
    "Global Visibility": "Hilal Watch (iOS): list section header above the global crescent visibility map.",
    "Global crescent visibility · %@": "Hilal Watch share card (iOS): footer; %@ is today's date.",
    "Good conditions": "Hilal Watch (iOS): visibility category B label in the global summary list.",
    "Loading…": "iOS tabs: progress label while the saved city is loading.",
    "Mute this prayer": "iOS adhaan chip tray: VoiceOver label of the Mute button.",
    "No adhaan set. Tap to set.": "Prayer row adhaan pill (iOS), VoiceOver label when no adhaan is selected.",
    "No alert set. Tap to set.": "Sunrise row alert pill (iOS), VoiceOver label when no alert tone is selected.",
    "Open Hilal Watch": "Hilal hero card (iOS): VoiceOver label of the Hilal Watch button.",
    "Optical aid": "Hilal Watch share card (iOS): visibility category C label (short form of 'Optical aid needed').",
    "Optical aid needed": "Hilal Watch (iOS): visibility category C label in the global summary list; the crescent needs binoculars or a telescope.",
    "Recalibrate": "visionOS Qibla volume: button that discards the calibration and starts over.",
    "Select a location first": "iOS Qiblah tab: placeholder shown when no city is selected.",
    "Set Qibla Direction": "visionOS Qibla volume: button that captures north and sets the Qibla direction.",
    "Stop preview": "iOS adhaan chip tray: button that stops the sound preview.",
    "Times": "iOS tab bar: title of the prayer times tab.",
    "Unmute this prayer": "iOS adhaan chip tray: VoiceOver label of the Unmute button.",
    "Your Location": "Hilal Watch (iOS): list section header above the local sighting card.",
    "until next prayer": "Hilal hero card (iOS): caption under the countdown timer.",
    "•": "Bullet separator between the prayer countdown and the Hijri date on visionOS; not translated.",
    "🔔 Alert tones": "iOS adhaan chip tray: heading above the alert tone chips (bell emoji prefix). Shown uppercased.",
    "🕌 Adhaan": "iOS adhaan chip tray: heading above the adhaan recording chips (mosque emoji prefix). Shown uppercased.",
    "✅ Exported": DEV,
    "✕": "Close glyph on the adhaan banner; not translated.",
    "📍 %@": "Location setup badge: %@ is the detected locality name (pin emoji prefix).",
    "📍 %@ · %@": "Status menu header: %1$@ city name, %2$@ calculation method short name.",
}

# Per-catalog translator context for extracted keys (9d). Takes precedence over COMMENTS
# in that catalog only, because the same literal can mean different things per target.
W = "Watch Settings tab: "
CATALOG_COMMENTS = {
    "IqamahWidget/Localizable.xcstrings": {
        "%@ at %@": "Lock Screen inline widget: %1$@ next prayer name, %2$@ its time, e.g. 'Asr at 3:42 PM'.",
        "%@ · %@": "macOS large widget footer: %1$@ city name, %2$@ calculation method short name. Not translated.",
        "IQAMAH": "Large widget header: app name (brand) in capitals; not translated.",
        "IQAMAH · %@": "macOS large widget header: app name (brand) · %@ the Hijri date in capitals; not translated.",
        "Iqamah": "Widget gallery name: the app name (brand); not translated.",
        "Next prayer countdown for your location.": "Widget gallery description of the Iqamah widget (iPhone, iPad, Mac).",
    },
    "IqamahLiveActivity/Localizable.xcstrings": {
        "Open Iqamah": "Live Activity, expanded Dynamic Island: hint that tapping opens the app (Iqamah is the brand).",
        "at %@ · %@": "Live Activity, expanded Dynamic Island bottom line: %1$@ next prayer time, %2$@ city name, e.g. 'at 3:42 PM · Toronto'.",
    },
    "IqamahWatchWidget/Localizable.xcstrings": {
        "%@ at %@": "Inline watch complication: %1$@ next prayer name, %2$@ its time, e.g. 'Asr at 3:42 PM'.",
        "%@ · %@": "Rectangular watch complication: %1$@ city name, %2$@ calculation method short name. Not translated.",
        "IQAMAH": "Rectangular watch complication header: app name (brand) in capitals; not translated.",
        "Iqamah": "Watch complication gallery name: the app name (brand); not translated.",
        "Next prayer countdown on your watch face.": "Watch complication gallery description.",
    },
    "IqamahWatch/Localizable.xcstrings": {
        "%@ – %@": "Watch Sunnah Times row: time window, %1$@ start time, %2$@ end time (en dash). Not translated.",
        "%@: %@%lldm": W + "per-prayer adjustment stepper: %1$@ prayer name, %2$@ '+' or empty, %3$lld minutes; 'm' = minutes, e.g. 'Fajr: +2m'.",
        "24-hour time": W + "toggle to show times in 24-hour format.",
        "Adjustments": W + "section header for per-prayer minute adjustments.",
        "All Cities": "Watch city picker: section header above the full city list.",
        "Auto-detect if I move > 25 km": W + "toggle to suggest switching city when the user is more than 25 km from it.",
        "City": "Watch city picker: navigation title and search field prompt.",
        "Configure triggers + reminders on iPhone or Mac": W + "Fasting Mode footnote; detailed options live in the iPhone/Mac app.",
        "Country": "Watch country picker: navigation title and search field prompt.",
        "Current Location": "Watch city picker: section header above the GPS-detected city.",
        "Display": W + "section header for display options.",
        "Enable": W + "Fasting Mode on/off toggle.",
        "Fasting Mode": W + "section header for Fasting Mode.",
        "Hanafi": W + "Asr method option: Hanafi (later Asr).",
        "Have you moved?": "Watch alert title when the watch detects the user is far from the saved city.",
        "Heading unavailable": "Watch Qibla tab: the compass heading cannot be read.",
        "Loading cities…": W + "placeholder while the city list loads.",
        "Location": W + "section header for location settings.",
        "Location needed\nfor Qibla": "Watch Qibla tab when no location is set (two short lines).",
        "Method": W + "picker title for the prayer calculation method.",
        "Not now": "'Have you moved?' watch alert: cancel button.",
        "Notifications": W + "section header for notification settings.",
        "Prayer Times": W + "section header for calculation settings.",
        "Prayer haptics": W + "toggle for prayer-time haptic notifications.",
        "Set City Manually": W + "opens the country → city picker.",
        "Standard": W + "Asr method option: standard (Shafi'i/Maliki/Hanbali) — keep short.",
        "Sunnah": "Watch Sunnah Times screen: navigation title (optional prayers).",
        "Sunnah Times": "Watch prayer list: link to the Sunnah Times (Tahajjud/Duha) screen.",
        "Switch": "'Have you moved?' watch alert: button that switches to the detected city.",
        "Update via GPS": W + "button that sets the location from GPS.",
        "Updating…": W + "GPS button title while the location is being updated.",
        "You appear to be in %@, ~%@ from %@. Switch?": "'Have you moved?' watch alert message: %1$@ detected place, %2$@ distance (e.g. '42 km'), %3$@ saved city name.",
    },
}

CALL = re.compile(
    r'L10n\.string\(\s*"(?P<key>[^"]+)"(?P<args>(?:[^()]|\([^()]*\))*?)'
    r'comment:\s*"(?P<comment>(?:[^"\\]|\\.)*)"\s*\)',
    re.S,
)


def manual_keys(root: pathlib.Path, subdirs=("iqamah",)) -> dict:
    """`L10n.string(…, bundle: .main, comment: …)` keys under `subdirs` → call-site comment."""
    manual = {}
    for sub in subdirs:
        for path in sorted((root / sub).rglob("*.swift")):
            for m in CALL.finditer(path.read_text()):
                if re.search(r"bundle:\s*\.main\b", m.group("args")):
                    manual[m.group("key")] = m.group("comment").replace('\\"', '"')
    return manual


def dump(catalog: dict) -> str:
    return json.dumps(catalog, indent=2, ensure_ascii=False, sort_keys=True).replace('": ', '" : ') + "\n"


def annotate(catalog: dict, manual: dict, manual_en: dict = MANUAL_EN, comments: dict = COMMENTS) -> list:
    """Annotates `catalog` in place; returns keys still lacking a comment.

    Writes only the `en` localization of any entry; other languages are never touched.
    """
    strings = catalog["strings"]
    for key, comment in manual.items():
        entry = strings.setdefault(key, {})
        entry["comment"] = comment
        entry["extractionState"] = "manual"
        locs = entry.setdefault("localizations", {})
        if isinstance(manual_en[key], dict):  # full en localization, e.g. a plural substitution
            locs["en"] = copy.deepcopy(manual_en[key])
            continue
        unit = locs.setdefault("en", {}).setdefault("stringUnit", {})
        unit["value"] = manual_en[key]
        unit.setdefault("state", "translated")

    for key, entry in strings.items():
        if key in manual:
            continue
        if not entry.get("comment") and key in comments:
            entry["comment"] = comments[key]
        if key in NO_TRANSLATE:
            entry["shouldTranslate"] = False
        locs = entry.setdefault("localizations", {})
        if "en" not in locs:
            locs["en"] = {"stringUnit": {"state": "translated", "value": key}}

    return sorted(k for k, e in strings.items() if not e.get("comment"))


def annotate_catalog(root: pathlib.Path, rel: str, subdirs) -> int:
    catalog_path = root / rel
    catalog = json.loads(catalog_path.read_text())
    strings = catalog["strings"]
    manual = manual_keys(root, subdirs)

    missing_en = sorted(k for k in manual if k not in MANUAL_EN)
    if missing_en:
        print(f"{rel}: no English value in MANUAL_EN for:", ", ".join(missing_en), file=sys.stderr)
        return 1

    uncommented = annotate(catalog, manual, comments={**COMMENTS, **CATALOG_COMMENTS.get(rel, {})})
    catalog_path.write_text(dump(catalog))
    if uncommented:
        print(f"{rel}: entries without a comment:", *map(repr, uncommented), sep="\n  ", file=sys.stderr)
        return 1
    print(f"OK: {rel}: {len(strings)} entries ({len(manual)} manual)")
    return 0


def main(argv=None) -> int:
    argv = list(sys.argv[1:] if argv is None else argv)
    only = None
    if "--catalog" in argv:
        i = argv.index("--catalog")
        if i + 1 >= len(argv) or argv[i + 1] not in CATALOGS:
            print("--catalog must be one of:", ", ".join(CATALOGS), file=sys.stderr)
            return 2
        only = argv[i + 1]
        del argv[i:i + 2]
    root = pathlib.Path(argv[0]) if argv else DEFAULT_ROOT
    status = 0
    for rel, subdirs in CATALOGS.items():
        if only and rel != only:
            continue
        if not (root / rel).exists():
            if only:
                print(f"{rel}: not found under {root}", file=sys.stderr)
                return 1
            continue
        status |= annotate_catalog(root, rel, subdirs)
    return status


if __name__ == "__main__":
    sys.exit(main())
