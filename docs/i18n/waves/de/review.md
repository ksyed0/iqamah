# German (de) translation review

Reviewer: independent model review (not the translator). No native speaker was available. This is a linguistic review at near-native level with Islamic-terminology knowledge.

## Verdict: needs fixes (minor)

The translation is good overall. Register is consistent: informal "du" where a second person is needed, and Apple-style infinitives elsewhere. All 431 entries are present, and placeholders and plural structures are intact. I diffed the type and count of every placeholder, and the plural/substitution structure, against the English source, both before and after merging `fixes.json`. There were 0 mismatches. Religious terms are respectful, with no secularising paraphrase. A few strings are ungrammatical or ambiguous, and there are some idiom and consistency issues.

| | Count |
|---|---|
| Entries reviewed | 431 (plus 33 mirror keys) |
| MUST-FIX | 5 |
| SHOULD-IMPROVE (applied in fixes.json) | 34 |
| COULD-NOT-JUDGE | 11 |
| Entries in fixes.json | 39 |
| Glossary changes (glossary-fixes.json) | 2 (hijri, calc-mwl) |

## MUST-FIX

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `%@ adjustment: %lld minutes` | iqamah | %1$@ adjustment: %2$#@minutes@ | %1$@ Anpassung: … | Ungrammatical: "Fadschr Anpassung" is a broken open compound with no hyphen or case. | Anpassung für %1$@: %2$#@minutes@ |
| `Final` | iqamah | Final | Endzeit | Wrong meaning. In a prayer app "Endzeit" reads as the *end* of the prayer window, but the column is the adjusted (final) time. | Ergebnis |
| `Calc'd → adj → Final` | iqamah | Calc'd → adj → Final | Ber. → Anp. → Endzeit | Same as above, and it must match the column header. | Ber. → Anp. → Ergebnis |
| `Prayer haptics` | IqamahWatch | Prayer haptics | Haptik bei Gebet | Ungrammatical: missing article, and "during prayer" is the wrong sense. | Haptik zur Gebetszeit |
| `hilal.share.text` | iqamah | … %2$@ of globe easily visible … | %2$@ der Erde gut sichtbar | Missing preposition: "12 % der Erde gut sichtbar" does not parse as "visible on 12 % of the Earth". | Hilal-Sichtung · %1$@ · auf %2$@ der Erde gut sichtbar · via Iqamah |

## SHOULD-IMPROVE (all applied in fixes.json)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Auto-detect if I move > 25 km` | iqamah | Auto-detect if I move > 25 km | …wenn ich mich > 25 km bewege | "sich bewegen" means physical motion, not distance from the saved city. | Automatisch erkennen, wenn ich mich > 25 km entferne |
| `Civil` | iqamah | Civil | Zivil | Verified against Apple/CLDR (`Locale("de")`): "Bürgerlicher Hidschra-Kalender (tabellarisch)". "Zivil" reads as civilian/military. | Bürgerlich |
| `The Hanafi school uses…` | iqamah | The Hanafi school uses a different shadow length calculation. | Die Hanafi-Schule … | The usual German term is the adjective plus "Rechtsschule". | Die hanafitische Rechtsschule berechnet die Schattenlänge anders. |
| `Friday alone is discouraged…` | iqamah | Friday alone is discouraged. … | Allein am Freitag zu fasten wird nicht empfohlen. … | "Allein" is ambiguous ("fasting by yourself"). "wird nicht empfohlen" weakens makruh; the German fiqh rendering is "unerwünscht". | Nur am Freitag zu fasten ist unerwünscht. Erwäge, den Donnerstag oder den Samstag hinzuzufügen. |
| `Saturday alone is discouraged…` | iqamah | Saturday alone is discouraged. … | Allein am Samstag … | Same as the Friday string. | Nur am Samstag zu fasten ist unerwünscht. Erwäge, den Freitag hinzuzufügen. |
| `TIME FOR PRAYER` | iqamah | TIME FOR PRAYER | ZEIT FÜR DAS GEBET | Literal. "Zeit zum Gebet" is the idiom, and it is shorter. | ZEIT ZUM GEBET |
| `from %@` | iqamah | from %@ | von %@ | Under a bearing ("136° von Berlin") German needs "von … aus". | von %@ aus |
| `qiblah.panel.bearing` | iqamah | Bearing | Peilung | Nautical jargon. "Richtung" is what German Qibla apps use, and it pairs with Von/Nach. | Richtung |
| `NEXT` | iqamah | NEXT | NÄCHSTES | The neuter form is wrong when the badge marks Sonnenaufgang (masculine), as the translator noted. The badge has no fixed width (PrayerTimesComponents.swift:510, PrayerRowMobileView.swift:88). | ALS NÄCHSTES |
| `moveAlert.currentLocationFallback` | iqamah | your current location | deiner aktuellen Umgebung | Semantically empty in context ("als wärst du in deiner aktuellen Umgebung, etwa 42 km von X entfernt"). The new text reads well in the iOS template and in the watch template ("Du scheinst in einer anderen Gegend zu sein, ca. …"). | einer anderen Gegend |
| `Adhaan muted — tap to unmute` | iqamah | Adhaan muted — tap to unmute | … – zum Aufheben tippen | Unclear what is being "aufgehoben". | Adhan stummgeschaltet – zum Einschalten tippen |
| `Annual: First 9 of Dhul-Hijjah` | iqamah | Annual: First 9 of Dhul-Hijjah | Jährlich: Die ersten 9 Tage … | A noun phrase after a colon takes lowercase. | Jährlich: die ersten 9 Tage des Dhul-Hidscha |
| `Tap to set adhaan for %@` | iqamah | | Zum Festlegen des Adhan für %@ tippen | Genitive of a masculine noun needs -s. | Zum Festlegen des Adhans für %@ tippen |
| `Unmute %@ adhaan` | iqamah | | Stummschaltung des Adhan für %@ aufheben | Same genitive problem. | Stummschaltung des Adhans für %@ aufheben |
| `Unmute all adhaan` | iqamah | | Stummschaltung des Adhan für alle Gebete aufheben | Same genitive problem. | Stummschaltung des Adhans für alle Gebete aufheben |
| `Hijri Calendar` | iqamah | Hijri Calendar | Hidschri-Kalender | Apple/CLDR German uses "Hidschra-Kalender" (verified via `Locale("de").localizedString(for: .islamicUmmAlQura)` and others). See glossary-fixes. | Hidschra-Kalender |
| `Hijri day offset: %@%lld` | iqamah | | Hidschri-Tagesversatz: … | Hijri term change. | Hidschra-Tagesversatz: %1$@%2$lld |
| `Receive a notification ~30 min…` | iqamah | | … des Hidschri-Monats … | Hijri term change. | … am 29. des Hidschra-Monats erhalten |
| `hilal.monthLabel` | iqamah | | … des nächsten Hidschri-Monats | Hijri term change. | %@ – bestätigt den Beginn des nächsten Hidschra-Monats |
| `error.hijriConversionFailed` | IqamahCore | | … in den Hidschri-Kalender … | Hijri term change. | %@ konnte nicht in den Hidschra-Kalender umgerechnet werden |
| `calc.method.mwl.name` | IqamahCore | Muslim World League | Muslimische Weltliga | The established German name is "Islamische Weltliga"; "Muslimische" is a calque. See glossary-fixes. | Islamische Weltliga |
| `notification.fasting.iftar.title` | IqamahCore | %@ Iftar approaches | %@ Iftar naht | "naht" is archaic or poetic. | %@ Bald ist Iftar |
| `notification.fasting.tomorrow.title` | IqamahCore | 🕗 Fasting tomorrow | 🕗 Morgen wird gefastet | The impersonal passive sounds like an order. | 🕗 Morgen ist Fastentag |
| `Location needed\nfor Qibla` | IqamahWatch | Location needed / for Qibla | Standort nötig / für Qibla | Missing article ("die Qibla"); it still fits two short lines. | Standort nötig\nfür die Qibla |
| `complication.countdown.hoursMinutes` | IqamahWatchWidget | %1$lldh %2$lldm | %1$lld Std. %2$lld Min. | The comment says "very short", and this is 14+ characters. SI "h"/"min" is standard German (DIN) and much shorter. | %1$lld h %2$lld min |
| `complication.countdown.minutes` | IqamahWatchWidget | %lldm | %lld Min. | Consistency with the line above. | %lld min |
| `menu.moonSighting` | iqamah | Moon Sighting… | Mondsichtung… | Apple German menus use NBSP + "…" (verified in AppKit de loctables: "Sichern unter …", "Exportieren …"). | Mondsichtung … |
| `Computing…` | iqamah | | Wird berechnet … | A normal space can wrap before the ellipsis. Use NBSP as Apple does. | Wird berechnet … |
| `Detecting location…` | iqamah | | Standort wird erkannt … | NBSP. | Standort wird erkannt … |
| `Generating…` | iqamah | | Wird erstellt … | NBSP. | Wird erstellt … |
| `Loading cities…` | iqamah | | Städte werden geladen … | NBSP. | Städte werden geladen … |
| `Loading…` | iqamah | | Wird geladen … | NBSP. | Wird geladen … |
| `Updating…` | IqamahWatch | | Wird aktualisiert … | NBSP. | Wird aktualisiert … |
| `watch.locationSetup.detecting` | IqamahWatch | | Standort wird erkannt … | NBSP. | Standort wird erkannt … |

Deliberate split: the watch adjustment stepper (`%@: %@%lldm`) keeps "Min." ("Fadschr: +2 Min."). Only the complications switch to "h"/"min", because complications have the tightest width. Both forms are correct German.

## COULD-NOT-JUDGE (for a future native reviewer)

| key / term | current | question |
|---|---|---|
| Transliteration policy (fajr, isha, rajab, dhul-hijjah vs tahajjud, dhuhr, calc-jafari) | Fadschr, Ischa, Radschab, Dhul-Hidscha alongside Tahajjud, Dhuhr, Ja'fari | The scheme is mixed: dsch/sch next to English-style Latin. Both occur among German Muslims. A native reviewer should decide whether to unify on one scheme, for example Fadschr/Ischa/Tahadschud/Dschafari, or Fajr/Isha/Tahajjud/Ja'fari. Not changed. |
| suhoor | Suhur | Sahur is very common among Turkish-German Muslims, who are the largest group. |
| adhan | Adhan | Ezan is common among Turkish-German Muslims. |
| `Hilal Watch` | Hilal-Sichtung | Acceptable. "Hilal-Beobachtung" would be closer to "Watch". |
| `watch.locationSetup.enableInSettings` | Watch-Einstellungen | Which settings surface is meant (the watch's own Einstellungen app, or the Watch app on iPhone)? Not verified. |
| Apple terms: Ortungsdienste, Datenschutz & Sicherheit, Sperrbildschirm, Live-Aktivität, Mitteilungen | as written | They match my knowledge of Apple's German UI, but I did not find them in the on-disk loctables I searched. "Anmeldeobjekte" was verified by the translator. |
| `qibla.visionOS.worldTrackingUnsupported` | World Tracking | Apple's German visionOS term is unknown. |
| `adhaan.name.tone_hero` | Held | Apple keeps its own tone names in English in German UI. "Hero" may be preferable. |
| `popover.moon.lastQuarter` | 3. Viertel | German astronomy says "letztes Viertel". "3. Viertel" mirrors English but is unusual, and no short alternative fits well. |
| `qiblah.panel.makkah` | Mekka al-Mukarrama | It mixes the German exonym with an Arabic epithet. It is common, but "Makka al-Mukarrama" or "das ehrwürdige Mekka" are options. |
| `29th Evening` / `hilal.evening.d29` | 29. Abend | "Abend des 29." is more natural, but "29. Abend" is kept because it is a segmented-picker label. |

## Translator's flagged doubts (NOTES.md), my rulings

- Suhur, Adhan, Tahajjud, Ayyam al-Bid, Lailat al-Bara'a: acceptable; see could-not-judge for Suhur and Adhan.
- "wird nicht empfohlen" for makruh: changed to "unerwünscht", together with "Nur am …".
- "verboten" for forbidden fasting days: fine. It is accurate (haram) and respectful.
- "Schiitische Tradition: Gedenktag" (Tasu'a): respectful and accurate.
- Opferfest / Fastenbrechenfest with the Arabic name in brackets: good choice.
- currentLocationFallback: changed to "einer anderen Gegend".
- NEXT gender: changed to "ALS NÄCHSTES".
- "Automatisch" for system appearance: correct Apple term.
- Final/Calc'd/Adj: "Ber." and "Anp." are fine; "Endzeit" changed.
- Dreiviertelmond, Hohe Auflösung, HMNAO wording, Karatschi/Teheran, Maghr: fine.
- Hijri: "Hidschri" changed to the Apple/CLDR "Hidschra".

## Glossary view (only where I disagree)

- **hijri**: "Hidschra" (Hidschra-Kalender, Hidschra-Monat), not "Hidschri". This is Apple/CLDR German, verified with `Locale("de")`, and "Hidschri" is uncommon as a German compound element. Written to glossary-fixes.json.
- **calc-mwl**: "Islamische Weltliga", the established German name. "Muslimische Weltliga" is kept as an alt. Written to glossary-fixes.json.
- **calc-egypt**: the alt "Ägypt" is not a German word form and is harmless but meaningless. I suggest dropping it. Not written, since it has no effect on strings.
- **arafah**: "Arafat" is fine. "Tag von Arafa" is equally common.
- All other term choices are acceptable.
