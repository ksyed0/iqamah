# Swahili (sw) independent review

Reviewer: Claude (Opus 5.5, a different model from the translator). No native speaker was involved.
Scope: all 431 entries in `translations.json` (398 own entries plus 33 mirrors, which follow their source catalog), checked
against `work.json`, `glossary.json`, `docs/i18n/glossary.md` and the Arabic pilot notes. `NOTES.md` was read last.

## Verdict: needs fixes (small)

Overall the translation is good. It uses standard coastal Kiswahili, the polite imperative, and the right Islamic vocabulary
(Alfajiri / Adhuhuri / Alasiri / Magharibi / Isha, Adhana, Kibla, Daku, Futari, Ramadhani, Hilali, Sunna, Idi). Fasting
rulings are framed correctly (haramu for Eid and Tashriq, haipendezi for the discouraged single-day fasts), and no
religious term was turned into a generic word. Plurals are right: Swahili nouns do not change after a numeral, so
one = other ("dakika %arg", "siku %arg") is correct, and the noun-before-number word order is correct. All placeholders
are intact; the script asserted that each changed value keeps the same specifiers as the original.

| | count |
|---|---|
| MUST-FIX | 1 |
| SHOULD-IMPROVE (all applied in `fixes.json`) | 26 entries (18 items; one item covers 8 "jiji" entries) |
| COULD-NOT-JUDGE | 14 |

`fixes.json` has 27 entries: the 1 must-fix and the 26 should-improve entries. The watch-catalog mirror of `City` follows
its source in `iqamah/Localizable.xcstrings`, as the other mirrors do.

## MUST-FIX

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| sunnah.duha.subtitle | iqamah | Morning Prayer | Swala ya Asubuhi | In East African usage "swala ya asubuhi" is the everyday name for the obligatory Fajr/Subh prayer. As the subtitle of the voluntary Dhuha prayer it says "the Fajr prayer", which mixes up an obligatory prayer and a voluntary one. The comment asks for "mid-morning prayer". | Swala ya Kati ya Asubuhi |

## SHOULD-IMPROVE (all applied)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| A valid location is required to calculate the Qiblah direction. | iqamah | valid location | Eneo halali … | In an Islamic app "halali" reads as halal (religiously lawful). Use "sahihi" for valid. | Eneo sahihi linahitajika ili kukokotoa mwelekeo wa Kibla. |
| error.recovery.invalidCoordinates | IqamahCore | valid city | chagua jiji halali | Same "halali" problem; also jiji → mji (see the next item). | Tafadhali chagua mji sahihi kutoka kwenye orodha au angalia eneo lako la GPS. |
| City; Select a city; It looks like you're in … Switch your prayer-times city?; On launch … offer to switch cities …; On launch … prompt to switch cities … saved city.; settings.location.unavailable; Set City Manually (watch); watch.locationSetup.timedOut (watch) | iqamah / watch | city | jiji (8 entries) | The singular "jiji" (plural "majiji") clashes with the plural "miji" (plural of "mji") in "Inapakia miji…", "Miji Yote" and "Hifadhidata ya miji". "Mji/miji" is the generic word and also covers towns in the city list. Noun-class agreement was adjusted ("mji wa", "mji uliouhifadhi"). | Mji; Chagua mji; … Badilisha mji wa nyakati za swala?; … kubadilisha mji ikiwa umehama.; … kubadilisha mji … kutoka mji uliouhifadhi.; Eneo halipatikani — chagua mji mwenyewe; Weka Mji Mwenyewe; … ili kuchagua mji. |
| Keep current | iqamah | Keep current | Bakisha la sasa | "Bakisha" means "leave something behind/remaining" and reads machine-made; the noun is missing. | Baki na mji wa sasa |
| Sunni Sunnah fast | iqamah | Sunni Sunnah fast | Funga ya Sunna kwa Masunni | "Masunni" is colloquial and inconsistent with "Washia" in the parallel Shia caption. "Wasunni" is the form used in Swahili press. | Funga ya Sunna kwa Wasunni |
| Annual: 15 Sha'ban — Laylat al-Bara'ah | iqamah | | 15 Shaabani — Nisfu Shaaban | Two spellings of the month in one line. | Kila mwaka: 15 Shaabani — Nisfu Shaabani |
| Prayer mat facing Qiblah direction | iqamah | | Mkeka wa swala ukielekea Kibla | "ukielekea" means "if/while it faces". The label needs a relative clause. | Mkeka wa swala unaoelekea Kibla |
| Her Majesty's Nautical Almanac Office refinement … | iqamah | Her Majesty's Nautical | … ya Urambazaji ya Ukuu Wake Malkia | "Ukuu Wake Malkia" is a literal, unidiomatic rendering of "Her Majesty"; the idiomatic form is "Mtukufu Malkia". "Nautical" fits better as "ya Majini". The acronym was added so the name links to the HMNAO picker segment. | … Ofisi ya Almanaki ya Majini ya Mtukufu Malkia (HMNAO). … |
| Iqamah v1.6 uses your exact GPS position and authoritative timezone … | iqamah | authoritative timezone | saa za eneo zenye mamlaka | Literal ("time zones that have authority"). | … saa rasmi za eneo … |
| moon.phase.fullMoon | iqamah | Full Moon | Mwezi Kamili | A calque. The established Swahili term for the full moon is "mwezi mpevu". | Mwezi Mpevu |
| popover.moon.full | iqamah | Full | Kamili | Same as above (agrees with mwezi). | Mpevu |
| Mute this prayer | iqamah | | Nyamazisha swala hii | Reads as "silence the prayer itself". It is the adhan that is muted. | Nyamazisha adhana ya swala hii |
| Unmute this prayer | iqamah | | Rudisha sauti ya swala hii | Same as above. | Rudisha adhana ya swala hii |
| Configure triggers + reminders on iPhone or Mac | watch | triggers | Sanidi vichochezi … | "vichochezi" (stimulants/catalysts) is machine-literal. The triggers are the automatic-enable rules. | Sanidi kuwasha kiotomatiki na vikumbusho kwenye iPhone au Mac |
| Shows prayer countdown in Dynamic Island … | iqamah | prayer countdown | hesabu ya kuelekea swala | Awkward calque of "countdown"; "muda uliobaki hadi …" is the natural phrase. | Huonyesha muda uliobaki hadi swala inayofuata ndani ya Dynamic Island na kwenye skrini iliyofungwa siku nzima |
| Next prayer countdown on your watch face. | watch widget | | Hesabu ya kuelekea swala inayofuata … | Same as above. | Muda uliobaki hadi swala inayofuata kwenye uso wa saa yako. |
| Next prayer countdown for your location. | widget | | Hesabu ya kuelekea swala inayofuata … | Same as above. | Muda uliobaki hadi swala inayofuata kwa eneo lako. |
| error.citiesDatabaseNotFound; error.recovery.reinstall | IqamahCore | contact support | wasiliana na msaada | "wasiliana na msaada" means "contact help". Support needs a party to contact. | … wasiliana na timu ya msaada. |

## COULD-NOT-JUDGE (for a future native reviewer)

| key(s) | current | question |
|---|---|---|
| compass.* | K, Ku, M, Mg, KM, KMg, KuM, KuMg | Swahili has no settled abbreviations. "KuMg" (SW) is 4 characters, over the 2–3 limit in the comment, and "KM" may read as km. Consider Latin N/S/E/W (the gate allows it) or a native set. |
| popover.moon.firstQuarter / lastQuarter | Robo 1 / Robo 3 | "Robo 3" can be read "robo tatu" = three quarters. "Robo ya 1 / Robo ya 3" is clearer but longer; check that it fits uppercased in the popover. |
| Final; Calc'd → adj → Final | Mwisho | In a prayer table "mwisho" can read as "end time" (of the prayer window). Possible alternatives: Halisi, Jumla, Iliyorekebishwa. Needs a native ear and a width check. |
| fasting.prohibited.eidAlAdha, glossary eid-al-adha | Idi ya Adha | Coastal and Tanzanian usage is often "Idd el Hajj" / "Idi ya Hajj" / "Idi Kubwa". I agree with the translator's flag. |
| Monthly: Ayyam al-Beed (13–15) | Ayyam al-Beed | East African readers may know "Ayyamul Bidh" or "Siku Nyeupe" better. |
| Annual: 27 Rajab — Mab'ath an-Nabi | transliterated | Whether a Swahili name (e.g. "Kutumwa kwa Mtume") is in use. |
| asr.method.standard / watch Standard | Kawaida | Acceptable. "Jumhuri" or "Shafi'i" are alternatives; the owner or a scholar should pick. |
| Friday/Saturday alone is discouraged | Haipendezi … | The strength looks right for makruh. "Makuruhu" is the fiqh word if a stronger register is wanted. |
| Shia tradition: commemoration day | Desturi ya Washia: siku ya kumbukumbu | Respectful and accurate as far as I can tell. A Shia reader should confirm the Tasu'a framing. |
| complication.countdown.* | 2sa 14dk / 32dk | Whether "sa" and "dk" are recognised on a watch face without a space. |
| Alert for Sunrise / Alert tone / adhaan.option.noAlert | Tahadhari | "Tahadhari" means caution or warning. It fits a sunrise warning, but "Arifa" or "Kengele" may sound more natural for a tone. |
| Export Hilal Map | Hamisha | Common in Swahili software localisation, but some users may read it as "move". |
| Calibrated / Recalibrate | Imesahihishwa / Sahihisha upya | Possibly "Imesawazishwa / Sawazisha upya". |
| Done | Maliza | Acceptable. "Imekamilika" or "Sawa" are alternatives. |

## Glossary view

I agree with the term choices (Alfajiri, Adhuhuri, Alasiri, Magharibi, Isha, Macheo, Tahajudi, Dhuha, Kibla, Adhana, Daku,
Futari, Ramadhani, Hilali, Hijria, Sunna, Makka, Idi, Tashriki, Shawwali, Shaabani, Rajabu, Dhul-Hijja, Rabita ya Ulimwengu
wa Kiislamu, Kawaida, Shughuli ya Moja kwa Moja), with these exceptions (`glossary-fixes.json`):

- **sunni:** prefer "Wasunni" as the first alt (parallel to Washia). "Masunni" stays as a lesser alt.
- **laylat-al-baraah:** term "Nisfu Shaabani" (matches the month spelling Shaabani); "Nisfu Shaaban" stays as an alt.
- **eid-al-adha:** not changed, only flagged above for a native reviewer.
