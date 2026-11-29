# Somali (so) independent review

Reviewer: Claude (Opus), a different model from the translator. This is **not** a native review. Somali is low-resource for me, so the review is strict about what I can and cannot judge. Most fixes below rest on evidence from the data itself: glossary-internal spelling rules, the Somali locale's own date markers, the allowlist and grammatical agreement. Where a fix rests only on my lexical memory, the table says so.

**Process note:** I opened `NOTES.md` before I had written my verdicts. That is against the brief. I had already read every entry and drafted most findings, but my independence on the items the translator flagged is partly compromised.

## Verdict: needs fixes

| | count |
|---|---|
| Entries reviewed | 431 leaf keys, incl. 33 mirror copies (checked once, at their source key) |
| MUST-FIX | 9 keys (6 issues) |
| SHOULD-IMPROVE, applied | 22 keys |
| COULD-NOT-JUDGE | 20 items |
| Keys changed in `fixes.json` | 31 |
| Glossary changes (`glossary-fixes.json`) | 4 terms |

**Checks that passed:**
- **Placeholders:** intact in every entry I changed; checked by script.
- **Plural forms:** only `one` and `other` are needed.
  - minutes: `daqiiqo` in both forms (singular after a numeral) is correct;
  - days: `maalin` / `maalmood` is correct.
- **Compass letters:** W/K/B/G (Waqooyi, Koonfur, Bari, Galbeed) are correct.
- **Register:** polite second person throughout.
- **Religious framing:** respectful throughout. No secularising paraphrase:
  - makruuh / xaaraan are the right fiqh words;
  - Aadaan, Suxuur, Hilaal and Qiblada are used.

## MUST-FIX (all applied)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `adhaan.name.tone_glass` | IqamahCore | Glass Bell | Dawaco Muraayad | *dawaco* is "jackal" (my recall, high confidence); *dawan* is "bell" | Dawan Muraayad |
| `error.hijriConversionFailed` | IqamahCore | Failed to convert %@ to Hijri calendar | Lama beddeli karin %@ una kalandarka Hijri | "una" is not grammatical here | %@ looma beddeli karin kalandarka Hijri |
| `Shows prayer countdown in Dynamic Island…` | iqamah | …prayer countdown… | Wuxuu muujiyaa tirakoobka salaadda xigta… | *tirakoob* means statistics/census (Xafiiska Tirakoobka = statistics office), not countdown | …wakhtiga ka harsan salaadda xigta… ("time remaining until the next prayer") |
| `Next prayer countdown on your watch face.` | IqamahWatchWidget | | Tirakoobka salaadda xigta oo ku jira wejiga saacaddaada. | same | Wakhtiga ka harsan salaadda xigta, oo ku yaal wejiga saacaddaada. |
| `Next prayer countdown for your location.` | IqamahWidget | | Tirakoobka salaadda xigta ee goobtaada. | same | Wakhtiga ka harsan salaadda xigta ee goobtaada. |
| `calc.method.karachi.short` / `.name` | IqamahCore | Karachi | Karaaci | In Somali orthography `c` is ayn, so the ch of Karachi becomes an ayn. The city name is allowlisted for Latin scripts. | Karachi / Jaamacadda Sayniska Islaamka, Karachi |
| `moon.phase.waxingGibbous` | iqamah | Waxing Gibbous | Dayax Buuxa oo Kordhaya | says "full moon that is growing"; a gibbous moon is by definition not full | Dayax Kordhaya |
| `moon.phase.waningGibbous` | iqamah | Waning Gibbous | Dayax Buuxa oo Yaraanaya | same | Dayax Yaraanaya |

## SHOULD-IMPROVE

Applied (confident):

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `prayer.isha` | IqamahCore (+LiveActivity mirror) | Isha | Cishe | See "Isha" below | Cishaa |
| `Different organisations use different angles for Fajr and Isha.` | iqamah | | …xaglo kala duwan oo Subax iyo Cishe ah. | "angles that *are* Fajr and Isha" (wrong relative clause); Isha spelling | Hay'ado kala duwan waxay Subax iyo Cishaa u isticmaalaan xaglo kala duwan. |
| `e.g. 1:30 PM` | iqamah | | tus. 1:30 PM | Foundation's `so` locale shows GH/GD (am/pm). The example must match the times the app actually shows. | tus. 1:30 GD |
| `Annual: 15 Sha'ban — Laylat al-Bara'ah` | iqamah | | …15 Sacbaan… | ش is `sh` everywhere else in the glossary (Shawaal, Shiico, Tashriiq); Shacbaan is the usual Somali spelling | Sannad kasta: 15 Shacbaan — Habeenka Baraa'ah |
| `NEXT` | iqamah | NEXT | XIGA | implied *salaadda* is feminine; every other string uses *xigta* | XIGTA |
| `Keep current` | iqamah | Keep current | Ilaali kan hadda | referent *magaalada* is feminine | Ilaali tan hadda |
| `Iftar at` | iqamah | Iftar at | Iftar saacadda | ungrammatical label ("Iftar the-hour") | Wakhtiga Iftarka |
| `Annual: 6 days of Shawwal` | iqamah | | 6 maalmood oo Shawaal | *oo* relative needs *ah* | Sannad kasta: 6 maalmood oo Shawaal ah |
| `Annual: First 9 of Dhul-Hijjah` | iqamah | | 9-kii hore ee Dhul-Xijjo | *9-kii hore* = "the former 9"; the noun is missing | Sannad kasta: 9-ka maalmood ee ugu horreeya Dhul-Xijjo |
| HMNAO description | iqamah | Her Majesty's Nautical Almanac Office refinement of Yallop… | Hagaajin ay samaysay Xafiiska … ee Boqorada ee Yallop. … | The genitive chain reads "the Queen's office of Yallop"; *boqoradda* takes -dda; *ay* disagrees with masc. *xafiis* | Hagaajin uu Xafiiska Almanaaxa Badda ee Boqoradda (HMNAO) ku sameeyay halbeegga Yallop. (rest unchanged) |
| `Location needed\nfor Qibla` | IqamahWatch | | Goob ayaa loo baahan yahay\nQiblada | "for" lost | Goob ayaa loogu baahan yahay\nQiblada |
| `error.reason.citiesDatabase` | IqamahCore | | …way maqan tahay ama way waxyeelloobay. | *kaydka* is masculine (the other three cities-database errors use masculine) | …wuu maqan yahay ama wuu waxyeelloobay. |
| `error.resourceNotFound` | IqamahCore | Required resource '%@' not found | Il loo baahan yahay… | *il* = eye/spring/source, not a file resource | Faylka loo baahan yahay '%@' lama helin |
| `notification.fasting.iftar.title` | IqamahCore | %@ Iftar approaches | %@ Iftar way soo dhowaatay | feminine verb for a masculine noun (Iftarka/Afurka) | %@ Iftarku wuu soo dhowaaday |
| `Update via GPS` | IqamahWatch | | Cusboonaysii GPS | "update the GPS"; *via* missing | Ku cusboonaysii GPS |
| `watch.locationSetup.enableInSettings` | IqamahWatch | Enable location in Watch Settings | Daar goobta Habaynta Watch | The preposition is missing. The Watch Settings app has no Somali UI, so it shows English "Settings" (the same rule as System Settings). | Ka daar goobta Settings ee Watch |
| `error.locationServicesDenied` | IqamahCore | …enable location services in System Settings > … | Fadlan daar adeegyada goobta System Settings > … | "in" missing | Fadlan ka daar adeegyada goobta System Settings > … |
| `Configure triggers + reminders on iPhone or Mac` | IqamahWatch | | Ku habee kicinnada + xusuusinta iPhone ama Mac | *kicinnada* is a machine-literal "triggers". The triggers are the fasting days, as the Arabic 15b must-fix also decided. | Maalmaha soonka iyo xusuusinta ka habee iPhone ama Mac |
| `Privacy` | iqamah | Privacy | Qarsoodi | *qarsoodi* = secret/confidential; Privacy (policy) is *Asturnaanta* | Asturnaanta |
| `appearance.dark` | IqamahCore | Dark | Madow | *madow* is the colour black; *mugdi* (darkness) pairs with *Iftiin* (light) | Mugdi |
| `error.settingsPersistenceFailed`, `On launch, check … more than 25 kilometers …` | IqamahCore, iqamah | | keydin / keydiyay | spelling inconsistent with Kaydi / Kaydka | kaydin / kaydiyay |

## COULD-NOT-JUDGE (for a native reviewer)

| key / area | current | doubt |
|---|---|---|
| Isha: Cishaa vs Cishe | now Cishaa | Both are attested for the prayer. I picked Cishaa for four reasons:<br>• it is the conventional transcription of the Arabic long final a;<br>• it matches the glossary's own pattern;<br>• it cannot be misread;<br>• the translator reports that *cishe* also means "about / nearly" (I cannot confirm this).<br>If native speakers find colloquial Cishe more natural in a timetable, revert it everywhere and add Cishe back to the glossary. |
| `Cancel` | Laabo | *Laabo* = go back/return. *Jooji* or *Ka noqo* may be more usual on buttons, but *Jooji* already means Stop in the same sheets. |
| `Done` | Dhammaad | This is a noun ("ending"). A verb form such as *Dhammee* or *Waa dhammaatay* may be expected. |
| `Have you moved?` (+ watch mirror) | Ma dhaqaaqday? | *dhaqaaq* = move/stir; *guur* = relocate. "Ma guurtay?" may be clearer. |
| `Auto-detect if I move > 25 km` (+ mirror) | …haddii aan ka durko 25 km ka badan | The verb *durko* and the structure are unclear. |
| `Detect my location` / `Re-detect` | Ogow goobtayda / Dib u ogow | *Hel* may be better than *ogow*. |
| `calc.recommendedFor` | Lagu taliyay %@ | "Recommended for Canada": a postposition or *loogu* may be needed. |
| `calc.method.karachi.name` | Jaamacadda Sayniska Islaamka | *saynis* suggests natural science; *Culuumta Islaamka* may be the usual rendering of "Islamic Sciences". |
| `calc.method.mwl.name` | Rabitada Caalamka Islaamka | Unverified against the organisation's Somali usage. |
| `Optical aid` / `Optical aid needed` / `hilal.visibility.C` | Aalad muraayad | Literally "glass instrument". *Diirad* (binoculars/telescope) may be the real word. |
| `Tabular` / `Civil` | Jaantus / Madani | *Jaantus* = chart/diagram. A word meaning "arithmetical" may suit better. |
| Visibility vs Appearance | Muuqaalka (both) | The same word is used for the Appearance setting and for crescent visibility. *Muuqashada* may suit visibility better. |
| `adhaan.name.tone_tink` | Gilgil Fudud | *gilgil* = shake/rattle; this is a creative name. |
| lock screen | shaashadda xirnaanta | Unverified. *shaashadda qufulka* is a candidate. |
| `banner.arc.maghribShort` | Maqrib | 6 characters against a hint of about 5. Check the layout on the device before abbreviating. |
| `hilal.share.text` | … · ka Iqamah | "via" → *ka* ("from") is acceptable as a tagline but terse. |
| `error.invalidCoordinates` | ballac / dherer | Somali school geography may use *loolka* / *dhigga* for latitude and longitude. |
| Compact watch units | `d`, `sc` | Not standard abbreviations. *daq* / *saac* are clearer but longer. |
| Ayyam al-Beed, Laylat al-Bara'ah, Tasu'a, Mab'ath | Maalmaha Cad, Habeenka Baraa'ah, Taasuuca, Mabcathka Nabiga | These are terms of practice and need a Somali imam or scholar. Many Somalis link 27 Rajab with Isra iyo Micraaj. The owner should decide whether the label stays literal to the source. |
| Astronomy paragraphs (S-curve, map cells, Yallop, Odeh) | Latin loans with Somali grammar | The grammar reads acceptably to me. The technical vocabulary (qaanso, ecliptic-ku, latitude-kooda) needs a native reader. |

## Glossary choices: where I disagree

- **isha:** Cishe → **Cishaa** (alt Cisha'). Cishe was dropped from the alts so that the gate flags any leftover copy. See could-not-judge.
- **shaban:** Sacbaan → **Shacbaan**, to match the `sh` = ش convention used everywhere else.
- **calc-karachi:** Karaaci → **Karachi** (alt Karaaji). Karaaci inserts an ayn.
- **laylat-al-baraah:** alt typo fixed ("Nuss Sacbaan" → "Nus Shacbaan").

**Agreed with:**
- Subax, Duhur, Casar, Maqrib: established Somali forms.
- Qorrax-soo-bax: acceptable.
- Duxa, Aadaan, Qibla(da), Suxuur, Iftar (Afur as the everyday alternative), Ramadaan, Hilaal.
- Ciid, Ciidul Fitri, Ciidul Adxa, Carafo, Caashuuraa, Muxarram, Shawaal, Dhul-Xijjo, Tashriiq.
- Xanafi, Shaafici, Maaliki, Xanbali, Kacbada, Shiico, Sunni, Makka.
- Caadi for "Standard": it conveys the meaning. An "aqlabiyadda" (majority) wording would be closer to the Arabic choice, but it is not needed.
