# Italian (it): independent review

Reviewer: Claude (Opus 5.5), not the translator's model. No native speaker was available. I formed these verdicts before I read `NOTES.md`.

## Verdict: needs fixes (small)

The translation is good overall: the register is consistent (informal "tu", imperatives for actions), the religious terms are correct and respectful, the plural forms are correct (`one` / `many` "di" / `other`), the placeholders are intact, and the Apple terms match this Mac's Italian resources. Address is gender-neutral except in one string. Items I did not list were checked and are fine.

| | Count |
|---|---|
| Entries reviewed | 431 own entries, plus 33 mirrors (inherited from their source catalog) |
| MUST-FIX | 1 |
| SHOULD-IMPROVE (all applied in `fixes.json`) | 12 items covering 15 entries |
| COULD-NOT-JUDGE | 7 |
| Glossary disagreements | 0 (no `glossary-fixes.json`) |

## MUST-FIX

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Crescent visibility follows a characteristic S-shaped band…` | iqamah | …the crescent is often below the horizon or at a shallow angle… | …si trova spesso sotto l’orizzonte o un’altezza ridotta… | Broken grammar ("si trova … o un’altezza ridotta" has no preposition). It also changes the meaning: the English says "angle", the translation says "altitude". | …si trova spesso sotto l’orizzonte o forma con esso un angolo ridotto… (rest of the sentence unchanged) |

## SHOULD-IMPROVE (applied)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `29th Evening`, `30th Evening`, `hilal.evening.d29`, `hilal.evening.d30` | iqamah | 29th Evening | Sera del 29º | In Italian the day of the month is a cardinal number ("la sera del 29"). The ordinal sign reads oddly here, and the translator used the cardinal form in `Receive a notification … il 29 del mese hijri`. | Sera del 29 / Sera del 30 |
| `On launch, check your current location and offer to switch cities…` | iqamah | On launch, check … and offer to switch cities if you've moved. | All’apertura, controlla … e proponi di cambiare città … | "proponi" is second person, so it says the *user* makes the offer. The caption describes what the app does. | All’apertura, l’app controlla la posizione attuale e propone di cambiare città se ti trovi in un altro luogo. |
| `On launch, … more than 25 kilometers from your saved city.` | iqamah | (tooltip) | … e proponi di cambiare città … | Same problem. | All’apertura, l’app controlla la posizione attuale e propone di cambiare città se ti trovi a più di 25 chilometri dalla città salvata. |
| `Mute this prayer` | iqamah | Mute this prayer | Silenzia questa preghiera | "Silencing a prayer" is odd and slightly irreverent. The button mutes the adhaan. | Silenzia l’adhan di questa preghiera |
| `Unmute this prayer` | iqamah | Unmute this prayer | Riattiva questa preghiera | Reads as "re-enable this prayer", which is the wrong meaning. | Riattiva l’adhan di questa preghiera |
| `Time until %@: %@` | iqamah | Time until %1$@: %2$@ | Tempo a %1$@: %2$@ | "Tempo a Maghrib" is not idiomatic. | Tempo rimanente fino a %1$@: %2$@ |
| `Time until next prayer` | iqamah | Time until next prayer | Tempo alla prossima preghiera | Same problem. | Tempo rimanente fino alla prossima preghiera |
| `until next` | iqamah | until next | alla prossima | "Alla prossima!" is the stock phrase for "see you next time". This is the iPad header, so there is room for the full form. | alla prossima preghiera |
| `Shows prayer countdown in Dynamic Island…` | iqamah | in Dynamic Island | in Dynamic Island | Apple's Italian UI uses the article: "la Dynamic Island", "nella Dynamic Island". | …nella Dynamic Island e nella schermata di blocco… |
| `qiblah.panel.makkah` | iqamah | Makkah al-Mukarramah | La Mecca al-Mukarramah | The hybrid with the Italian article in front of an Arabic honorific is clumsy. It still passes the glossary alt "Mecca". | Mecca al-Mukarramah |
| `qiblah.panel.to` | iqamah | To | A | As an uppercase panel label, a lone "A" looks like a letter or a category, and VoiceOver reads "A: La Mecca…". | Verso |
| `watch.qibla.facing` | IqamahWatch | You're facing Qibla ✓ | Sei rivolto verso la Qibla ✓ | "rivolto" is masculine. Every other string avoids gendered address. | Sei in direzione della Qibla ✓ |

## COULD-NOT-JUDGE (for a future native reviewer)

- **`notification.prayerTime.body` / `watchTitle`:** "È ora: %@" is telegraphic. "È l’ora di %@" would be more natural, but it reads badly if %@ is "Sorgere del sole". I agree with keeping the current form unless the sunrise alert never uses this key.
- **"ore %@" for "at %@":** used throughout (`prayerRow.a11y.atTime`, `until %@ at %@`, `Sunrise at %@`, Live Activity, complication). It is correct timetable style and avoids the "alle/all’1" elision problem. VoiceOver might sound more natural with "alle", but I would not change it without a native ear.
- **`Calibrated` → "Calibrata":** its gender depends on the noun it refers to (Qibla is feminine, compass/device masculine).
- **`qiblah.panel.bearing` → "Orientamento":** "Azimut" or "Rilevamento" are the technical terms. I accept the current choice.
- **`29th` / `30th` → "29º" / "30º"** (short picker): acceptable, but "29ª" (sera) or a plain "29" are possible.
- **`moveAlert.currentLocationFallback` → "una nuova località":** fits the colon construction, though "Posizione rilevata: una nuova località" is slightly odd.
- **Login Items:** on this Mac's macOS the pane is now called "Elementi login ed estensioni". "Elementi login" matches the English source path and older releases. The owner can decide whether to update the source.

## Glossary choices

I agree with all the term choices. Specific confirmations:

- **sunrise:** "Sorgere del sole" (not "Alba", which some use for Fajr). Correct, though long for the watch.
- **Schools:** "-ita" adjectives (hanafita, shafi’ita, malikita, hanbalita) and sciita/sunnita are the standard Italian forms.
- **Hijri:** "hijri" as an invariable adjective is fine.
- **Dates and names:** "giorno di Arafat", "La Mecca", "Kaaba" and "Sunna" are all standard Italian.
- **calc-mwl:** "Lega musulmana mondiale" matches Italian usage.
- **live-activity:** "Attività in tempo reale" is Apple's Italian name.
- **Apple paths:** verified on disk ("Elementi login", "Apri al login", "Privacy e sicurezza", "Localizzazione").

The translator's `NOTES.md` doubts are all reasonable. I agree with every recorded choice except `Calibrata`, which stays undecided (listed above).
