# Tamil (ta): independent review

Reviewer: a different model from the translator. I am not a native speaker. I formed these verdicts before reading NOTES.md.

**Verdict: needs fixes.** The translation is good overall. Religious terminology is sound and respectful, every placeholder is intact, and the plural handling is correct. Eleven keys need fixing. All fixes are applied in `fixes.json`.

| | count (keys) |
|---|---|
| Entries reviewed | 431 (+33 mirrors, checked as equal copies) |
| MUST-FIX | 11 |
| SHOULD-IMPROVE (applied) | 39 |
| COULD-NOT-JUDGE | 14 items |
| Glossary changes | none (no `glossary-fixes.json`) |

I checked `fixes.json` with a script. It has 50 keys. Each key is in the same catalog as in `translations.json`, and each node keeps the same structure, plural categories and state. Every leaf has the same multiset of placeholders. Every applicable glossary term or alt is still a substring of the new text.

## MUST-FIX

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `%lld minute adjustment` | iqamah | %lld minute adjustment | other: %arg நிமிடங்கள் (+ சீரமைப்பு) | Puts a plural count noun where a modifier belongs ("5 minutes adjustment"). Tamil needs the adjectival form in both categories, as the English does. | one/other: `%arg நிமிடச்` → "5 நிமிடச் சீரமைப்பு" |
| `settings.language.restartAlert.title` | iqamah | Restart to apply | பயன்படுத்த மறுதொடக்கவும் | மறுதொடக்கவும் is not a well-formed verb (தொடக்கு is not a verb stem). | மாற்றத்தைப் பயன்படுத்த மீண்டும் தொடங்கவும் |
| `settings.language.restartNote.macOS` | iqamah | Restart Iqamah to use the new language. | …Iqamah-ஐ மறுதொடக்கவும். | Same broken verb. | புதிய மொழியைப் பயன்படுத்த Iqamah-ஐ மீண்டும் தொடங்கவும். |
| `settings.language.restartAlert.restartNow` | iqamah | Restart Now | இப்போது மறுதொடக்கு | Same non-standard verb. | இப்போது மீண்டும் தொடங்கு |
| `Approve in Login Items` | iqamah | Approve in Login Items | உள்நுழைவு உருப்படிகளில் அனுமதிக்கவும் | macOS has no Tamil UI: `System Settings.app` has ar.lproj and hi.lproj, no ta.lproj. The user sees the English pane name, so the Tamil path cannot be followed. | Login Items-இல் அனுமதிக்கவும் |
| `settings.launchAtLogin.approvalInfo` | iqamah | …System Settings → General → Login Items. | கணினி அமைப்புகள் → பொது → உள்நுழைவு உருப்படிகள் | Same reason. | …System Settings → General → Login Items என்பதில் அனுமதிக்கவும். |
| `settings.launchAtLogin.error` | iqamah | …System Settings → General → Login Items… | same Tamil path | Same reason. | …System Settings → General → Login Items என்பதைத் திறந்து பாருங்கள். |
| `error.locationServicesDenied` | Packages | …System Settings > Privacy & Security > Location Services. | கணினி அமைப்புகள் > தனியுரிமை & பாதுகாப்பு > இருப்பிடச் சேவைகள் | Same reason. | …System Settings > Privacy & Security > Location Services என்பதில்… |
| `error.recovery.locationDenied` | Packages | Open System Settings, go to Privacy & Security > Location Services… | கணினி அமைப்புகளைத் திறந்து, தனியுரிமை & பாதுகாப்பு > … | Same reason. | System Settings-ஐத் திறந்து, Privacy & Security > Location Services என்பதற்குச் சென்று, … |
| `Mute this prayer` | iqamah | Mute this prayer | இந்தத் தொழுகையை ஒலியடக்கு | Says "silence this salah". It should name the adhan. | இந்தத் தொழுகையின் பாங்கை ஒலியடக்கு |
| `Unmute this prayer` | iqamah | Unmute this prayer | இந்தத் தொழுகையை ஒலியூட்டு | Same problem. | இந்தத் தொழுகையின் பாங்கை ஒலியூட்டு |

## SHOULD-IMPROVE (all applied)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `asr.method.standard` | Packages | Standard (Shafi'i/Maliki/Hanbali) | நிலையான (…) | A bare adjective with no noun after it. | நிலையானது (ஷாஃபிஈ/மாலிகி/ஹன்பலி) |
| `Standard` | IqamahWatch | Standard | நிலையான | Same problem. | நிலையானது |
| `NEXT` | iqamah | NEXT | அடுத்து | அடுத்து is an adverb ("next, then"). The badge needs "the next one". | அடுத்தது |
| `popover.moon.lastQuarter` | iqamah | 3rd Qtr | கடை கால் | கடை reads as "shop". | இறுதிக் கால் |
| `moon.phase.lastQuarter` | iqamah | Last Quarter | கடைசி கால்பகுதி | Matched to the short form; the old text also missed the sandhi. | இறுதிக் கால்பகுதி |
| `settings.language.system` | Packages | System Language | கணினி மொழி | Reads as "computer (programming) language". On an iPhone or Watch, கணினி means "computer". | சாதன மொழி |
| `settings.language.fallbackNotice` | iqamah | …uses the system language. | …கணினி மொழியை… | Same problem. | …இந்தச் சாதனத்தின் மொழியைப் பயன்படுத்துகிறது. |
| `appearance.system` | Packages | System | கணினி | Same problem. | சாதனம் |
| `Send system notifications` | iqamah | Send system notifications | கணினி அறிவிப்புகளை அனுப்பு | Same problem. | சாதன அறிவிப்புகளை அனுப்பு |
| `appearance.dark` / `appearance.light` | Packages | Dark / Light | இருண்டது / ஒளிரும் | The forms do not match (a nominal and a participle). ஒளிரும் means "glowing". | இருள் / ஒளி |
| `Easily visible`, `hilal.visibility.A` | iqamah, Packages | Easily visible | எளிதில் தெரியும் | தெரியும்/தெரியாது also mean "(I) know / don't know". In the legend, a bare தெரியாது is ambiguous. | எளிதில் தென்படும் |
| `Not visible`, `hilal.visibility.D` | iqamah, Packages | Not visible | தெரியாது | Same problem. | தென்படாது |
| `hilal.visibility.B` | Packages | Visible under good conditions | நல்ல சூழலில் தெரியும் | Kept consistent with the legend. | நல்ல சூழலில் தென்படும் |
| `hilal.share.text` | iqamah | …of globe easily visible… | …பிறை எளிதில் தெரியும்… | Kept consistent with the legend. | …பிறை எளிதில் தென்படும்… |
| HMNAO description | iqamah | Her Majesty's Nautical Almanac Office refinement… | …கடல்சார் பஞ்சாங்க அலுவலகம்…; "அதே q-மதிப்புச் சூத்திரம்; … முறையுடன்." | பஞ்சாங்கம் is Hindu-almanac loaded; the translator already avoids அமாவாசை and வளர்பிறை for that reason. The second sentence is a fragment. | HM கடல்சார் வானியல் அட்டவணை அலுவலகம் (HMNAO) யல்லப் அளவுகோலை மேம்படுத்தியது. அதே q-மதிப்புச் சூத்திரத்தைப் பயன்படுத்துகிறது; … முறையைக் கொண்டது. |
| Yallop description | iqamah | …Based on Indian Astronomical Ephemeris tabulations. | இந்திய வானியல் பஞ்சாங்க அட்டவணைகளை… | Same பஞ்சாங்கம் problem. | இந்திய வானியல் அட்டவணைகளை (Indian Astronomical Ephemeris) அடிப்படையாகக் கொண்டது. |
| `Fasting is forbidden today` | iqamah | Fasting is forbidden today | …நோன்பு நோற்பது தடைசெய்யப்பட்டுள்ளது | Sounds like an administrative ban. Tamil Islamic usage for a prohibited fast is நோற்கக் கூடாது. | இன்று நோன்பு நோற்கக் கூடாது |
| Friday warning | iqamah | Friday alone is discouraged… | …ஊக்குவிக்கப்படுவதில்லை | "Not encouraged" understates makruh. விரும்பத்தகாதது is the usual word. | வெள்ளிக்கிழமை மட்டும் தனியாக நோன்பு நோற்பது விரும்பத்தகாதது. … |
| Saturday warning | iqamah | Saturday alone is discouraged… | same | Same problem. | சனிக்கிழமை மட்டும் தனியாக நோன்பு நோற்பது விரும்பத்தகாதது. … |
| `Select adhaan for %@` | iqamah | Select adhaan for %@ | %@ க்கான பாங்கை… | The case suffix stands apart from the placeholder. I used the pattern of the `Adhaan for %@` entry. | %@ பாங்கைத் தேர்ந்தெடுக்கவும் |
| `from %@` | iqamah | from %@ | %@ இலிருந்து | Detached suffix. A head noun carries it, as in the move alert. | %@ நகரிலிருந்து |
| `error.hijriConversionFailed` | Packages | Failed to convert %@ to Hijri calendar | %@ ஐ … | Detached suffix. | %@ தேதியை ஹிஜ்ரி நாட்காட்டிக்கு மாற்ற முடியவில்லை |
| `error.invalidPrayerTime` | Packages | Invalid time calculated for %1$@: %2$@ | %1$@ க்குக் … | Detached suffix. The placeholder can also be Sunrise, so the fix avoids தொழுகை. | %1$@ நேரக் கணக்கீடு தவறானது: %2$@ |
| `error.serviceInitializationFailed` | Packages | Failed to initialize %@… | %@ ஐத் தொடங்க… | Detached suffix. | %@ சேவையைத் தொடங்க முடியவில்லை. … |
| `Local Sighting` | iqamah | Local Sighting | உள்ளூர் பார்வை | பார்வை means "view" or "opinion". This card is about sighting the crescent. | உள்ளூர் பிறை பார்த்தல் |
| `Day-before time` | iqamah | Day-before time | முந்தைய நாளின் நேரம் | Reads as "the previous day's time". It is the time of the night-before reminder. | முந்தைய நாள் நினைவூட்டல் நேரம் |
| `Recalibrate` | iqamah | Recalibrate | மறுசீரமை | Means "restructure/reform", and it does not match Calibrated சீராக்கப்பட்டது. | மீண்டும் சீராக்கு |
| `notification.hilal.body` | Packages | Look for the crescent ~30 minutes after sunset. | …அஸ்தமனத்துக்குப் பின் ~30 நிமிடங்கள் கழித்து… | பின் and கழித்து say the same thing twice. | சூரிய அஸ்தமனத்திலிருந்து ~30 நிமிடங்கள் கழித்துப் பிறையைத் தேடிப் பாருங்கள். |
| `calc.method.tehran.name` | Packages | Institute of Geophysics, University of Tehran | …பல்கலைக்கழக புவிஇயற்பியல்… | Missing sandhi; the compound is run together. | தெஹ்ரான் பல்கலைக்கழகப் புவி இயற்பியல் நிறுவனம் |
| `watch.qibla.face` | IqamahWatch | Face %1$.0f° %2$@ | நோக்கு %1$.0f° %2$@ | நோக்கு first reads as the noun "view". A postposition is natural and short. | %1$.0f° %2$@ நோக்கி |
| `prayerRow.a11y.adjusted` | iqamah | adjusted %lld min | சீரமைக்கப்பட்டது %lld நிமி. | Unnatural word order for Tamil. The minus sign is kept. | %lld நிமி. சீரமைக்கப்பட்டது |
| `settings.language.restartAlert.message` | iqamah | Iqamah uses the new language after it restarts. | …மறுதொடக்கம் செய்யப்பட்ட பிறகு… | Kept consistent with the fixed restart verbs. | Iqamah மீண்டும் தொடங்கிய பிறகு புதிய மொழியைப் பயன்படுத்தும். |
| `notification.fasting.iftar.body` / `.bodyWithTime` | Packages | Iftar in %lld min (— Maghrib at %@) | இஃப்தாருக்கு %lld நிமி. | Terse "to iftar 10 min". இன்னும் makes "in N min" clear. | இஃப்தாருக்கு இன்னும் %lld நிமி. (— மஃக்ரிப் %2$@) |
| `notification.fasting.suhoor.body` / `.bodyWithTime` | Packages | Suhoor ends in %lld min (— Fajr at %@) | ஸஹர் முடிய %lld நிமி. | Same problem. | ஸஹர் முடிய இன்னும் %lld நிமி. (— ஃபஜ்ர் %2$@) |

## COULD-NOT-JUDGE (for a native reviewer)

1. **"Standard" Asr method.** I kept the term நிலையான as the stem and only fixed the grammar. A native reviewer should decide whether பொது (முறை) or பெரும்பான்மை would read better. The Arabic uses الجمهور ("majority"). Changing it is a glossary decision that covers both scoped keys.
2. **Button register.** Buttons mix the bare imperative (சேமி, மூடு, நிறுத்து, திற) and the polite form (தொடரவும், திறக்கவும்). Choose one rule per control type, for example bare for buttons and menus and -வும் for sentences. "Open main window →" and the "Open Main Window" menu item differ for this reason.
3. **Watch and complication abbreviations.** நி (minutes) and ம (hours) in `%1$lldம %2$lldநி` and `%@: %@%lldm`. Check that they read clearly on a watch face. நிமி. is used elsewhere.
4. **சீரமைப்பு for "adjustment".** Used throughout the app. சரிசெய்தல் is an alternative and is already used for the Hijri day offset. Also check the short column header `Adj` = சீர்.
5. **ளுஹா (Duha) vs லுஹர் (Dhuhr).** They are close in sight and sound on adjacent rows. Check that the ள/ல convention used by the user's community is clear.
6. **Live Activity.** நேரடிச் செயல்பாடு. iOS has no Tamil UI, so users see "Live Activities" in English in Settings. Decide whether to keep the Latin name, as Dynamic Island is kept.
7. **Compass initials.** வ தெ கி மே and வகி/வமே/தெகி/தெமே are not an established convention.
8. **Hijri calendar options.** Civil = சிவில், Tabular = அட்டவணை முறை.
9. **Gibbous and quarter names.** முக்கால் நிலவு, கால்பகுதி, and புதிய நிலவு for New Moon, which deliberately avoids அமாவாசை.
10. **Transliteration spellings.** பீள்/பீழ், தாசூஆ/தாசுஆ, மப்அஸ், ஓடே (Odeh), யல்லப்.
11. **Makruh and haram register.** I used விரும்பத்தகாதது and நோற்கக் கூடாது. The owner may prefer the Arabic terms மக்ரூஹ் / ஹராம் in brackets.
12. **Minor wording.** Optical aid = ஒளியியல் கருவி; "ecliptic" = சூரியனின் தோற்றப் பாதை in the S-curve text; Bearing = திசைக்கோணம்.
13. **Silent = அமைதி.** Possible alternative: ஒலி இல்லை.
14. **`Recommended for %@`.** It renders as "%@ பகுதிக்கு" (region). Check that this reads right with country names.

## Glossary choices

I agree with the translator's glossary. The prayer names, Suhoor, Iftar and Ramadan are user-specified and I did not touch them. I agree with பாங்கு for Adhan, பிறை for Hilal and Crescent, the Eid names நோன்புப் பெருநாள் / ஹஜ்ஜுப் பெருநாள், and ஸுன்னத் vs ஸுன்னி. The one open term is `asr-standard` (COULD-NOT-JUDGE item 1). The fix to நிலையானது keeps the glossary substring, so I filed no `glossary-fixes.json`.

After forming my verdicts I read NOTES.md. On the translator's own doubts:
- **System Settings path.** The translator flagged it as unverified; I confirmed there is no Tamil macOS UI and fixed it.
- **Suffixes after placeholders.** I agree they are a problem. I fixed them with head nouns rather than hyphens.
- **Fiqh register.** I made it stronger.
- **Appearance labels.** I changed them to இருள்/ஒளி.
