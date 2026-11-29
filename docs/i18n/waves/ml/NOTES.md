# Malayalam (ml) translation notes

Translator: Claude (no native review). Low-resource language, held (`hold: true`): every item below should be checked by a native Malayalam speaker from Kerala. Dry-run (`apply_translations.py ml --check --require-complete`) passes; on a scratch copy of the repo `check_catalogs.py --lang ml --require-glossary` also exits 0.

## Region, script and orthography calls

- **Region/community:** Kerala-Muslim usage (Mappila register) as requested: സുബ്ഹി, ളുഹർ, അസർ, മഗ്‌രിബ്, ഇശാ, ബാങ്ക്, നോമ്പ്, നോമ്പുതുറ, അത്താഴം, ഖിബ്‌ല. Written standard Malayalam otherwise, neutral modern register, polite imperative ("...ചെയ്യുക"), no second-person pronoun except നിങ്ങൾ/നിങ്ങളുടെ.
- **Chillu/ZWNJ:** modern atomic chillus (ൻ ർ ൽ ൾ ൺ, U+0D7A..U+0D7F) are used everywhere, no legacy `ന + ് + ZWJ` sequences. ZWNJ (U+200C) is written after a virama where a conjunct must be suppressed: ഖിബ്‌ല, മഗ്‌രിബ്, ഹിജ്‌റ, തശ്‌രീഖ്, ടെഹ്‌റാൻ, ഇസ്‌ലാമിക്, മുസ്‌ലിം (28 occurrences in `translations.json`). The gate strips ZWNJ/ZWJ before matching, so glossary alternatives carry both forms. Please do not "clean" these characters away.
- **Digits:** ASCII digits for literal numbers; specifier numbers follow the locale. Ordinal "29th/30th" is `29-ാം` / `30-ാം`.
- **Suffixes on Latin/format values:** case suffixes are attached with a hyphen (`Iqamah-നെക്കുറിച്ച്`, `%@-ന്`, `%@-ൽ നിന്ന്`) because the placeholder content is unknown. Native speakers may prefer different case endings; the sandhi after a Malayalam-script name is not adjusted (e.g. `സൂര്യോദയം` never gets a case ending via `%@`).
- **Latin kept:** brand "Iqamah", `GPS`, `iPhone`, `Mac`, `Dynamic Island`, and the macOS path `System Settings → General → Login Items` / `Privacy & Security > Location Services` (macOS and iOS have no Malayalam UI to copy Apple wording from; nothing could be looked up). `MWL`, `ISNA`, `HMNAO` kept (allowlisted acronyms). No cognate entries were needed (`docs/i18n/cognates/ml.json` is empty).
- **Arrows** `→ ›` kept (LTR language).
- **Plurals:** Malayalam does not inflect after numerals; both CLDR forms (`one`, `other`) carry the same text with the number kept (signed counts keep the number).
- **Compass:** വ (N), തെ (S), കി (E), പ (W); intercardinals വ.കി, വ.പ, തെ.കി, തെ.പ.

## Glossary (uncertain terms)

| id | English | choice | alternatives / why unsure |
|---|---|---|---|
| duha | Duha | ളുഹാ | ദുഹാ also used; ളുഹാ vs ളുഹർ (Dhuhr) differ by one vowel sign, could be confused. |
| ramadan | Ramadan | റമദാൻ | Kerala usage is very often റമളാൻ (also റംസാൻ); user brief says റമദാൻ. |
| muharram | Muharram | മുഹർറം | മുഹറം is the common Kerala spelling. |
| ayyam-al-beed | Ayyam al-Beed | അയ്യാമുൽ ബീദ് | Kerala sources also write ബീള്; no verified convention. |
| tasua | Tasu'a | താസൂആ | No established Malayalam form verified. |
| ashura | Ashura | ആശൂറാ | ആശൂറ also seen. |
| mabath | Mab'ath an-Nabi | മബ്അസ് | Kerala mostly marks 27 Rajab as ഇസ്റാഅ്/മിഅ്റാജ്; the string "നബിയുടെ മബ്അസ്" is a transliteration, native check needed. |
| tashriq | Tashriq | തശ്‌രീഖ് | Lay familiarity unknown (alt: അയ്യാമുത്തശ്‌രീഖ്). |
| eid-al-fitr / eid-al-adha | Eid al-Fitr / al-Adha | ഈദുൽ ഫിത്ർ / ഈദുൽ അദ്ഹ | Colloquial Kerala: ചെറിയ പെരുന്നാൾ / ബലി പെരുന്നാൾ (വലിയ പെരുന്നാൾ); kept in alt. |
| laylat-al-baraah | Laylat al-Bara'ah | ബറാഅത്ത് രാവ് | Standard Kerala phrase; ok. |
| hilal / moon-sighting | Hilal Watch / Moon Sighting | മാസപ്പിറവി നിരീക്ഷണം / മാസപ്പിറവി ദർശനം | Idiomatic Kerala phrase മാസപ്പിറവി (new-moon of the month) used instead of transliterated ഹിലാൽ; the glossary term ഹിലാൽ is satisfied via alt. Alternative: keep "ഹിലാൽ വാച്ച്". |
| adhan | Adhan | ബാങ്ക് | Homograph of "bank"; fine in context, but the string "ഫുഡ് ബാങ്ക്" in the charity text also uses it. |
| prayer (generic) | prayer | നമസ്കാരം | Kerala-Muslim usage is often നിസ്കാരം (traditional) vs നമസ്കാരം (Mujahid/Jamaat and written standard). Chose the neutral written form; a reviewer may want നിസ്കാരം for the traditional audience. |
| shafii | Shafi'i | ശാഫിഈ | Kerala usage; alt ശാഫി. |
| hanbali | Hanbali | ഹമ്പലി | ഹൻബലി also possible. |
| live-activity | Live Activity | ലൈവ് ആക്റ്റിവിറ്റി | Apple's own Malayalam name not verified; phonetic loan. |
| calc-* | method names | transliterated | Official Malayalam names for these organisations do not exist; phonetic transliteration. |

## Strings / entries to check

| key | English | choice | why unsure |
|---|---|---|---|
| `asr.method.standard`, `Standard` (watch) | Standard (Shafi'i/Maliki/Hanbali) | സാധാരണ (ശാഫിഈ/മാലികി/ഹമ്പലി) | "Standard" = സാധാരണ ("ordinary"); alternative സ്റ്റാൻഡേർഡ്. |
| `Fasting is forbidden today` | | ഇന്ന് നോമ്പ് എടുക്കുന്നത് നിഷിദ്ധമാണ് | നിഷിദ്ധം (prohibited) vs ഹറാം; neutral word chosen, not softened. |
| `Friday alone is discouraged…`, `Saturday alone is discouraged…` | | അഭികാമ്യമല്ല | Kerala fiqh word is കറാഹത്ത്; neutral "not advisable" used so as not to add a ruling label. |
| `hilal.criterion.odeh` | Odeh | ഒദെ | Transliteration of the surname uncertain (ഒദേഹ്/ഔദ). |
| `hilal.criterion.yallop` | Yallop | യാലോപ്പ് | Phonetic. |
| `popover.moon.*`, `moon.phase.*` | moon phases | ആദ്യ പാദം, പൂർണചന്ദ്രൻ, അവസാന പാദം, പുതുചന്ദ്രൻ, ക്ഷയിക്കുന്ന/വളരുന്ന ചന്ദ്രക്കല, ഗിബ്ബസ് | "New Moon" as പുതുചന്ദ്രൻ (അമാവാസി avoided, it is the Hindu dark-moon day); "Gibbous" as ഗിബ്ബസ് (loan) as no common Malayalam word exists. Popover labels very short. |
| `complication.countdown.*`, `%@: %@%lldm` | 2h 14m | `%1$lldമ %2$lldമി`, `%lldമി` | Single-letter Malayalam hour/minute abbreviations (മ, മി) are not a recognised standard; native check on legibility on watch. Alternative: മണി/മിനിറ്റ് unabbreviated (too long for complications). |
| minute units elsewhere | min | മിനിറ്റ് (full word) | Used in the plural-exempt "min" keys with the full noun (it does not inflect after a numeral). |
| `prayerRow.a11y.atTime`, `%@ at %@`, `at %@ · %@`, `notification…bodyWithTime`, `Sunrise at %@` | "X at 5:12 AM" | `%1$@ %2$@-ന്`, `%2$@-ന്…` | Postposition -ന് attached to a formatted time; correct but stiff when the formatter output ends in "AM/PM". |
| `until %@ at %@` | | `%1$@ വരെ · %2$@` | Rephrased, "at" dropped. |
| `qiblah.panel.from` / `.to` | From / To | ആരംഭസ്ഥാനം / ലക്ഷ്യസ്ഥാനം | Label meaning "origin / destination", rendered as nouns. |
| `qiblah.panel.makkah` | Makkah al-Mukarramah | മക്കത്തുൽ മുകർറമ | Kerala usage. |
| `Prayer mat facing Qiblah direction` | | ഖിബ്‌ല ദിശയിലേക്ക് വിരിച്ച മുസല്ല | മുസല്ല is the Kerala word for prayer mat. |
| `Her Majesty's Nautical Almanac Office…`, `Uses arc of light…` | astronomy | descriptive | Technical terms (ക്രാന്തിവൃത്തം for ecliptic, പ്രകാശ കമാനം / ദർശന കമാനം for arc of light/vision, ഗിബ്ബസ്, "ഫോട്ടോമെട്രിക്") are my own renderings; a native astronomer should check. Symbols (ARCL, ARCV, q, W, V, ICOP) untouched. |
| `Shia tradition: commemoration day`, `Sunni Sunnah fast` | | ശിയാ പാരമ്പര്യം: അനുസ്മരണ ദിനം, സുന്നി പാരമ്പര്യത്തിലെ സുന്നത്ത് നോമ്പ് | Faithful; no ruling added. |
| `Approve in Login Items`, `settings.launchAtLogin.*`, `error.locationServices*` | System Settings paths | kept in English | No Malayalam UI on macOS/iOS to copy; paths left Latin so users can match them to their screen. |
| `Live Activity (Dynamic Island)` | | ലൈവ് ആക്റ്റിവിറ്റി (Dynamic Island) | See glossary. |
| `Hijri day offset`, `Calc'd`, `Adj` | table headers | ഹിജ്‌റ ദിവസ വ്യത്യാസം, കണക്ക്, ക്രമീ. | Very short forms; ക്രമീ. is an invented abbreviation of ക്രമീകരണം. |
| `Mute`/`Unmute` captions | | നിശ്ശബ്ദം / ശബ്ദം ഓൺ | Short captions; `നിശ്ശബ്ദം` can read as a status ("silent"). |
| `NEXT` | | അടുത്തത് | Short badge. |
| `e.g.` | | ഉദാ. | |
| `Tabular`, `Civil` | Hijri calendar variants | ടാബുലർ, സിവിൽ | Loan words; no better established terms. |
| `Evening` / `29th Evening` | | സന്ധ്യ / 29-ാം സന്ധ്യ | സന്ധ്യ (dusk/evening) used for the sighting evening; വൈകുന്നേരം is the plainer alternative. |
| `Hilal Watch ›`, `menu.moonSighting` | | മാസപ്പിറവി നിരീക്ഷണം ›, മാസപ്പിറവി ദർശനം… | Two different Malayalam words for watch/sighting chosen to match the English contrast. |

## Not translated / left identical

Nothing left untranslated. Kept Latin inside translated strings: Iqamah, GPS, iPhone, Mac, Dynamic Island, System Settings paths, HMNAO/MWL/ISNA acronyms, symbols ARCL ARCV q W V ICOP.
