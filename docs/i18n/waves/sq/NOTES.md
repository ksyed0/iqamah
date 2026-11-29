# Albanian (sq) translation notes

Translator: Claude (draft, no native review). Low-resource language: wording kept short and conservative. Standard Albanian, Latin script, ASCII digits. Usage targets Muslims in Albania, Kosovo and North Macedonia. Every leaf is `needs_review`.

## Decisions that apply everywhere

- **Register:** second person singular, informal ("ti", e.g. "Trokit", "Zgjidh", "vendndodhjen tënde"), as in common Albanian app UIs. A reviewer may prefer polite plural ("ju", "Trokisni"); it is one global choice.
- **Prayer names:** Sabahu, Dreka, Ikindia, Akshami, Jacia (Ottoman-derived names used by Albanian Muslims); Lindja e diellit for sunrise; Tehexhudi, Duhaja for the optional prayers. Prayer names are placeholders (`%@`) in many strings and arrive in the nominative/definite form, so sentences were reworded to avoid case endings after them (e.g. "Koha e namazit: %@", "%1$@ — ezani: %2$@", "%1$@ · koha e mbetur: %2$@" instead of "koha e %@" / "për %@").
- **Terms:** ezani (adhan), kibla, syfyri, iftari, Ramazani, bajrami, hixhri, synet. "Namaz" is used for prayer in running text.
- **Brand:** "Iqamah" stays Latin everywhere.
- **Apple UI terms:** Apple ships no Albanian iOS/macOS localisation, so "System Settings → General → Login Items", "Privacy & Security > Location Services", "Login Items", "Dynamic Island", "Live Activity", "Watch", iPhone, Mac are kept in English.
- **Mute/Unmute:** "Hiq zërin" / "Kthe zërin" (remove/restore the sound); status labels "Ezani pa zë", "Ezani me zë".
- **Plurals:** one/other only. Signed counts keep the number in both forms (`%arg minutë` / `%arg minuta`). Where an Albanian ablative would be needed after "prej", the string was reworded ("Rregullim: %#@minutes@").
- **Compass:** V J L P (Veri, Jug, Lindje, Perëndim), VL VP JL JP.
- **Time abbreviations:** `min` for minutes everywhere including the watch complication ("%lldmin"), `h` for hours in the complication (international symbol; Albanian "orë" has no standard one-letter abbreviation).
- **Cognates (cognates/sq.json):** OK, Civil, Final, Standard (identical in Albanian).

## Uncertain items

| id / key | English | choice | alternatives / why |
|---|---|---|---|
| glossary tahajjud | Tahajjud | Tehexhudi | Tahajjud (Latin); Tehexhud spelling not verified |
| glossary duha | Duha | Duhaja | Duha / Dhuha |
| glossary suhoor | Suhoor | Syfyri | sehuri also heard; syfyri given by the brief |
| glossary hilal, crescent, moon-sighting | Hilal, crescent, Moon Sighting | Hilali, hënëza, Vëzhgimi i hënës së re | Hilal is not clearly established in Albanian; hëna e re ("new moon") is the everyday phrase. gjysmëhënë also means half moon |
| `hilal.visibility.*`, `moon.phase.waxingGibbous` / `waningGibbous` | Waxing/Waning Gibbous | "Pothuajse e plotë, në rritje/zbehje" | no standard Albanian term found; descriptive phrase |
| `moon.phase.*Quarter`, `popover.moon.firstQuarter/lastQuarter` | First/Last Quarter, 1st/3rd Qtr | Çerek i parë / i fundit, "Çerek 1", "Çerek 3" | short popover forms are invented abbreviations |
| glossary dhul-hijjah | Dhul-Hijjah | Dhul-Hixhe | Dhulhixhe / Dhul-Hixhxhe spellings exist |
| glossary laylat-al-baraah | Laylat al-Bara'ah | Nata e Beratit | established Albanian name for 15 Shaban |
| glossary mabath | Mab'ath an-Nabi | kept Latin | no Albanian form known (27 Rexheb is more commonly known as Mirexhi/Isra and Mi'raj, a different observance: kept faithful to the source) |
| glossary tasua, tashriq, ashura | Tasu'a, Tashriq, Ashura | Tasua, Teshriku, Ashura | transliterations; conventions unverified |
| glossary calc-egypt | Egyptian General Authority of Survey | Autoriteti i Përgjithshëm Egjiptian i Gjeodezisë | "Survey" as gjeodezi is a guess |
| glossary calc-jafari | Ja'fari | Xhaferi | Latin Ja'fari also plausible |
| glossary calc-umm-al-qura | Umm Al-Qura | kept as English | Umm al-Kura transliteration |
| glossary kaaba | Ka'bah | Kaaba (Kaabës) | Qabeja / Ka'be |
| glossary shafii/maliki/hanbali | Shafi'i/Maliki/Hanbali | Shafi'i/Maliki/Hanbeli | Albanian spellings of the schools vary |
| `asr.method.standard` | Standard (Shafi'i/Maliki/Hanbali) | Standard (Shafi'i/Maliki/Hanbeli) | "Standarde" would be the adjective form |
| `Her Majesty's Nautical Almanac Office...` | HMNAO description | "Zyra Detare e Almanakut të Madhërisë së Saj (HMNAO)" | office name translated descriptively, acronym added |
| `Friday alone is discouraged...`, `Saturday alone...` | discouraged | "nuk këshillohet" | neutral; mekruh not used |
| `e.g. 1:30 PM` | e.g. 1:30 PM | p.sh. 1:30 MD | CLDR sq PM marker is MD (mbasdite); confirm |
| `29th`, `30th`, `29th Evening`, `30th Evening`, `hilal.evening.*` | 29th... | e 29-ta, Mbrëmja e 29-ta | feminine ordinal (agrees with mbrëmja) |
| `until %@ at %@` | until Asr at 3:42 PM | "deri te: %1$@, ora %2$@" | "deri te" normally takes the accusative; avoided by the colon |
| `until next`, `until next prayer` | until next | "deri te tjetri", "deri te namazi i radhës" | short caption |
| `Calc'd`, `Adj`, `Final` | table headers | Llog., Rreg., Final | very short abbreviations invented to fit; Final kept as loanword |
| `NEXT` | NEXT | TJETRI | badge on the next prayer; alternative RADHA |
| `Mute` family | Mute / Unmute | Hiq zërin / Kthe zërin | alternative: Heshtje / Çaktivizo zërin |
| `banner.arc.maghribShort` | Mghrb | Aksh. | invented abbreviation (5 chars) |
| `settings.language.restartAlert.title` | Restart to apply | Rinise për ta zbatuar | |
| `watch.qibla.face` | Face %1$.0f° %2$@ | Drejtohu | "Kthehu" also fine |
| `Live Activity (Dynamic Island)` | | "Live Activity në Dynamic Island" | Apple has no Albanian name |
| `hilal.share.text` | ... of globe easily visible | "hënëza lehtë e dukshme në %2$@ të globit" | reworded for grammar |
| `error.*` messages | developer-style errors | translated plainly; Apple settings paths kept English | |
| `Crescent visibility follows...`, `Uses arc of light...`, `Uses crescent width...` | astronomy texts | translated; technical symbols ARCL ARCV W V q ICOP kept; "Indian Astronomical Ephemeris" kept as proper name | astronomy terminology (ekliptikë, hark, minuta hark) unverified |
| `Day-before time` | | Ora e njoftimit një ditë para | |
| `prayerRow.a11y.nextPrayer` | next prayer | namazi i radhës | |
| `watch.*` Watch strings | | very short forms; "fytyrën e orës" for watch face | |
