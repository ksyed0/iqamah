# Dutch (nl) independent review

Reviewer: a different model from the translator, reviewing as a careful Dutch linguist with knowledge of Islamic terms. No native speaker was involved.

**Verdict: needs fixes (small).** The translation is good overall: it reads naturally, the register is a consistent informal "je", Apple terms are correct (Annuleer, Bewaar, Gereed, Ga door, Stop Iqamah, Open bij inloggen, Systeeminstellingen, Privacy en beveiliging, Locatievoorzieningen, toegangsscherm), plurals (one/other) are correct and placeholders are intact everywhere. Religious terms are respectful and follow the glossary, with no secular paraphrase. The fixes are about who the subject of a sentence is, a few literal phrasings, and consistency.

Counts: 431 entries reviewed (398 own + 33 mirrors, which inherit their source). **MUST-FIX 2, SHOULD-IMPROVE 12, COULD-NOT-JUDGE 8.** All 14 are applied in `fixes.json`. No glossary changes, so there is no `glossary-fixes.json`.

## MUST-FIX

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| On launch, check your current location and offer to switch cities if you've moved. | iqamah | On launch, check … offer to switch cities … | Controleer bij het openen je huidige locatie en bied aan van stad te wisselen … | The imperative makes the user the subject: "you check, and *you offer* to switch cities", which is nonsense. In English the app is the one that checks. | Bij het openen wordt je huidige locatie gecontroleerd en wordt voorgesteld van stad te wisselen als je je hebt verplaatst. |
| On launch, check your current location and prompt to switch cities if you've moved more than 25 kilometers … | iqamah | … prompt to switch cities … | Controleer … en vraag of je van stad wilt wisselen … | Same problem: the user is told to ask themselves. | Bij het openen wordt je huidige locatie gecontroleerd en wordt gevraagd of je van stad wilt wisselen als je je meer dan 25 kilometer van je opgeslagen stad hebt verplaatst. |

## SHOULD-IMPROVE

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| Appearance | iqamah | Appearance | Weergave | Clashes with the section header "Display", which is also "Weergave": the Weergave picker sits inside the Weergave section. | Uiterlijk |
| Show Sunnah Times | iqamah | Show Sunnah Times | Toon sunnah-tijden | Inconsistent capitalisation: "Sunnah-tijden" everywhere else and in the glossary. | Toon Sunnah-tijden |
| e.g. 1:30 PM | iqamah | e.g. 1:30 PM | bijv. 1:30 PM | The nl 12-hour format renders "p.m." (CLDR nl), so this example would not match what the app shows. | bijv. 1:30 p.m. |
| Mute this prayer | iqamah | Mute this prayer | Demp dit gebed | Reads literally as "silence this prayer", which is odd for a prayer. What gets muted is its adhan. | Demp adhan voor dit gebed |
| Unmute this prayer | iqamah | Unmute this prayer | Zet dit gebed weer aan | Reads as "turn this prayer back on". | Zet adhan voor dit gebed weer aan |
| TIME FOR PRAYER | iqamah | TIME FOR PRAYER | TIJD VOOR GEBED | Missing the article, so it reads like a headline in telegram style. | TIJD VOOR HET GEBED |
| Iqamah v1.6 uses your exact GPS position and authoritative timezone … | iqamah | authoritative timezone | gezaghebbende tijdzone | "Gezaghebbend" is used of people and institutions. Applied to a time zone it is a machine-literal rendering. | … en de officiële tijdzone … |
| betaNotice.title | iqamah | Translation preview | Voorbeeld van vertaling | "Voorbeeld" reads as "example (of a translation)". | Voorlopige vertaling |
| betaNotice.message | iqamah | This translation is a preview … Help us improve it … | Deze vertaling is een voorbeeld … Help ons verbeteren … | Same "voorbeeld" problem. "Help ons verbeteren" also drops the object ("it"). | Deze vertaling is voorlopig en kan fouten bevatten. Help ons haar te verbeteren door te melden wat er niet klopt. |
| notification.hilal.body | IqamahCore | Look for the crescent moon ~30 minutes after sunset. | Zoek naar de maansikkel ~30 minuten na zonsondergang. | "Zoek naar" suggests searching for a lost object. For sky-watching, "uitkijken naar" is the idiomatic verb. | Kijk ~30 minuten na zonsondergang uit naar de maansikkel. |
| watch.qibla.facing | IqamahWatch | You're facing Qibla ✓ | Je bent naar de Qibla gericht ✓ | 30 characters on a watch line, against 22 in English. A shorter form exists with the same meaning. | Gericht op de Qibla ✓ |
| Configure triggers + reminders on iPhone or Mac | IqamahWatch | triggers + reminders | Stel meldingen en herinneringen in … | "Triggers" are what turns Fasting Mode on (Ramadan, the weekly days, annual fasts), not notifications. "Meldingen en herinneringen" says the same thing twice. | Stel schema en herinneringen in op iPhone of Mac |

## COULD-NOT-JUDGE (for a future native reviewer)

| key / term | current | doubt |
|---|---|---|
| calc.method.mwl.name / calc-mwl | Moslimwereldliga | It is unclear whether Dutch media use "Moslim Wereldliga", "Islamitische Wereldliga" or the English name. Check usage. |
| Optical aid (short) | Hulpmiddel | It drops "optisch". It is fine if space allows nothing more. "Opt. hulpmiddel" is a possible alternative. |
| qiblah.panel.bearing | Peiling | This is the correct navigational term, but it is homonymous with "poll". "Richting" is friendlier, but "Qibla-richting" is already the title. |
| qiblah.panel.makkah | Mekka al-Mukarramah | It mixes the Dutch city name with the Arabic epithet. "Makkah al-Mukarramah" may be preferred by Dutch Muslims. |
| Iftar/Suhoor lead time | Voorlooptijd iftar/suhoor | The term is understandable but technical. "Melding vooraf" may be more natural. |
| Live Activity (Dynamic Island) | Live activiteit | The translator verified the macOS spelling "Live activiteiten". Standard Dutch would hyphenate it ("live-activiteit"), so check what iOS shows. |
| Friday/Saturday alone is discouraged | wordt afgeraden | This is neutral wording for makruh. A doctrinal check is welcome, though I see no error. |
| complication.countdown.hoursMinutes | %1$lldu %2$lldm | It mixes "u" (uur) with "m". "m" may be read as metre. "2u 14m" is common in informal Dutch, but a native speaker might prefer "2 u 14 min" if it fits. |

## Glossary choices

I agree with every term in `glossary.json`: the international transliterations (Fajr, Dhuhr, Asr, Maghrib, Isha), lower-case adhan, suhoor and iftar mid-sentence, Qibla, Mekka, Kaaba, maansikkel, Hijri, "Suikerfeest / Offerfeest" alongside the Arabic names, and the Van Dale spellings sjiitisch and soennitisch. The only open point is the MWL name, listed under could-not-judge. No glossary-fixes file was written.

## Translator's flagged doubts (read after forming the verdicts above)

I agree with the translator's choices for every flagged item. Specifically:

- "Ben je op een andere locatie?" is a good choice for "Have you moved?".
- "Vasten is vandaag verboden" correctly conveys a prohibited fast (Eid, Tashriq).
- "Sjiitische traditie: herdenkingsdag" is respectful.
- "Herstel", "Annuleer" and "Bewaar" match Apple's Dutch.
- "Bolle maan" is acceptable for gibbous.
- "Magh." works as the banner abbreviation.
