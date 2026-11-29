# Uzbek (uz, Latin, Uzbekistan): independent review

Reviewer: a different model from the translator. I am not a native speaker, and Uzbek is a low-resource language for me. Where I had no primary evidence, the item goes under could-not-judge and is not in fixes.json. Evidence I did have: Foundation/CLDR `uz_Latn_UZ` output on this Mac (calendar names, AM/PM marks, duration units), the work.json source and comments, the Arabic 15b review, and the app source (to see which values fill which placeholders).

## Verdict: needs fixes (small)

- 431 entries reviewed. Mirror copies are not counted twice; they are absent from translations.json, and the tool writes them.
- Overall quality is good. Prayer names, fasting terms, register (polite -ing imperatives, siz-form), placeholders and the U+02BB/U+02BC orthography are consistent.
- **Must-fix: 2. Should-improve applied: 25 rows (29 keys). Could-not-judge: 14.**
- fixes.json holds 31 keys, all in their primary catalog. A self-check passed: each key exists in translations.json, the node shape is the same, each leaf has the same placeholder multiset, and the plural groups still have exactly one and other.
- glossary-fixes.json changes 2 terms: calc-mwl and calc-umm-al-qura.

## MUST-FIX

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `complication.countdown.hoursMinutes` | IqamahWatchWidget | %1$lldh %2$lldm | %1$lld s %2$lld daq | In uz, "s" is the unit symbol for **seconds** (MeasurementFormatter prints "300 s"). Foundation's own hours+minutes output is "2 soat 14 daq.", so "2 s 14 daq" reads as 2 seconds. | %1$lld soat %2$lld daq |
| `Configure triggers + reminders on iPhone or Mac` | IqamahWatch | Configure triggers + reminders on iPhone or Mac | Eslatmalar va ishga tushish shartlarini iPhone yoki Mac orqali sozlang | "ishga tushish shartlari" means "launch conditions". The "triggers" here are the fasting-day schedule (the same finding as the ar 15b review). | Roʻza kunlari va eslatmalarni iPhone yoki Mac orqali sozlang |

## SHOULD-IMPROVE (all applied in fixes.json)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Launch at Login` | iqamah | Launch at Login | Kirishda ishga tushirish | "Kirishda" alone means "at the entrance". The caption uses "Tizimga kirganingizda". | Tizimga kirishda ishga tushirish |
| `settings.language.restartNote.macOS` | iqamah | Restart Iqamah to use the new language. | …Iqamah ni qayta… | Uzbek writes case suffixes attached; the brand is attached elsewhere (Iqamahdan, Iqamahni ochish). | …Iqamahni qayta ishga tushiring. |
| `settings.launchAtLogin.error` | iqamah | …to enable Iqamah. | …Iqamah ni yoqish… | Same. | …Iqamahni yoqish… |
| `Decrease %@ by 1 minute` / `Increase %@ by 1 minute` | iqamah | Decrease/Increase %@ by 1 minute | %@ ni 1 daqiqaga … | Same; -ni does not alternate, so attaching it to the prayer name is safe. | %@ni 1 daqiqaga kamaytirish / oshirish |
| `from %@` | iqamah | from %@ | %@ dan | -dan attached (Toshkentdan). It does not alternate. | %@dan |
| `It looks like you're in %@…` | iqamah | …about %@ from %@… | %3$@ dan | Same. | …%3$@dan taxminan %2$@… |
| `You appear to be in %@, ~%@ from %@. Switch?` | IqamahWatch | …from %@… | %3$@ dan | Same. | …%3$@dan ~%2$@… |
| `%lld minute adjustment` | iqamah | %#@minutes@ adjustment | "5 daqiqa tuzatish" | "N daqiqa" before a noun needs the attributive -lik: "5 daqiqalik tuzatish". | one/other: %arg daqiqalik |
| `prayerRow.a11y.adjusted` | iqamah | adjusted %lld min | tuzatilgan: %lld daq | This is a VoiceOver string: "daq" may be spelled out letter by letter, and the colon construction is stilted. The signed number is kept. | %lld daqiqaga tuzatilgan |
| `qibla.visionOS.worldTrackingUnsupported` | iqamah | World tracking is not supported on this device. | …world tracking qoʻllab-quvvatlanmaydi. | The English term was left untranslated. It is now glossed, with the Apple term kept in parentheses. | Bu qurilmada atrofni kuzatish (world tracking) qoʻllab-quvvatlanmaydi. |
| `sunnah.duha.subtitle` | iqamah | Morning Prayer | Chosht namozi | The title above it is already "Chosht", so the row read "Chosht / Chosht namozi". | Ertalabki nafl namoz |
| `e.g. 1:30 PM` | iqamah | e.g. 1:30 PM | masalan, 1:30 PM | The uz locale's AM/PM marks are TO/TK (DateFormatter on this Mac), so the app renders "1:30 TK". | masalan, 1:30 TK |
| `Umm Al-Qura` (Hijri calendar option) | iqamah | Umm Al-Qura | Umm al-Qura | CLDR uz: "hijriy taqvim (Ummul Quro)". | Ummul Quro |
| `calc.method.ummAlQura.name` / `.short` | IqamahCore | Umm Al-Qura University, Makkah / Umm Al-Qura | Umm al-Qura … | Same, applied consistently (glossary term changed). | Ummul Quro universiteti, Makka / Ummul Quro |
| `calc.method.mwl.name` | IqamahCore | Muslim World League | Butunjahon musulmonlar ligasi | This is the organisation's established Uzbek name. The old form stays as a glossary alt. | Musulmon olami ligasi |
| `fasting.prohibited.tashriq11/12/13` | IqamahCore | 11 Dhul-Hijjah (Tashriq) | 11 Zulhijja (Tashriq) | A bare "Tashriq" in parentheses reads as a name; the days are "tashriq kunlari". | 11/12/13 Zulhijja (tashriq kuni) |
| `adhaan.name.tone_tink` | IqamahCore | Light Chime | Yengil jarangi | The possessive -i has no possessor ("its light chime"). | Yengil jarang |
| `Prayer haptics` | IqamahWatch | Prayer haptics | Namoz tebranishi | Reads as "the prayer's vibration". | Namoz vaqtida tebranish |
| `Next prayer countdown on your watch face.` | IqamahWatchWidget | … | Keyingi namozgacha sanoq soat siferblatida. | "sanoq" is "count" or "counting", not a countdown, and the sentence lacks a head noun. | Soat siferblatida keyingi namozgacha qolgan vaqt. |
| `Next prayer countdown for your location.` | IqamahWidget | … | Joylashuvingiz uchun keyingi namozgacha sanoq. | Same. | Joylashuvingiz boʻyicha keyingi namozgacha qolgan vaqt. |
| `Friday alone is discouraged…` | iqamah | Consider adding Thursday or Saturday. | Payshanba yoki shanba kunini ham qoʻshing. | "Consider" became a bare command; this version is softer and advisory. "makruh" is kept. | …ham qoʻshish tavsiya etiladi. |
| `Saturday alone is discouraged…` | iqamah | Consider adding Friday. | Juma kunini ham qoʻshing. | Same. | …ham qoʻshish tavsiya etiladi. |
| `betaNotice.title` | iqamah | Translation preview | Tarjima dastlabki variant | Reads as an unfinished sentence ("translation [is] a preliminary version"). A title needs the genitive construction. | Tarjimaning dastlabki varianti |
| Crescent S-curve paragraph | iqamah | …S-shaped band… | S-simon polosa | "polosa" is a Russian loan; Uzbek uses "tasma". | S-simon tasma (rest unchanged) |
| `Map cells show 2°×2° grid cells…` | iqamah | Map cells show 2°×2° grid cells. | Xarita kataklari 2°×2° setkani koʻrsatadi. | "setka" is a Russianism, and the sentence said the cells show a grid. | Xaritadagi har bir katak 2°×2° oʻlchamda. (rest unchanged) |

### Deliberately not changed
- **-gacha** stays separated: "%1$@ gacha" in `Time until %@: %@` and `until %@ at %@`. The prayer-name slot can receive `fasting.label.suhoor` = "Saharlik" (FastingLabelFormatter / PrayerLiveActivityView), and after k the suffix becomes -kacha. Attaching -gacha would give the misspelling "Saharlikgacha".
- **Numbers before suffixes** (`%2$@ dan %3$@ gacha`, `-90 dan 90 gacha`, `25 km dan`) are left as they are.

## COULD-NOT-JUDGE (for a native reviewer)

1. **Compass letters.** The translation uses Sh / J / Shq / Gʻ, with intercardinals ShShq, ShGʻ, JShq, JGʻ.
   - Two facts: NE and SE are 4–5 characters, which breaks the 2–3 character hint; and Sh (north) vs Shq (east) is easy to misread.
   - `untranslatable.json` exempts `compass.*` for Latin-script locales, so the Latin N/E/S/W/NE… is a valid option. A native reviewer should decide which one Uzbek users read more easily.
2. **Civil / Tabular** (Hijri calendar picker; current values "Fuqarolik" / "Jadvalli").
   - CLDR uz calls islamic-civil "jadvalli hijriy taqvim" and islamic-tbla "jadvalli hijriy taqvim (astronomik davr)".
   - Nothing in CLDR supports "Fuqarolik", which reads as "citizenship".
   - Copying CLDR would make the two options identical. A possible pair is "Fuqarolik davri" / "Astronomik davr", but it is unverified.
3. **Duha name:** Chosht vs Zuho. Both are used in Uzbek religious writing.
4. **Tasuʼa spelling** (Tosuʼo) and **Mabʼas an-Nabiy:** neither is verified. The translator's note is correct that 27 Rajab is popularly Meʼroj kechasi in Uzbekistan, which is a different commemoration.
5. **Ayyomi bayz** vs other spellings (e.g. Ayyomul biyz).
6. **Gibbous phases** ("oʻrkachsimon oy") and the short waxing/waning labels ("Oʻsish" / "Kamayish").
7. **Display / Display Size** ("Displey"): "Ekran" may be more usual in Uzbek UIs, but "Ekran oʻlchami" could be read as the physical screen size.
8. **"Jonli faollik"** for Live Activity: Apple's Uzbek term is not available.
9. **Minute abbreviation:** "daq" vs CLDR's "daq." with a full stop, across the plural-exempt keys, the watch stepper and the complications. Also, "%1$lld soat %2$lld daq" may be too long for a watch face. The shorter alternatives that remain all risk misreading.
10. **"Koʻchib oʻtdingizmi?"** (Have you moved?) suggests relocating house, while the trigger is >25 km of travel. It is probably acceptable.
11. **"Standart"** for the Asr standard method (alternatives: Jumhur, or naming the school, Shofeʼiy). Uzbek apps often label this option Shofeʼiy.
12. **"%arg kunlik"** in moon.phase.a11y ("5 kunlik"). Natural for ages, but "oyning yoshi %arg kun" may be clearer.
13. **English System Settings paths** (System Settings → General → Login Items, Privacy & Security…). macOS has no Uzbek UI, so English is probably right, but the user may be on a Russian-language system.
14. **ASCII quotes** around '%@' in the three error.* strings, vs «» or “”. These messages are developer-facing.

## Glossary choices: where I disagree

- **calc-mwl:** change to "Musulmon olami ligasi", keeping "Butunjahon musulmonlar ligasi" as an alt.
- **calc-umm-al-qura:** change to "Ummul Quro", backed by CLDR uz.

I agree with all other terms (Bomdod, Peshin, Asr, Shom, Xufton, Quyosh chiqishi, Azon, Saharlik, Iftor, Ramazon, Roʻza hayit, Qurbon hayit, Hilol, Hijriy, Sunnat, Makka / Makkai Mukarrama, Arafa, Oshuro, Tashriq, Baroʼat kechasi, the month names, Hanafiy / Shofeʼiy / Molikiy / Hanbaliy, Jaʼfariy, Kaʼba, Shia / Sunniy), apart from the could-not-judge items above (duha, tasua, mabath, ayyam-al-beed, asr-standard, live-activity).

## After reading the translator's NOTES.md

I read it only after forming the verdicts above. I agree with the translator's flags on duha, tasua, mabath, Civil/Tabular, the compass lengths, the gibbous names and Live Activity. On two points I went further:

- **Brand suffix style:** I applied the attached -ni/-dan forms, which follows the rule; the translator had left it inconsistent.
- **The "s" abbreviation:** the translator flagged it only as a length worry. CLDR shows it means seconds, which makes it a must-fix.
