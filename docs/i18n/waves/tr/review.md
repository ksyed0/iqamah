# Turkish (tr) translation: independent review

The reviewer is a different model from the translator. No native speaker has checked this review.

Inputs: `work.json`, `translations.json`, `glossary.json`, `docs/i18n/glossary.md` and `ar-pilot/TRANSLATION_NOTES.md`. `NOTES.md` was read only after the verdicts below were formed.

## Verdict: needs fixes (minor)

The translation is good. It reads natural and Turkey-specific: it follows the Diyanet vakit names, uses the polite *siz* imperative, writes sentence case with a correct dotted İ, and avoids suffixing placeholders (vaktine / için / şehrine). A mechanical check found every placeholder multiset and every plural structure intact. Turkish needs only `one` and `other`, and the noun stays singular after a numeral, which the translation already does correctly. Apple terms were verified against the Turkish resources on this Mac:

| English | Apple's Turkish | Source |
|---|---|---|
| Login Items | Oturum Açma Öğeleri | LoginItems.appex |
| General | Genel | GeneralSettings.appex |
| Privacy & Security | Gizlilik ve Güvenlik | SecurityPrivacyExtension.appex |
| Location Services | Konum Servisleri | SecurityPrivacyExtension.appex |
| Open at Login | Oturum Açıldığında Aç | LoginItems.appex |
| Live Activities | Canlı Etkinlikler | LockScreen.appex |

The DateFormatter pattern for tr_TR is `a h:mm`, which renders as "ÖS 1:30".

**Counts.** 431 entries reviewed. Mirrors were not reviewed separately.

| Category | Count | Notes |
|---|---|---|
| Must-fix | 3 | 2 catalog entries and 1 glossary alt |
| Should-improve | 23 | All catalog entries, all applied in `fixes.json` |
| Could not judge | 13 | |
| Glossary changes | 3 | In `glossary-fixes.json` |

`fixes.json` holds 25 entries. For each changed leaf I re-checked the placeholders and the glossary-term substring match.

## MUST-FIX

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `e.g. 1:30 PM` | iqamah | e.g. 1:30 PM | ör. 1:30 ÖS | Turkish puts the day-period marker first: the tr_TR 12-hour pattern is `a h:mm`, so the app displays "ÖS 1:30". The caption contradicts what the user sees. | ör. ÖS 1:30 |
| `adhaan.name.fajrRecording` | IqamahCore | Fajr Adhaan %@ | İmsak ezanı %@ | Wrong term. In Turkey the dawn call to prayer (the one with *es-salâtu hayrun mine'n-nevm*) is the *sabah ezanı*. It is recited after imsak, not at imsak. "İmsak ezanı" is not an established expression. The prayer rows keep İmsak. | Sabah ezanı %@ (needs glossary alt, see below) |
| glossary `crescent` alt | glossary | crescent | alt "yeni ay" | "yeni ay" means *new moon*, a different phase, and also reads as "new month" next to Hijri dates. glossary.md bans ambiguous alts. No current string depends on it: every "crescent" string contains "hilal" (checked). | remove the alt |

## SHOULD-IMPROVE (all applied in fixes.json)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Launch at Login` | iqamah | Launch at Login | Oturum açılışında başlat | Apple's Turkish uses "Oturum Açıldığında Aç". "açılışında" is understandable but is not Apple's wording. | Oturum açıldığında başlat |
| `settings.launchAtLogin.approvalInfo` | iqamah | Iqamah is asking to launch at login… | Iqamah oturum açılışında başlatılmak istiyor… | Same as above. The path (Sistem Ayarları → Genel → Oturum Açma Öğeleri) is now verified and correct. | Iqamah oturum açıldığında başlatılmak istiyor. Lütfen Sistem Ayarları → Genel → Oturum Açma Öğeleri bölümünden onaylayın. |
| `settings.launchAtLogin.error` | iqamah | Couldn't enable start at login: %@… | Oturum açılışında başlatma etkinleştirilemedi… | Same as above. | Oturum açıldığında başlatma etkinleştirilemedi: %@. … |
| `adhaan.name.fajrRecording` | (see must-fix) | | | | |
| `calc.method.jafari.name` | IqamahCore | Ja'fari (Shia outside Iran) | Caferi (İran dışındaki Şii) | The adjective is left dangling ("the Shia [one] outside Iran"). | Caferi (İran dışındaki Şiiler) |
| `Unmute all adhaan sounds` | iqamah | Unmute all adhaan sounds | Tüm ezan seslerinin sesini aç | Redundant ("the sound of the sounds"). | Tüm ezan seslerini aç |
| `Adhaan muted — tap to unmute` | iqamah | Adhaan muted… | Ezan sessizde — … | "sessizde" is colloquial and odd as a state label. | Ezan sessize alındı — sesi açmak için dokunun |
| `Mute this prayer` | iqamah | Mute this prayer | Bu namazı sessize al | Reads as "silence the prayer itself", which is odd and slightly irreverent. The tray also serves the Sunrise tone, so I used a neutral wording. | Bu vakti sessize al |
| `Unmute this prayer` | iqamah | Unmute this prayer | Bu namazın sesini aç | Same as above. | Bu vaktin sesini aç |
| `%@ · playing` | iqamah | %@ · playing | %@ · çalıyor | The ezan is *okunur* (recited), not *çalınır* (played like music). The comment says this line is used only for the adhaan. | %@ · okunuyor |
| `Optical aid` | iqamah | Optical aid | Optik yardım | Calque. The Turkish astronomy term is *optik araç* (binoculars or telescope). | Optik araç |
| `Optical aid needed` | iqamah | Optical aid needed | Optik yardım gerekir | Same as above. | Optik araç gerekir |
| `hilal.visibility.C` | IqamahCore | May need optical aid | Optik yardım gerekebilir | Same as above. | Optik araç gerekebilir |
| `Final` | iqamah | Final | Son | "Son" reads as "last" in a column header. | Nihai |
| `Calc'd → adj → Final` | iqamah | Calc'd → adj → Final | Hesap → düzeltme → Son | Keeps the legend consistent with the new column header. | Hesap → düzeltme → Nihai |
| `Iftar lead time: %lld min` | iqamah | Iftar lead time: %lld min | İftar öncesi süre: %lld dk | Vague: it does not say that this sets a notification. | İftardan önce bildirim: %lld dk |
| `Suhoor lead time: %lld min` | iqamah | Suhoor lead time: %lld min | Sahur öncesi süre: %lld dk | Wrong reference point. "Sahur öncesi" means before suhoor *starts*, but the setting counts back from the *end* of suhoor. | Sahur bitiminden önce bildirim: %lld dk |
| `Keep current` | iqamah | Keep current | Mevcut kalsın | Ungrammatical as a button: it has no object. | Mevcut şehri koru |
| `Notify me on Hilal Watch evening` | iqamah | Notify me on Hilal Watch evening | Hilal Gözlemi akşamı bildir | Can be parsed as "report the Hilal Watch evening". | Hilal Gözlemi akşamında bana bildir |
| `Sunrise at %@` | iqamah | Sunrise at %@ | Güneş %@ saatinde doğuyor | Present progressive is wrong for a row that may already have passed. This also aligns with `prayerRow.a11y.atTime`. | Güneş, saat %@ |
| `prayerRow.a11y.adjusted` | iqamah | adjusted %lld min | %lld dk düzeltildi | This is a spoken VoiceOver part, so the full word reads better. | %lld dakika düzeltildi |
| `Prayer haptics` | IqamahWatch | Prayer haptics | Namaz titreşimi | "Prayer vibration" is odd; the toggle is for haptics *at prayer time*. | Namaz vakti titreşimi |
| `watch.qibla.facing` | IqamahWatch | You're facing Qibla ✓ | Kıble'ye dönüksünüz ✓ | Kıble is a common noun, so the suffix takes no apostrophe (TDK). The capital K is kept for consistency. | Kıbleye dönüksünüz ✓ |
| `Configure triggers + reminders on iPhone or Mac` | IqamahWatch | Configure triggers + reminders… | Tetikleyicileri ve hatırlatıcıları … yapılandırın | "Tetikleyici" is developer jargon. The Arabic review reached the same conclusion. | Oruç günlerini ve hatırlatıcıları iPhone'da veya Mac'te ayarlayın |

## COULD NOT JUDGE (for a future native reviewer)

1. **Uppercasing, a code issue rather than a translation issue.** `.textCase(.uppercase)` follows the environment locale and is fine. Three places use `String.uppercased()` without a locale, and on this Mac `"vakit".uppercased()` gives `VAKIT`, not `VAKİT`:
   - `HilalWatchView.swift:76`: `hilal.picker.criterion` "Kriter" would show as KRITER.
   - `QiblahView.swift:167`: the current labels Açı, Nereden and Nereye have no i, so they are safe for now.
   - `IqamahWatch/PrayerTimesTab.swift:102-103`: Hijri month and day names, for example ZILHICCE and REBIÜLEVVEL.

   Please check on a tr device, or switch these to `uppercased(with: locale)`.
2. **Civil / Tabular.** "Sivil" and "Tablolu" match CLDR's descriptive words. Apple's own Turkish calendar names tell the variants apart only by epoch ("Hicri Takvim (16 Temmuz 622)"), so neither choice is clearly wrong.
3. **Mab'ath (`Annual: 27 Rajab — Mab'ath an-Nabi`).** I agree with the translator's flag. Turkish Sunni usage knows 27 Recep as Miraç Kandili. "Bi'set" is the Turkish word for the start of prophethood, and Azerbaijani/Caferi usage has "Məbəs bayramı". "Mebas (peygamberliğin başlangıcı)" is acceptable; a Caferi speaker should confirm it.
4. **"Sünnet vakitleri" vs "Nafile namaz vakitleri".** In everyday Turkish, *sünnet namazı* means the sunnah rakats attached to the farz prayers. Teheccüd and Kuşluk are usually called *nafile*. The glossary requires Sünnet, and the Arabic review left the same question open.
5. **`calc.method.mwl.name` "Müslüman Dünya Birliği".** This looks like a calque. Turkish sources more often say "Dünya İslam Birliği" or "Rabıta" (TDV: Râbıtatü'l-Âlemi'l-İslâmî). I could not confirm which is established, so I did not change it.
6. **`calc.method.egypt.name` "Mısır Genel Etüt Kurumu".** "Survey" means land survey, so "Mısır Genel Harita/Ölçme Kurumu" may be closer. No established Turkish name is known.
7. **`Fasting is forbidden today` "yasaktır".** In Hanafi fiqh, the majority view in Turkey, fasting on the Eid days is *tahrîmen mekruh* and the Shafi'i view is haram. Neutral "yasaktır" is a reasonable lay rendering. An owner or scholar should decide whether a fiqh term is wanted.
8. **`watch.locationSetup.enableInSettings` "Watch Ayarları'nda".** This may be read as the iPhone Watch app rather than the watch's own Ayarlar app. The English is equally ambiguous.
9. **`from %@` "Başlangıç: %@".** This is acceptable. "%@ konumundan" is an option, but it is awkward with a placeholder.
10. **The "Have you moved?" alerts ("%1$@ civarında görünüyorsunuz…").** These are understandable but slightly calqued. "Görünüşe göre %1$@ civarındasınız" is more idiomatic. They were not changed because the fallback "bulunduğunuz yer" interacts with the sentence.
11. **Complication fit for "%1$lld sa %2$lld dk" ("2 sa 14 dk").** Check the length on a small watch face.
12. **"Yeni ay" vs "Yeniay".** TDK spelling for `moon.phase.newMoon` should be checked.
13. **`Eyyâm-ı Bîz` circumflexes.** The Diyanet spelling of this term varies, so a native reader should confirm the form.

## Glossary choices (only where I disagree)

- **`fajr`:** keep İmsak, and add the alts "Sabah ezanı" and "Sabah namazı" so the adhaan-name fix passes the gate. Bare "Sabah" ("morning") is deliberately not an alt. This change is in `glossary-fixes.json`.
- **`crescent`:** remove the alt "yeni ay" (must-fix above). This change is in `glossary-fixes.json`.
- **`live-activity`:** no change to the term. I verified it against Apple's Turkish ("Canlı Etkinlikleri"), and the note is updated in `glossary-fixes.json`.
- I agree with every other term, including the Diyanet prayer names, Kuşluk, Teheccüd, Berat Kandili, Arefe, Teşrik, Aşure and the Hijri month names. `calc-mwl` and `calc-egypt` are listed under could-not-judge above.

## Translator's flagged doubts (read after the verdicts)

I agree with the flags on Mab'ath, MWL, Egypt and uppercasing. On uppercasing I found the concrete code sites; see could-not-judge item 1. Live Activity and the Settings paths are now verified correct. The exception is "Oturum açılışında", which differs from Apple's "Oturum Açıldığında" and is fixed. For `e.g. 1:30 PM` the translator chose "1:30 ÖS", but the system format puts ÖS first, so it is fixed. For `Adj / Calc'd / Final`, I changed only "Son" to "Nihai".
