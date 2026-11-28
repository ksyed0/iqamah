# String inventory (ENH-0019 Step 0)

Catalog: `Packages/IqamahCore/Sources/IqamahCore/Resources/Localizable.xcstrings`. Sub-tasks 9b-9d append rows.

| key | English | file | sub-task |
|---|---|---|---|
| `asr.method.hanafi` | Hanafi | CalculationMethod.swift | 9a |
| `asr.method.standard` | Standard (Shafi'i/Maliki/Hanbali) | CalculationMethod.swift | 9a |
| `calc.method.egypt.name` | Egyptian General Authority of Survey | CalculationMethod.swift | 9a |
| `calc.method.egypt.short` | Egyptian | CalculationMethod.swift | 9a |
| `calc.method.isna.name` | Islamic Society of North America (ISNA) | CalculationMethod.swift | 9a |
| `calc.method.isna.short` | ISNA | CalculationMethod.swift | 9a |
| `calc.method.jafari.name` | Ja'fari (Shia outside Iran) | CalculationMethod.swift | 9a |
| `calc.method.jafari.short` | Ja'fari | CalculationMethod.swift | 9a |
| `calc.method.karachi.name` | University of Islamic Sciences, Karachi | CalculationMethod.swift | 9a |
| `calc.method.karachi.short` | Karachi | CalculationMethod.swift | 9a |
| `calc.method.mwl.name` | Muslim World League | CalculationMethod.swift | 9a |
| `calc.method.mwl.short` | MWL | CalculationMethod.swift | 9a |
| `calc.method.tehran.name` | Institute of Geophysics, University of Tehran | CalculationMethod.swift | 9a |
| `calc.method.tehran.short` | Tehran | CalculationMethod.swift | 9a |
| `calc.method.ummAlQura.name` | Umm Al-Qura University, Makkah | CalculationMethod.swift | 9a |
| `calc.method.ummAlQura.short` | Umm Al-Qura | CalculationMethod.swift | 9a |
| `calc.recommendedFor` | Recommended for %@ | CalculationMethod.swift | 9a |
| `fasting.label.iftar` | Iftar | FastingLabelFormatter.swift | 9a |
| `fasting.label.suhoor` | Suhoor | FastingLabelFormatter.swift | 9a |
| `fasting.prohibited.eidAlAdha` | Eid al-Adha | FastingMode.swift | 9a |
| `fasting.prohibited.eidAlFitr` | Eid al-Fitr | FastingMode.swift | 9a |
| `fasting.prohibited.tashriq11` | 11 Dhul-Hijjah (Tashriq) | FastingMode.swift | 9a |
| `fasting.prohibited.tashriq12` | 12 Dhul-Hijjah (Tashriq) | FastingMode.swift | 9a |
| `fasting.prohibited.tashriq13` | 13 Dhul-Hijjah (Tashriq) | FastingMode.swift | 9a |
| `hilal.visibility.A` | Easily visible | VisibilityCriterion.swift | 9a |
| `hilal.visibility.B` | Visible under good conditions | VisibilityCriterion.swift | 9a |
| `hilal.visibility.C` | May need optical aid | VisibilityCriterion.swift | 9a |
| `hilal.visibility.D` | Not visible | VisibilityCriterion.swift | 9a |
| `notification.fasting.iftar.body` | Iftar in %lld min | FastingNotificationPlanner.swift | 9a |
| `notification.fasting.iftar.bodyWithTime` | Iftar in %1$lld min — Maghrib at %2$@ | FastingNotificationPlanner.swift | 9a |
| `notification.fasting.iftar.title` | %@ Iftar approaches | FastingNotificationPlanner.swift | 9a |
| `notification.fasting.ramadanTomorrow.body` | First Suhoor begins tonight | FastingNotificationPlanner.swift | 9a |
| `notification.fasting.ramadanTomorrow.title` | 🌙 Ramadan begins tomorrow | FastingNotificationPlanner.swift | 9a |
| `notification.fasting.suhoor.body` | Suhoor ends in %lld min | FastingNotificationPlanner.swift | 9a |
| `notification.fasting.suhoor.bodyWithTime` | Suhoor ends in %1$lld min — Fajr at %2$@ | FastingNotificationPlanner.swift | 9a |
| `notification.fasting.suhoor.title` | %@ Suhoor reminder | FastingNotificationPlanner.swift | 9a |
| `notification.fasting.tomorrow.body` | Suhoor preparations begin tonight | FastingNotificationPlanner.swift | 9a |
| `notification.fasting.tomorrow.title` | 🕗 Fasting tomorrow | FastingNotificationPlanner.swift | 9a |
| `notification.hilal.body` | Look for the crescent moon ~30 minutes after sunset. | HilalNotificationScheduler.swift | 9a |
| `notification.hilal.title` | Hilal Watch Tonight | HilalNotificationScheduler.swift | 9a |
| `notification.prayerTime.body` | It is time for %@ | AppDelegate.swift, NotificationScheduler.swift | 9a |
| `notification.prayerTime.watchTitle` | Time for %@ | WatchNotificationScheduler.swift | 9a |
| `prayer.asr` | Asr | PrayerID+DisplayName.swift | 9a |
| `prayer.dhuhr` | Dhuhr | PrayerID+DisplayName.swift | 9a |
| `prayer.duha` | Duha | PrayerID+DisplayName.swift | 9a |
| `prayer.fajr` | Fajr | PrayerID+DisplayName.swift | 9a |
| `prayer.isha` | Isha | PrayerID+DisplayName.swift | 9a |
| `prayer.maghrib` | Maghrib | PrayerID+DisplayName.swift | 9a |
| `prayer.sunrise` | Sunrise | PrayerID+DisplayName.swift | 9a |
| `prayer.tahajjud` | Tahajjud | PrayerID+DisplayName.swift | 9a |
| `settings.language.title` | Language | (Task 8 placeholder; used by 9b-9c views) | 8 |
| `settings.language.system` | System Language | (Task 8 placeholder; used by 9b-9c views) | 8 |


## 9b — app catalog (`iqamah/Localizable.xcstrings`, macOS + iOS app targets)

Extracted keys are the English text itself (SwiftUI `LocalizedStringKey` literals, synced from
`.stringsdata` with `xcstringstool sync`); dotted keys are manual `L10n.string(…, bundle: .main)`
keys. Long keys/values are truncated here with "…". Re-annotate with
`scripts/i18n/annotate_app_catalog.py`.

| key | English | file | sub-task |
|---|---|---|---|
| `` |  | HilalWatchView.swift | 9b |
| `%@ adjustment: %lld minutes` | %1$@ adjustment: %2$#@minutes@ (plural: %arg minutes) | SettingsSheetView.swift | 9b |
| `%@ · finished` | %@ · finished | AdhaanBannerView.swift | 9b |
| `%@ · playing` | %@ · playing | AdhaanBannerView.swift | 9b |
| `%@ – %@` | %1$@ – %2$@ | PrayerTimesComponents.swift | 9b |
| `%@, %@. Window: %@ to %@` | %1$@, %2$@. Window: %3$@ to %4$@ | PrayerTimesComponents.swift | 9b |
| `%@: %@, %@` | %1$@: %2$@, %3$@ | QiblahView.swift | 9b |
| `%lld` | %lld | PrayerTimesComponents.swift, SettingsSheetView.swift | 9b |
| `%lld minute adjustment` | %#@minutes@ adjustment (plural: %arg minute) | PrayerTimesComponents.swift | 9b |
| `%lld%%` | %lld%% | SettingsSheetView.swift | 9b |
| `+%lld` | +%lld | PrayerTimesComponents.swift, SettingsSheetView.swift | 9b |
| `24-Hour Time` | 24-Hour Time | SettingsSheetView.swift | 9b |
| `29th` | 29th | HilalWatchView.swift | 9b |
| `30th` | 30th | HilalWatchView.swift | 9b |
| `A Free App for the Community` | A Free App for the Community | AboutView.swift | 9b |
| `A valid location is required to calculate the Qiblah direction.` | A valid location is required to calculate the Qiblah direction. | QiblahView.swift | 9b |
| `About` | About | PrayerTimesView.swift | 9b |
| `About Hilal Watch` | About Hilal Watch | AboutHilalWatchCard.swift, HilalWatchView.swift | 9b |
| `About Iqamah` | About Iqamah | PrayerTimesView.swift | 9b |
| `Adhaan for %@: %@. Tap to change.` | Adhaan for %1$@: %2$@. Tap to change. | PrayerTimesComponents.swift | 9b |
| `Adhaan muted — tap to unmute` | Adhaan muted — tap to unmute | PrayerTimesView.swift | 9b |
| `Adhaan on — tap to mute` | Adhaan on — tap to mute | PrayerTimesView.swift | 9b |
| `Adhaan: %@ — tap to change` | Adhaan: %@ — tap to change | PrayerTimesComponents.swift | 9b |
| `Adj` | Adj | SettingsSheetView.swift | 9b |
| `Adjustments` | Adjustments | SettingsSheetView.swift | 9b |
| `Alert for Sunrise: %@. Tap to change.` | Alert for Sunrise: %@. Tap to change. | PrayerTimesComponents.swift | 9b |
| `Alert tone` | Alert tone | PrayerTimesComponents.swift | 9b |
| `All sounds` | All sounds | MenuBarPopoverView.swift | 9b |
| `Annual: 15 Sha'ban — Laylat al-Bara'ah` | Annual: 15 Sha'ban — Laylat al-Bara'ah | FastingModeSection.swift | 9b |
| `Annual: 27 Rajab — Mab'ath an-Nabi` | Annual: 27 Rajab — Mab'ath an-Nabi | FastingModeSection.swift | 9b |
| `Annual: 6 days of Shawwal` | Annual: 6 days of Shawwal | FastingModeSection.swift | 9b |
| `Annual: Ashura (9+10 Muharram)` | Annual: Ashura (9+10 Muharram) | FastingModeSection.swift | 9b |
| `Annual: Day of Arafah (9 Dhul-Hijjah)` | Annual: Day of Arafah (9 Dhul-Hijjah) | FastingModeSection.swift | 9b |
| `Annual: First 9 of Dhul-Hijjah` | Annual: First 9 of Dhul-Hijjah | FastingModeSection.swift | 9b |
| `Annual: Tasu'a (9 Muharram)` | Annual: Tasu'a (9 Muharram) | FastingModeSection.swift | 9b |
| `Appearance` | Appearance | SettingsSheetView.swift | 9b |
| `Approve in Login Items` | Approve in Login Items | SettingsSheetView.swift | 9b |
| `Asr Calculation` | Asr Calculation | CalculationMethodView.swift, SettingsSheetView.swift | 9b |
| `Asr Method` | Asr Method | CalculationMethodView.swift | 9b |
| `Audio unavailable` | Audio unavailable | AdhaanBannerView.swift | 9b |
| `Auto-detect if I move > 25 km` | Auto-detect if I move > 25 km | AutoDetectMoveToggle.swift | 9b |
| `Auto-enable during Ramadan` | Auto-enable during Ramadan | FastingModeSection.swift | 9b |
| `Back` | Back | CalculationMethodView.swift, LocationSetupView.swift | 9b |
| `CLOSE` | CLOSE | AdhaanBannerView.swift | 9b |
| `Calc'd` | Calc'd | SettingsSheetView.swift | 9b |
| `Calc'd → adj → Final` | Calc'd → adj → Final | SettingsSheetView.swift | 9b |
| `Calculation` | Calculation | SettingsSheetView.swift | 9b |
| `Calculation Method` | Calculation Method | CalculationMethodView.swift | 9b |
| `Calculation Settings` | Calculation Settings | CalculationMethodView.swift | 9b |
| `Cancel` | Cancel | HilalShareSheet.swift, SettingsSheetView.swift | 9b |
| `City` | City | LocationSetupView.swift, SettingsSheetView.swift | 9b |
| `Civil` | Civil | SettingsSheetView.swift | 9b |
| `Clear all ± minute adjustments and return to calculated times` | Clear all ± minute adjustments and return to calculated times | PrayerTimesComponents.swift | 9b |
| `Close` | Close | AboutView.swift, ContentView.swift | 9b |
| `Computing…` | Computing… | HilalWatchView.swift | 9b |
| `Continue` | Continue | CalculationMethodView.swift, LocationSetupView.swift | 9b |
| `Country` | Country | LocationSetupView.swift, SettingsSheetView.swift | 9b |
| `Crescent visibility follows a characteristic S-shaped band across the globe. …` | Crescent visibility follows a characteristic S-shaped band across the globe. … | AboutHilalWatchCard.swift | 9b |
| `Criterion` | Criterion | HilalCriterionPicker.swift | 9b |
| `Current Location: %@` | Current Location: %@ | LocationSetupView.swift, SettingsSheetView.swift | 9b |
| `Current adjustment: %lld minutes` | Current adjustment: %#@minutes@ (plural: %arg minutes) | PrayerTimesComponents.swift | 9b |
| `Current moon phase` | Current moon phase | MenuBarPopoverView.swift | 9b |
| `Day-before time` | Day-before time | FastingModeSection.swift | 9b |
| `Decrease %@ adjustment` | Decrease %@ adjustment | SettingsSheetView.swift | 9b |
| `Decrease %@ by 1 minute` | Decrease %@ by 1 minute | PrayerTimesComponents.swift | 9b |
| `Decrease %@ time by 1 minute` | Decrease %@ time by 1 minute | PrayerTimesComponents.swift | 9b |
| `Decrease display size` | Decrease display size | SettingsSheetView.swift | 9b |
| `Detect my location` | Detect my location | SettingsSheetView.swift | 9b |
| `Detecting location…` | Detecting location… | LocationSetupView.swift | 9b |
| `Different organisations use different angles for Fajr and Isha.` | Different organisations use different angles for Fajr and Isha. | CalculationMethodView.swift | 9b |
| `Dismiss` | Dismiss | AdhaanBannerView.swift | 9b |
| `Display` | Display | SettingsSheetView.swift | 9b |
| `Display Size` | Display Size | SettingsSheetView.swift | 9b |
| `Display size %lld percent` | Display size %lld percent | SettingsSheetView.swift | 9b |
| `Done` | Done | QiblahView.swift | 9b |
| `Easily visible` | Easily visible | LocalSightingCardView.swift | 9b |
| `Enable Fasting Mode` | Enable Fasting Mode | FastingModeSection.swift | 9b |
| `Export ALL Watch Variants` | Export ALL Watch Variants | ContentView.swift | 9b |
| `Export App Icons` | Export App Icons | ContentView.swift | 9b |
| `Export Watch — %@` | Export Watch — %@ | ContentView.swift | 9b |
| `Export iOS Icons` | Export iOS Icons | ContentView.swift | 9b |
| `Fasting Mode` | Fasting Mode | FastingModeSection.swift | 9b |
| `Fasting is forbidden today` | Fasting is forbidden today | FastingBanner.swift | 9b |
| `Final` | Final | SettingsSheetView.swift | 9b |
| `Friday alone is discouraged. Consider adding Thursday or Saturday.` | Friday alone is discouraged. Consider adding Thursday or Saturday. | FastingModeSection.swift | 9b |
| `Generating…` | Generating… | HilalShareSheet.swift | 9b |
| `GitHub` | GitHub | AboutView.swift | 9b |
| `Have you moved?` | Have you moved? | ContentView.swift | 9b |
| `Her Majesty's Nautical Almanac Office refinement of Yallop. Same q-value form…` | Her Majesty's Nautical Almanac Office refinement of Yallop. Same q-value form… | AboutHilalWatchCard.swift | 9b |
| `Hi-res (3072 × 2304)` | Hi-res (3072 × 2304) | HilalShareSheet.swift | 9b |
| `Hijri Calendar` | Hijri Calendar | SettingsSheetView.swift | 9b |
| `Hijri day offset: %@%lld` | Hijri day offset: %1$@%2$lld | SettingsSheetView.swift | 9b |
| `Hilal Watch` | Hilal Watch | AppDelegate.swift, HilalWatchView.swift, SettingsSheetView.swift, iqamahApp.swift | 9b |
| `Hilal Watch ›` | Hilal Watch › | PrayerTimesView.swift | 9b |
| `Iftar at` | Iftar at | FastingBanner.swift | 9b |
| `Iftar lead time: %lld min` | Iftar lead time: %lld min | FastingModeSection.swift | 9b |
| `Implemented by` | Implemented by | AboutView.swift | 9b |
| `Increase %@ adjustment` | Increase %@ adjustment | SettingsSheetView.swift | 9b |
| `Increase %@ by 1 minute` | Increase %@ by 1 minute | PrayerTimesComponents.swift | 9b |
| `Increase %@ time by 1 minute` | Increase %@ time by 1 minute | PrayerTimesComponents.swift | 9b |
| `Increase display size` | Increase display size | SettingsSheetView.swift | 9b |
| `Iqamah` | Iqamah | AboutView.swift, AppDelegate.swift, PrayerTimesView.swift | 9b |
| `Iqamah is free and open source. If it brings you benefit, please consider don…` | Iqamah is free and open source. If it brings you benefit, please consider don… | AboutView.swift | 9b |
| `Iqamah v1.6 uses your exact GPS position and authoritative timezone for praye…` | Iqamah v1.6 uses your exact GPS position and authoritative timezone for praye… | ContentView.swift | 9b |
| `It looks like you're in %@, about %@ from %@. Switch your prayer-times city?` | It looks like you're in %1$@, about %2$@ from %3$@. Switch your prayer-times … | ContentView.swift | 9b |
| `Ka'bah direction marker` | Ka'bah direction marker | QiblahView.swift | 9b |
| `Kamal Syed` | Kamal Syed | AboutView.swift | 9b |
| `Keep current` | Keep current | ContentView.swift | 9b |
| `Launch at Login` | Launch at Login | SettingsSheetView.swift | 9b |
| `Live Activity (Dynamic Island)` | Live Activity (Dynamic Island) | SettingsSheetView.swift | 9b |
| `Loading cities…` | Loading cities… | SettingsSheetView.swift | 9b |
| `Local Sighting` | Local Sighting | LocalSightingCardView.swift | 9b |
| `Location` | Location | SettingsSheetView.swift | 9b |
| `Location Unavailable` | Location Unavailable | QiblahView.swift | 9b |
| `Location accuracy improved` | Location accuracy improved | ContentView.swift | 9b |
| `Location detected` | Location detected | LocationSetupView.swift | 9b |
| `Map cells show 2°×2° grid cells. At latitudes above 60°, cells appear stretch…` | Map cells show 2°×2° grid cells. At latitudes above 60°, cells appear stretch… | AboutHilalWatchCard.swift | 9b |
| `Method` | Method | SettingsSheetView.swift | 9b |
| `Monthly: Ayyam al-Beed (13–15)` | Monthly: Ayyam al-Beed (13–15) | FastingModeSection.swift | 9b |
| `Mute` | Mute | PrayerTimesView.swift | 9b |
| `Mute %@ adhaan` | Mute %@ adhaan | MenuBarPopoverView.swift, PrayerTimesComponents.swift | 9b |
| `Mute Adhaan` | Mute Adhaan | PrayerTimesView.swift | 9b |
| `Mute all adhaan` | Mute all adhaan | MenuBarPopoverView.swift | 9b |
| `Mute all adhaan sounds` | Mute all adhaan sounds | MenuBarPopoverView.swift | 9b |
| `NEXT` | NEXT | PrayerTimesComponents.swift | 9b |
| `No adhaan set for %@. Tap to set.` | No adhaan set for %@. Tap to set. | PrayerTimesComponents.swift | 9b |
| `No alert for Sunrise. Tap to set.` | No alert for Sunrise. Tap to set. | PrayerTimesComponents.swift | 9b |
| `No upcoming prayer` | No upcoming prayer | MenuBarPopoverView.swift | 9b |
| `Not now` | Not now | ContentView.swift | 9b |
| `Not visible` | Not visible | LocalSightingCardView.swift | 9b |
| `Notify me on Hilal Watch evening` | Notify me on Hilal Watch evening | SettingsSheetView.swift | 9b |
| `Notify night before fasting day` | Notify night before fasting day | FastingModeSection.swift | 9b |
| `OK` | OK | SettingsSheetView.swift | 9b |
| `On launch, check your current location and offer to switch cities if you've m…` | On launch, check your current location and offer to switch cities if you've m… | AutoDetectMoveToggle.swift | 9b |
| `On launch, check your current location and prompt to switch cities if you've …` | On launch, check your current location and prompt to switch cities if you've … | AutoDetectMoveToggle.swift | 9b |
| `Open Watch Icons Folder in Finder` | Open Watch Icons Folder in Finder | ContentView.swift | 9b |
| `Open main window →` | Open main window → | MenuBarPopoverView.swift | 9b |
| `Open settings` | Open settings | PrayerTimesView.swift | 9b |
| `Prayer` | Prayer | MenuBarPopoverView.swift, SettingsSheetView.swift | 9b |
| `Prayer mat facing Qiblah direction` | Prayer mat facing Qiblah direction | QiblahView.swift | 9b |
| `Privacy` | Privacy | AboutView.swift | 9b |
| `Qibla compass` | Qibla compass | QiblahView.swift | 9b |
| `Qiblah` | Qiblah | PrayerTimesView.swift | 9b |
| `Qiblah Direction` | Qiblah Direction | QiblahView.swift | 9b |
| `Qiblah direction` | Qiblah direction | PrayerTimesView.swift | 9b |
| `Re-detect` | Re-detect | ContentView.swift | 9b |
| `Receive a notification ~30 min before sunset on the 29th of the Hijri month` | Receive a notification ~30 min before sunset on the 29th of the Hijri month | SettingsSheetView.swift | 9b |
| `Reset` | Reset | SettingsSheetView.swift | 9b |
| `Reset adjustments` | Reset adjustments | PrayerTimesComponents.swift | 9b |
| `Reset all adjustments` | Reset all adjustments | SettingsSheetView.swift | 9b |
| `Reset display size to default` | Reset display size to default | SettingsSheetView.swift | 9b |
| `STOP` | STOP | AdhaanBannerView.swift | 9b |
| `Saturday alone is discouraged. Consider adding Friday.` | Saturday alone is discouraged. Consider adding Friday. | FastingModeSection.swift | 9b |
| `Save` | Save | SettingsSheetView.swift | 9b |
| `Select Your Location` | Select Your Location | LocationSetupView.swift | 9b |
| `Select a city` | Select a city | LocationSetupView.swift, SettingsSheetView.swift | 9b |
| `Select a country` | Select a country | LocationSetupView.swift, SettingsSheetView.swift | 9b |
| `Select adhaan for %@` | Select adhaan for %@ | PrayerTimesComponents.swift | 9b |
| `Select the calculation method used in your region.` | Select the calculation method used in your region. | CalculationMethodView.swift | 9b |
| `Send system notifications` | Send system notifications | FastingModeSection.swift | 9b |
| `Settings` | Settings | PrayerTimesView.swift, SettingsSheetView.swift | 9b |
| `Share` | Share | HilalShareSheet.swift | 9b |
| `Share Hilal Map` | Share Hilal Map | HilalShareSheet.swift, HilalWatchView.swift | 9b |
| `Shia tradition: commemoration day` | Shia tradition: commemoration day | FastingModeSection.swift | 9b |
| `Show Qiblah direction` | Show Qiblah direction | PrayerTimesView.swift | 9b |
| `Show Sunnah Times` | Show Sunnah Times | SettingsSheetView.swift | 9b |
| `Shows prayer countdown in Dynamic Island and on the lock screen all day` | Shows prayer countdown in Dynamic Island and on the lock screen all day | SettingsSheetView.swift | 9b |
| `Sound` | Sound | MenuBarPopoverView.swift | 9b |
| `Start Iqamah automatically when you log in` | Start Iqamah automatically when you log in | SettingsSheetView.swift | 9b |
| `Step %lld of %lld` | Step %1$lld of %2$lld | StepIndicatorView.swift | 9b |
| `Stop` | Stop | PrayerTimesComponents.swift | 9b |
| `Stop adhaan` | Stop adhaan | AdhaanBannerView.swift | 9b |
| `Suhoor ends` | Suhoor ends | FastingBanner.swift | 9b |
| `Suhoor lead time: %lld min` | Suhoor lead time: %lld min | FastingModeSection.swift | 9b |
| `Sunnah Times` | Sunnah Times | PrayerTimesComponents.swift | 9b |
| `Sunnah Times, collapsed. Tap to expand.` | Sunnah Times, collapsed. Tap to expand. | PrayerTimesComponents.swift | 9b |
| `Sunnah Times, expanded. Tap to collapse.` | Sunnah Times, expanded. Tap to collapse. | PrayerTimesComponents.swift | 9b |
| `Sunni Sunnah fast` | Sunni Sunnah fast | FastingModeSection.swift | 9b |
| `Sunrise at %@` | Sunrise at %@ | PrayerTimesComponents.swift | 9b |
| `Support` | Support | AboutView.swift | 9b |
| `Switch` | Switch | ContentView.swift | 9b |
| `TIME FOR PRAYER` | TIME FOR PRAYER | AdhaanBannerView.swift | 9b |
| `Tabular` | Tabular | SettingsSheetView.swift | 9b |
| `Tahajjud and Duha prayer windows` | Tahajjud and Duha prayer windows | SettingsSheetView.swift | 9b |
| `Tap to set adhaan for %@` | Tap to set adhaan for %@ | PrayerTimesComponents.swift | 9b |
| `The Hanafi school uses a different shadow length calculation.` | The Hanafi school uses a different shadow length calculation. | CalculationMethodView.swift | 9b |
| `The S-Curve` | The S-Curve | AboutHilalWatchCard.swift | 9b |
| `Time` | Time | MenuBarPopoverView.swift | 9b |
| `Time until %@: %@` | Time until %1$@: %2$@ | MenuBarPopoverView.swift | 9b |
| `Time until next prayer` | Time until next prayer | PrayerTimesView.swift | 9b |
| `Today · %@` | Today · %@ | PrayerTimesView.swift | 9b |
| `Tomorrow · %@` | Tomorrow · %@ | PrayerTimesView.swift | 9b |
| `Try Again` | Try Again | LocationSetupView.swift | 9b |
| `Umm Al-Qura` | Umm Al-Qura | SettingsSheetView.swift | 9b |
| `Unmute` | Unmute | PrayerTimesView.swift | 9b |
| `Unmute %@ adhaan` | Unmute %@ adhaan | MenuBarPopoverView.swift, PrayerTimesComponents.swift | 9b |
| `Unmute Adhaan` | Unmute Adhaan | PrayerTimesView.swift | 9b |
| `Unmute all adhaan` | Unmute all adhaan | MenuBarPopoverView.swift | 9b |
| `Unmute all adhaan sounds` | Unmute all adhaan sounds | MenuBarPopoverView.swift | 9b |
| `Uses arc of light ARCL and ARCV to compute a q-value. Six categories (A–F) co…` | Uses arc of light ARCL and ARCV to compute a q-value. Six categories (A–F) co… | AboutHilalWatchCard.swift | 9b |
| `Uses crescent width W (arcminutes) and arc of vision ARCV. Validated against …` | Uses crescent width W (arcminutes) and arc of vision ARCV. Validated against … | AboutHilalWatchCard.swift | 9b |
| `Version %@` | Version %@ | AboutView.swift | 9b |
| `Visibility Scale` | Visibility Scale | LocalSightingCardView.swift | 9b |
| `Watch Icon Variants — BUG-0068` | Watch Icon Variants — BUG-0068 | ContentView.swift | 9b |
| `We'll use your location to calculate accurate prayer times.` | We'll use your location to calculate accurate prayer times. | LocationSetupView.swift | 9b |
| `Weekly schedule` | Weekly schedule | FastingModeSection.swift | 9b |
| `adhaan.option.noAdhaan` | No adhaan | PrayerTimesComponents.swift | 9b |
| `adhaan.option.noAlert` | No alert | PrayerTimesComponents.swift | 9b |
| `banner.arc.maghribShort` | Mghrb | AdhaanBannerView.swift | 9b |
| `compass.E` | E | QiblahView.swift | 9b |
| `compass.N` | N | QiblahView.swift | 9b |
| `compass.NE` | NE | QiblahView.swift | 9b |
| `compass.NW` | NW | QiblahView.swift | 9b |
| `compass.S` | S | QiblahView.swift | 9b |
| `compass.SE` | SE | QiblahView.swift | 9b |
| `compass.SW` | SW | QiblahView.swift | 9b |
| `compass.W` | W | QiblahView.swift | 9b |
| `e.g. 13:30` | e.g. 13:30 | SettingsSheetView.swift | 9b |
| `e.g. 1:30 PM` | e.g. 1:30 PM | SettingsSheetView.swift | 9b |
| `from %@` | from %@ | QiblahView.swift | 9b |
| `hilal.criterion.hmnao` | HMNAO | HilalCriterionPicker.swift | 9b |
| `hilal.criterion.odeh` | Odeh | HilalCriterionPicker.swift | 9b |
| `hilal.criterion.yallop` | Yallop | HilalCriterionPicker.swift | 9b |
| `hilal.monthLabel` | %@ — Confirms start of next Hijri month | HilalWatchView.swift | 9b |
| `hilal.picker.criterion` | Criterion | HilalWatchView.swift | 9b |
| `hilal.picker.evening` | Evening | HilalWatchView.swift | 9b |
| `hilal.share.encodeFailed` | Could not encode image. | HilalShareSheet.swift | 9b |
| `hilal.share.snapshotFailed` | Could not generate map snapshot. | HilalShareSheet.swift | 9b |
| `hilal.sighting.arcl` | Arc of Light | LocalSightingCardView.swift | 9b |
| `hilal.sighting.arcv` | Arc of Vision | LocalSightingCardView.swift | 9b |
| `hilal.sighting.width` | Crescent Width | LocalSightingCardView.swift | 9b |
| `i` | i | ContentView.swift | 9b |
| `iOS Icons Exported` | iOS Icons Exported | ContentView.swift | 9b |
| `main.hilalWatchTonight` | Hilal Watch tonight | PrayerTimesView.swift | 9b |
| `menu.about` | About Iqamah | AppDelegate.swift | 9b |
| `menu.moonSighting` | Moon Sighting… | AppDelegate.swift | 9b |
| `menu.openMainWindow` | Open Main Window | AppDelegate.swift | 9b |
| `menu.quit` | Quit Iqamah | AppDelegate.swift | 9b |
| `menu.settings` | Settings | AppDelegate.swift | 9b |
| `moon.phase.a11y` | %1$@, %2$#@days@ (plural: %arg days old) | PrayerTimesView.swift | 9b |
| `moon.phase.firstQuarter` | First Quarter | PrayerTimesView.swift | 9b |
| `moon.phase.fullMoon` | Full Moon | PrayerTimesView.swift | 9b |
| `moon.phase.lastQuarter` | Last Quarter | PrayerTimesView.swift | 9b |
| `moon.phase.newMoon` | New Moon | PrayerTimesView.swift | 9b |
| `moon.phase.waningCrescent` | Waning Crescent | PrayerTimesView.swift | 9b |
| `moon.phase.waningGibbous` | Waning Gibbous | PrayerTimesView.swift | 9b |
| `moon.phase.waxingCrescent` | Waxing Crescent | PrayerTimesView.swift | 9b |
| `moon.phase.waxingGibbous` | Waxing Gibbous | PrayerTimesView.swift | 9b |
| `moveAlert.currentLocationFallback` | your current location | ContentView.swift | 9b |
| `popover.moon.firstQuarter` | 1st Qtr | MenuBarPopoverView.swift | 9b |
| `popover.moon.full` | Full | MenuBarPopoverView.swift | 9b |
| `popover.moon.lastQuarter` | 3rd Qtr | MenuBarPopoverView.swift | 9b |
| `popover.moon.new` | New | MenuBarPopoverView.swift | 9b |
| `popover.moon.waning` | Waning | MenuBarPopoverView.swift | 9b |
| `popover.moon.waxing` | Waxing | MenuBarPopoverView.swift | 9b |
| `prayerRow.a11y.adjusted` | adjusted %lld min | PrayerTimesComponents.swift | 9b |
| `prayerRow.a11y.atTime` | %1$@ at %2$@ | PrayerTimesComponents.swift | 9b |
| `prayerRow.a11y.muted` | muted | PrayerTimesComponents.swift | 9b |
| `prayerRow.a11y.nextPrayer` | next prayer | PrayerTimesComponents.swift | 9b |
| `qiblah.panel.bearing` | Bearing | QiblahView.swift | 9b |
| `qiblah.panel.from` | From | QiblahView.swift | 9b |
| `qiblah.panel.makkah` | Makkah al-Mukarramah | QiblahView.swift | 9b |
| `qiblah.panel.to` | To | QiblahView.swift | 9b |
| `settings.launchAtLogin.approvalInfo` | Iqamah is asking to launch at login. Please approve in System Settings → Gene… | SettingsSheetView.swift | 9b |
| `settings.launchAtLogin.error` | Couldn't enable start at login: %@. Try opening System Settings → General → L… | SettingsSheetView.swift | 9b |
| `settings.location.unavailable` | Location unavailable — select city manually | SettingsSheetView.swift | 9b |
| `sunnah.duha.subtitle` | Morning Prayer | PrayerTimesComponents.swift | 9b |
| `sunnah.tahajjud.subtitle` | Night Prayer | PrayerTimesComponents.swift | 9b |
| `until %@ at %@` | until %1$@ at %2$@ | MenuBarPopoverView.swift | 9b |
| `until next` | until next | PrayerTimesView.swift | 9b |
| `±0` | ±0 | SettingsSheetView.swift | 9b |
| `·` | · | AboutView.swift | 9b |
| `إقامة` | إقامة | AboutView.swift, SplashScreenView.swift | 9b |
| `—` | — | SettingsSheetView.swift | 9b |
| `⚠️` | ⚠️ | FastingBanner.swift | 9b |
| `✅ Exported` | ✅ Exported | ContentView.swift | 9b |
| `✕` | ✕ | AdhaanBannerView.swift | 9b |
| `📍 %@` | 📍 %@ | LocationSetupView.swift | 9b |
| `📍 %@ · %@` | 📍 %1$@ · %2$@ | AppDelegate.swift | 9b |

Core catalog additions in 9b:

| key | English | file | sub-task |
|---|---|---|---|
| `appearance.dark` | Dark | SettingsManager.swift | 9b |
| `appearance.light` | Light | SettingsManager.swift | 9b |
| `appearance.system` | System | SettingsManager.swift | 9b |


## 9c — iOS and visionOS views (`iqamah/Localizable.xcstrings`)

New keys only; keys already added in 9b and reused by iOS views (e.g. `adhaan.option.noAdhaan`,
`adhaan.option.noAlert`, `main.hilalWatchTonight`, `moveAlert.currentLocationFallback`, "Done",
"Mute", "Unmute", "Qiblah", "Hilal Watch") are not repeated. visionOS-only strings were extracted by
compiling the visionOS files with `swiftc -emit-localized-strings` (no scheme builds them).
Core catalog: no additions in 9c.

| key | English | file | sub-task |
|---|---|---|---|
| `%@ · %@` | %1$@ · %2$@ | HilalWatchSheet.swift | 9c |
| `29th Evening` | 29th Evening | HilalWatchSheet.swift | 9c |
| `30th Evening` | 30th Evening | HilalWatchSheet.swift | 9c |
| `Adhaan: %@. Tap to change.` | Adhaan: %@. Tap to change. | PrayerRowMobileView.swift | 9c |
| `Alert: %@. Tap to change.` | Alert: %@. Tap to change. | PrayerRowMobileView.swift | 9c |
| `Calibrated` | Calibrated | QiblaVolumeView.swift | 9c |
| `End Adhan` | End Adhan | AdhanImmersiveView.swift | 9c |
| `Evening` | Evening | HilalWatchSheet.swift | 9c |
| `Export Hilal Map` | Export Hilal Map | HilalWatchSheet.swift | 9c |
| `Face North, then tap to set Qibla direction` | Face North, then tap to set Qibla direction | QiblaVolumeView.swift | 9c |
| `Global Summary` | Global Summary | HilalWatchSheet.swift | 9c |
| `Global Visibility` | Global Visibility | HilalWatchSheet.swift | 9c |
| `Global crescent visibility · %@` | Global crescent visibility · %@ | HilalWatchSheet.swift | 9c |
| `Good conditions` | Good conditions | HilalWatchSheet.swift | 9c |
| `Loading…` | Loading… | iOSRootView.swift | 9c |
| `Mute this prayer` | Mute this prayer | PrayerRowMobileView.swift | 9c |
| `No adhaan set. Tap to set.` | No adhaan set. Tap to set. | PrayerRowMobileView.swift | 9c |
| `No alert set. Tap to set.` | No alert set. Tap to set. | PrayerRowMobileView.swift | 9c |
| `Open Hilal Watch` | Open Hilal Watch | PrayerHeroCard.swift | 9c |
| `Optical aid` | Optical aid | HilalWatchSheet.swift | 9c |
| `Optical aid needed` | Optical aid needed | HilalWatchSheet.swift | 9c |
| `Recalibrate` | Recalibrate | QiblaVolumeView.swift | 9c |
| `Select a location first` | Select a location first | iOSRootView.swift | 9c |
| `Set Qibla Direction` | Set Qibla Direction | QiblaVolumeView.swift | 9c |
| `Stop preview` | Stop preview | PrayerRowMobileView.swift | 9c |
| `Times` | Times | iOSRootView.swift | 9c |
| `Unmute this prayer` | Unmute this prayer | PrayerRowMobileView.swift | 9c |
| `Your Location` | Your Location | HilalWatchSheet.swift | 9c |
| `adhaanChip.a11y.selected` | %@, selected | PrayerRowMobileView.swift | 9c |
| `hilal.evening.d29` | 29th Evening | HilalWatchSheet.swift | 9c |
| `hilal.evening.d30` | 30th Evening | HilalWatchSheet.swift | 9c |
| `hilal.share.text` | Hilal Watch · %1$@ · %2$@ of globe easily visible · via Iqamah | HilalWatchSheet.swift | 9c |
| `qibla.visionOS.worldTrackingUnsupported` | World tracking is not supported on this device. | QiblaCalibrationState.swift | 9c |
| `until next prayer` | until next prayer | PrayerHeroCard.swift | 9c |
| `•` | • | NextPrayerOrnament.swift | 9c |
| `🔔 Alert tones` | 🔔 Alert tones | PrayerRowMobileView.swift | 9c |
| `🕌 Adhaan` | 🕌 Adhaan | PrayerRowMobileView.swift | 9c |

## 9d — extensions and watch (each target bundles its own catalog)

### `IqamahWidget/Localizable.xcstrings`

| key | English | file | sub-task |
|---|---|---|---|
| `%@ at %@` | %1$@ at %2$@ | InlineWidgetView.swift | 9d |
| `%@ · %@` | %1$@ · %2$@ | macOSLargeWidgetView.swift | 9d |
| `IQAMAH` | IQAMAH | LargeWidgetView.swift | 9d |
| `IQAMAH · %@` | IQAMAH · %@ | macOSLargeWidgetView.swift | 9d |
| `Iqamah` | Iqamah | IqamahWidget.swift | 9d |
| `Next prayer countdown for your location.` | Next prayer countdown for your location. | IqamahWidget.swift | 9d |
| `widget.prayer.dhuhrShort` | Zuhr | IqamahWidget.swift | 9d |

### `IqamahLiveActivity/Localizable.xcstrings`

| key | English | file | sub-task |
|---|---|---|---|
| `Open Iqamah` | Open Iqamah | PrayerLiveActivityView.swift | 9d |
| `at %@ · %@` | at %1$@ · %2$@ | PrayerLiveActivityView.swift | 9d |
| `fasting.label.iftar` | Iftar | PrayerLiveActivityView.swift | 9d |
| `fasting.label.suhoor` | Suhoor | PrayerLiveActivityView.swift | 9d |
| `prayer.asr` | Asr | PrayerLiveActivityView.swift | 9d |
| `prayer.dhuhr` | Dhuhr | PrayerLiveActivityView.swift | 9d |
| `prayer.duha` | Duha | PrayerLiveActivityView.swift | 9d |
| `prayer.fajr` | Fajr | PrayerLiveActivityView.swift | 9d |
| `prayer.isha` | Isha | PrayerLiveActivityView.swift | 9d |
| `prayer.maghrib` | Maghrib | PrayerLiveActivityView.swift | 9d |
| `prayer.sunrise` | Sunrise | PrayerLiveActivityView.swift | 9d |
| `prayer.tahajjud` | Tahajjud | PrayerLiveActivityView.swift | 9d |

### `IqamahWatch/Localizable.xcstrings`

| key | English | file | sub-task |
|---|---|---|---|
| `%@ – %@` | %1$@ – %2$@ | PrayerTimesTab.swift | 9d |
| `%@: %@%lldm` | %1$@: %2$@%3$lldm | SettingsTab.swift | 9d |
| `24-hour time` | 24-hour time | SettingsTab.swift | 9d |
| `Adjustments` | Adjustments | SettingsTab.swift | 9d |
| `All Cities` | All Cities | SettingsTab.swift | 9d |
| `Auto-detect if I move > 25 km` | Auto-detect if I move > 25 km | SettingsTab.swift | 9d |
| `City` | City | SettingsTab.swift | 9d |
| `Configure triggers + reminders on iPhone or Mac` | Configure triggers + reminders on iPhone or Mac | SettingsTab.swift | 9d |
| `Country` | Country | SettingsTab.swift | 9d |
| `Current Location` | Current Location | SettingsTab.swift | 9d |
| `Display` | Display | SettingsTab.swift | 9d |
| `Enable` | Enable | SettingsTab.swift | 9d |
| `Fasting Mode` | Fasting Mode | SettingsTab.swift | 9d |
| `Hanafi` | Hanafi | SettingsTab.swift | 9d |
| `Have you moved?` | Have you moved? | IqamahWatchApp.swift | 9d |
| `Heading unavailable` | Heading unavailable | QiblaTab.swift | 9d |
| `Loading cities…` | Loading cities… | SettingsTab.swift | 9d |
| `Location` | Location | SettingsTab.swift | 9d |
| `Location needed\nfor Qibla` | Location needed\nfor Qibla | QiblaTab.swift | 9d |
| `Method` | Method | SettingsTab.swift | 9d |
| `Not now` | Not now | IqamahWatchApp.swift | 9d |
| `Notifications` | Notifications | SettingsTab.swift | 9d |
| `Prayer Times` | Prayer Times | SettingsTab.swift | 9d |
| `Prayer haptics` | Prayer haptics | SettingsTab.swift | 9d |
| `Set City Manually` | Set City Manually | SettingsTab.swift | 9d |
| `Standard` | Standard | SettingsTab.swift | 9d |
| `Sunnah` | Sunnah | PrayerTimesTab.swift | 9d |
| `Sunnah Times` | Sunnah Times | PrayerTimesTab.swift | 9d |
| `Switch` | Switch | IqamahWatchApp.swift | 9d |
| `Update via GPS` | Update via GPS | SettingsTab.swift | 9d |
| `Updating…` | Updating… | SettingsTab.swift | 9d |
| `You appear to be in %@, ~%@ from %@. Switch?` | You appear to be in %1$@, ~%2$@ from %3$@. Switch? | IqamahWatchApp.swift | 9d |
| `compass.E` | E | QiblaTab.swift | 9d |
| `compass.N` | N | QiblaTab.swift | 9d |
| `compass.NE` | NE | QiblaTab.swift | 9d |
| `compass.NW` | NW | QiblaTab.swift | 9d |
| `compass.S` | S | QiblaTab.swift | 9d |
| `compass.SE` | SE | QiblaTab.swift | 9d |
| `compass.SW` | SW | QiblaTab.swift | 9d |
| `compass.W` | W | QiblaTab.swift | 9d |
| `moveAlert.currentLocationFallback` | your current location | IqamahWatchApp.swift | 9d |
| `watch.location.notSet` | Not set | SettingsTab.swift | 9d |
| `watch.locationSetup.detecting` | Detecting your location… | IqamahWatchApp.swift | 9d |
| `watch.locationSetup.enableInSettings` | Enable location in Watch Settings | IqamahWatchApp.swift | 9d |
| `watch.locationSetup.timedOut` | Couldn't detect location — open Settings to choose a city. | IqamahWatchApp.swift | 9d |
| `watch.locationSetup.unavailable` | Location unavailable — tap to retry | IqamahWatchApp.swift | 9d |
| `watch.qibla.distance` | Makkah · %.0f km | QiblaTab.swift | 9d |
| `watch.qibla.face` | Face %1$.0f° %2$@ | QiblaTab.swift | 9d |
| `watch.qibla.facing` | You're facing Qibla ✓ | QiblaTab.swift | 9d |
| `watch.qibla.turnLeft` | Turn %.0f° left | QiblaTab.swift | 9d |
| `watch.qibla.turnRight` | Turn %.0f° right | QiblaTab.swift | 9d |

### `IqamahWatchWidget/Localizable.xcstrings`

| key | English | file | sub-task |
|---|---|---|---|
| `%@ at %@` | %1$@ at %2$@ | IqamahWatchWidget.swift | 9d |
| `%@ · %@` | %1$@ · %2$@ | IqamahWatchWidget.swift | 9d |
| `IQAMAH` | IQAMAH | IqamahWatchWidget.swift | 9d |
| `Iqamah` | Iqamah | IqamahWatchWidget.swift | 9d |
| `Next prayer countdown on your watch face.` | Next prayer countdown on your watch face. | IqamahWatchWidget.swift | 9d |
| `complication.countdown.hoursMinutes` | %1$lldh %2$lldm | IqamahWatchWidget.swift | 9d |
| `complication.countdown.minutes` | %lldm | IqamahWatchWidget.swift | 9d |
| `complication.countdown.now` | Now | IqamahWatchWidget.swift | 9d |

## 10 — Settings → Language (`iqamah/Localizable.xcstrings`)

The picker label (`settings.language.title`) and System row (`settings.language.system`) reuse the Core catalog keys from Task 8. Language rows are endonyms from Foundation, not catalog strings.

| key | English | file | sub-task |
|---|---|---|---|
| `settings.language.beta` | Beta | LanguagePickerView.swift | 10 |
| `settings.language.betaRow` | %@ · Beta | LanguagePickerView.swift | 10 |
| `settings.language.dismissNotice` | Dismiss | LanguagePickerView.swift | 10 |
| `settings.language.fallbackNotice` | The language chosen on another device isn't available in this version, so Iqamah uses the system language. | LanguagePickerView.swift | 10 |
| `settings.language.nextLaunchNote.iOS` | The new language is used the next time you open Iqamah. | LanguagePickerView.swift | 10 |
| `settings.language.reportIssue` | Report a translation issue | LanguagePickerView.swift | 10 |
| `settings.language.restartAlert.later` | Later | LanguagePickerView.swift | 10 |
| `settings.language.restartAlert.message` | Iqamah uses the new language after it restarts. | LanguagePickerView.swift | 10 |
| `settings.language.restartAlert.restartNow` | Restart Now | LanguagePickerView.swift | 10 |
| `settings.language.restartAlert.title` | Restart to apply | LanguagePickerView.swift | 10 |
| `settings.language.restartNote.macOS` | Restart Iqamah to use the new language. | LanguagePickerView.swift | 10 |

## 15d — Arabic pilot fixes (`iqamah/Localizable.xcstrings`)

| key | English | file | sub-task |
|---|---|---|---|
| `a11y.listSeparator` | `, ` (comma + space; Arabic `، `) | PrayerTimesComponents.swift | 15d |
