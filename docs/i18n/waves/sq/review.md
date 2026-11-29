# Albanian (sq) independent review

Reviewer: a different model from the translator. I am not a native speaker, and Albanian is a low-resource language for me. I changed a string only when I was confident. Anything that depends on regional Muslim usage in Albania, Kosovo or North Macedonia is listed under COULD-NOT-JUDGE.

**Verdict: needs fixes.** The translation is generally sound. It is idiomatic and consistent, the placeholders are intact, and the one/other plurals are right. The religious register is respectful, with the established Albanian Muslim terms: namaz, ezan, kibla, syfyr, iftar, Ramazan, Bajram, sexhade and mezheb. After `fixes.json` is applied, I consider it shippable as Beta.

**Counts:** 431 entries reviewed. The 33 mirror rows in the Watch, LiveActivity and Widget catalogs carry no own translation. 4 MUST-FIX, 29 SHOULD-IMPROVE applied, 13 COULD-NOT-JUDGE. `fixes.json` has 33 entries. A script checked that the specifier multiset, the leaf structure, the plural categories and the states are unchanged. `glossary-fixes.json` has 3 terms.

Verified against primary data: on this Mac, Foundation `DateFormatter` with locale `sq_AL` formats 13:30 as `1:30 m.d.` (AM `p.d.`, PM `m.d.`). The same formatter writes weekday names in lowercase (`e diel`).

## MUST-FIX

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `moon.phase.a11y` | iqamah | %1$@, %2$#@days@ (one/other: %arg days old) | %1$@, %2$#@days@ — one: %arg ditë e vjetër / other: %arg ditë të vjetra | The "other" form reads "N old days", not the moon's age. The "one" form agrees with nothing. | `%1$@, mosha: %2$#@days@` — one: `%arg ditë`, other: `%arg ditë` |
| `Mute all adhaan` | iqamah | Mute all adhaan | Hiq zërin e të gjithë ezaneve | Agreement. `ezan` has the plural `ezane` and is ambigeneric, so it takes the feminine plural, like the translator's own `Të gjitha qytetet`. | Hiq zërin e të gjitha ezaneve |
| `Unmute all adhaan` | iqamah | Unmute all adhaan | Kthe zërin e të gjithë ezaneve | Same agreement error. | Kthe zërin e të gjitha ezaneve |
| `e.g. 1:30 PM` | iqamah | e.g. 1:30 PM | p.sh. 1:30 MD | The example does not match what the system prints: the sq formatter gives `1:30 m.d.` (checked). | p.sh. 1:30 m.d. |

## SHOULD-IMPROVE (all applied in fixes.json)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Sunnah Times` | iqamah | Sunnah Times | Kohët e synetit | In everyday Albanian, `synet` is the usual word for circumcision. Islamic literature writes `Suneti` (Kur'ani dhe Suneti). This is high priority for the native reviewer (see glossary). | Kohët e sunetit |
| `Show Sunnah Times` | iqamah | Show Sunnah Times | Shfaq kohët e synetit | same | Shfaq kohët e sunetit |
| `Sunnah Times, collapsed. Tap to expand.` | iqamah | … | Kohët e synetit, të palosura… | same | Kohët e sunetit, të palosura. Trokit për t'i zgjeruar. |
| `Sunnah Times, expanded. Tap to collapse.` | iqamah | … | Kohët e synetit, të zgjeruara… | same | Kohët e sunetit, të zgjeruara. Trokit për t'i palosur. |
| `Sunnah` | IqamahWatch | Sunnah | Syneti | same | Suneti |
| `Sunni Sunnah fast` | iqamah | Sunni Sunnah fast | Agjërim synet sunit | `synet` + `sunit` side by side reads machine-literal, and `synet` is ambiguous. | Tradita sunite: agjërim sunet (parallels the Shia caption "Tradita shiite: ditë përkujtimi") |
| `Friday alone is discouraged…` | iqamah | … Thursday or Saturday. | …të Premten … të Enjten ose të Shtunën. | Albanian writes weekdays in lowercase (the system formatter does too). | Agjërimi vetëm të premten nuk këshillohet. Mendo ta shtosh të enjten ose të shtunën. |
| `Saturday alone is discouraged…` | iqamah | … | …të Shtunën … të Premten. | same | Agjërimi vetëm të shtunën nuk këshillohet. Mendo ta shtosh të premten. |
| `On launch, check … if you've moved.` | iqamah | describes what the app does | Gjatë nisjes, kontrollo … dhe ofro … | The 2sg imperative tells the user to check, which changes the meaning: the app does the checking. | Në nisje, kontrollohet vendndodhja jote aktuale dhe ofrohet ndërrimi i qytetit nëse je zhvendosur. |
| `On launch, check … more than 25 kilometers …` | iqamah | tooltip | Gjatë nisjes, kontrollo … dhe pyet … | same | Në nisje, kontrollohet vendndodhja jote aktuale dhe, nëse je zhvendosur më shumë se 25 kilometra nga qyteti i ruajtur, pyetesh nëse do ta ndërrosh qytetin. |
| `until %@ at %@` | iqamah | until %1$@ at %2$@ | deri te: %1$@, ora %2$@ | The colon is not needed: `te` governs the nominative, and the prayer names arrive in the nominative (deri te Ikindia). | deri te %1$@, në %2$@ |
| `NEXT` | iqamah | NEXT | TJETRI | `tjetri` means mainly "the other one". The rest of the app says "namazi i radhës". | I RADHËS |
| `Not visible` | iqamah | Not visible | Jo e dukshme | Calque. The natural adjective is `e padukshme`. | E padukshme |
| `hilal.visibility.D` | IqamahCore | Not visible | Jo e dukshme | same, keeps the two in step | E padukshme |
| `Keep current` | iqamah | Keep current | Mbaj aktualin | Elliptical and unclear in an alert button. | Mbaj qytetin aktual |
| `menu.quit` | iqamah | Quit Iqamah | Mbyll Iqamah | Albanian software uses `Dil` for Quit. `Mbyll` is Close, which is a different command on macOS. | Dil nga Iqamah |
| `Her Majesty's Nautical Almanac Office …` | iqamah | … | Zyra Detare e Almanakut … | "Nautical" modifies the almanac, not the office. | Zyra e Almanakut Detar të Madhërisë së Saj (HMNAO) … |
| `Uses crescent width W (arcminutes) …` | iqamah | arcminutes | minuta hark | The unit is `minuta harku`. | … (minuta harku) … |
| `Crescent visibility follows …` | iqamah | … even when geometrically elongated. | … edhe kur është gjeometrikisht e zgjatur. | Machine-literal: it reads "geometrically stretched". The English means the Moon–Sun elongation is sufficient. | … edhe kur largimi këndor nga Dielli është i mjaftueshëm. |
| `Iqamah is free and open source …` | iqamah | your local mosque … any charity you trust | xhaminë e vendit … çdo bamirësi që i beson | `xhamia e vendit` is unidiomatic, and `bamirësi` is the act of charity, not an organisation. | … xhaminë e lagjes, një bankë ushqimore ose çdo organizatë bamirëse që i beson. |
| `adhaanChip.a11y.selected` | iqamah | %@, selected | %@, i zgjedhur | The masculine participle clashes with feminine tone names (Zilja e xhamit, Meka). | %@, zgjedhur |
| `adhaan.name.tone_ping` | IqamahCore | Soft Ping | Pingu i butë | The definite `Pingu` reads like the cartoon penguin's name. | Ping i butë |
| `error.locationServicesRestricted` | IqamahCore | Please check parental controls … | Kontrollo kontrollin prindëror … | Repetition (kontrollo kontrollin). | … Shiko kontrollin prindëror ose cilësimet e menaxhimit të pajisjes. |
| `error.invalidAdjustment` | IqamahCore | (%2$@ to %3$@) | (%2$@ deri %3$@) | Incomplete range phrase. | (nga %2$@ deri në %3$@) |
| `notification.prayerTime.watchTitle` | IqamahCore | Time for %@ | Koha për namaz: %@ | Inconsistent with the body `Koha e namazit: %@`. `për namaz` without the article is unidiomatic. | Koha e namazit: %@ |
| `watch.qibla.turnLeft` | IqamahWatch | Turn %.0f° left | Rrotullo %.0f° majtas | `rrotulloj` is transitive (rotate something). The user turns themself: `kthehu`. | Kthehu %.0f° majtas |
| `watch.qibla.turnRight` | IqamahWatch | Turn %.0f° right | Rrotullo %.0f° djathtas | same | Kthehu %.0f° djathtas |
| `Next prayer countdown on your watch face.` | IqamahWatchWidget | watch face | në fytyrën e orës tënde | Calque. | … në ekranin e orës tënde. |
| `qibla.visionOS.worldTrackingUnsupported` | iqamah | World tracking … | Gjurmimi i botës … | Machine-literal: "tracking of the world". | Gjurmimi i hapësirës përreth nuk mbështetet në këtë pajisje. |

## COULD-NOT-JUDGE (for a future native reviewer)

1. **Fajr = "Sabahu" vs "Imsaku" (highest priority).** The vaktia timetables of KMSH (Albania) and BIK (Kosovo) list both Imsaku and Sabahu. In some of them, Imsaku is the dawn (Fajr-start) time this app computes, and Sabahu is a later recommended prayer time. A user who compares the app's "Sabahu" with the local takvim may see a 30–40 minute discrepancy. That matters for `Suhoor ends … — Sabahu në %@`. The name of the prayer is correctly Sabahu, but the time label may need Imsaku. Not changed.
2. **Synet vs Sunet:** I applied `sunet` (see above). A native reviewer should confirm that Albanian Muslim readers prefer `suneti`, and decide whether `Namazet nafile` is a better heading for Tahajjud/Duha.
3. **Tehexhudi / Duhaja:** spellings not verified (Tehexhud, Duha, Kushluk/Duha namazi are all possible).
4. **Kaaba vs Qabeja:** in Albanian Islamic writing, `Qabeja` is probably the established form (alt "Qabe"). Not changed.
5. **Gibbous phases** ("Pothuajse e plotë, në rritje/zbehje") and the "Çerek 1 / Çerek 3" popover abbreviations: there is no standard I can confirm.
6. **`Final`, `Llog.`, `Rreg.`** column headers: these are acceptable but invented abbreviations.
7. **`Nise gjatë hyrjes` (Launch at Login):** it is understandable. "Hape gjatë hyrjes në sistem" may read better.
8. **`deri te tjetri` (until next):** "tjetri" has the same problem as NEXT. I left it alone because of the width constraint and because "deri te namazi i radhës" may not fit the iPad caption.
9. **`Kohët` tab title:** Albanian Muslims often call prayer times `vaktet` (timetable: vaktia). That is a register decision.
10. **Xhaferi (Ja'fari), Hanbeli vs Shafi'i spelling mix, Teshriku, Tasua, Mab'ath an-Nabi:** transliteration conventions not verified. `Shafi'i` keeps the English apostrophe while `Hanbeli` is Albanianised. A native reviewer should unify them (e.g. shafi/maliki/hanbeli).
11. **Register:** informal `ti` throughout. It is consistent and common in Albanian apps. Some reviewers prefer `ju`.
12. **"Lidhja Botërore Myslimane" vs "Lidhja Botërore Islame"** for the Muslim World League: both are seen.
13. **Gjeodezi for "General Authority of Survey":** plausible, not verified (topografi/kadastër are alternatives).

## Glossary view (only where I disagree)

- **sunnah:** change `Syneti/Synet` to `Suneti/Sunet` because of the circumcision sense. Written in `glossary-fixes.json`.
- **eid-al-fitr / eid-al-adha:** the terms Fitër Bajrami and Kurban Bajrami are correct. Drop the alts `Bajrami i Madh` and `Bajrami i Vogël`: "Great/Small Bayram" map to different Eids in different regional usages (Turkish Büyük Bayram = Kurban), so they are the ambiguous kind of alt that glossary.md §3 forbids. Written in `glossary-fixes.json`.
- **kaaba:** consider `Qabeja` (could-not-judge, not changed).
- **fajr:** see could-not-judge item 1 (Imsaku).

I agree with the translator's other glossary choices. In particular: Dreka, Ikindia, Akshami, Jacia, Ezani, Kibla, Syfyri, Iftari, Ramazani, Nata e Beratit, Ditët e Bardha, Muharrem, Rexheb, Shaban, Sheval, Hanefi and Meka e Nderuar.

## On the translator's NOTES

The translator flagged most of the same doubts. Where I disagree:
- `deri te` takes the nominative, not the accusative, so the colon workaround is unnecessary.
- The PM marker is `m.d.`, not `MD`.
- The translator did not flag `synet` at all.
