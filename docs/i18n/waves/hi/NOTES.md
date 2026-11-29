# Hindi (hi) translation notes

Translator: Claude. No native review yet; every leaf is `needs_review`. Script: Devanagari, region India. Register: polite "आप", neutral modern Hindi, with the Urdu-derived religious vocabulary that Hindi-speaking Muslims use (nukta forms used consistently: फ़ज्र, ज़ुहर, अस्र, मग़रिब, इशा, अज़ान, रोज़ा, इफ़्तार, क़िब्ला, रमज़ान, तशरीक़, ज़ुल-हिज्जा).

## Decisions that apply everywhere

- **Brand:** Latin "Iqamah" inside sentences (LTR language, so a sentence may start with it, e.g. "Iqamah मुफ़्त और ओपन सोर्स है"). Not transliterated.
- **Prayer / time:** "prayer" = नमाज़; "time(s)" of prayer = वक़्त. "Location" = स्थान (Apple Hindi style), "Settings" = सेटिंग, "Display" = डिस्प्ले.
- **Compass:** उ / द / पू / प, intercardinals उ-पू, उ-प, द-पू, द-प (the gate requires Devanagari for non-Latin scripts).
- **Digits:** literal English digits kept ASCII (24, 29, 25 km, 13:30, 3072 × 2304); "29th/30th" → 29वीं / 30वीं. Numbers from specifiers follow the locale.
- **Minutes:** the Hindi noun मिनट is count-neutral (1 मिनट, 5 मिनट), so notification strings use the full word, not an abbreviation. Watch/complication strings use the short forms मि (minute) and घं (hour).
- **Plurals:** only one/other are needed; both forms carry the number so a minus sign in signed adjustments is never lost. `prayerRow.a11y.adjusted` is a plain string (no plural needed for hi).
- **Arrows:** `→` and `›` kept (LTR).
- **Danda:** full sentences end with "।" (not "."), except error strings that follow a `%@`-colon pattern.
- **Apple terms:** the Hindi System Settings resources were not readable on this Mac (hi.lproj of LoginItems/GeneralSettings contained only search-term data), so "सिस्टम सेटिंग → सामान्य → लॉगिन आइटम" and "लाइव ऐक्टिविटी (डायनैमिक आइलैंड)" are from memory of Apple's Hindi UI and are UNVERIFIED. iPhone, Mac stay Latin.

## Uncertain items

| id / key | English | Chosen | Alternatives / why unsure |
|---|---|---|---|
| glossary `duha` | Duha | चाश्त | South Asian usage; ज़ुहा also seen; इशराक़ is a different (earlier) prayer. |
| glossary `sunrise` | Sunrise | सूर्योदय | Muslim usage also तुलू-ए-आफ़ताब; chose the neutral, widely understood word. |
| glossary `mabath`, key `Annual: 27 Rajab — Mab'ath an-Nabi` | Mab'ath an-Nabi | मबअस (बेअसत-ए-नबवी) | In India 27 Rajab is popularly शब-ए-मेराज; kept faithful to the source. Native check needed. |
| glossary `laylat-al-baraah` | Laylat al-Bara'ah | शब-ए-बरात | Established Indian name for the night of 15 Sha'ban; the fiqh status of the 15 Sha'ban fast is left as in the source, no ruling added. |
| glossary `asr-standard`, `asr.method.standard`, `Standard` | Standard | मानक (शाफ़िई/मालिकी/हंबली) | Alternative जमहूर (majority view), less familiar to lay Hindi users. |
| glossary `hilal` / `crescent` | Hilal / crescent | हिलाल for both | Moon phases "Waxing/Waning Crescent" become बढ़ता / घटता हिलाल; alternative अर्धचंद्र (Sanskritic). The crescent term has to appear in every string that says "crescent" (glossary gate). |
| `Hilal Watch` (feature name) | Hilal Watch | हिलाल दर्शन | Alternatives: हिलाल निगरानी, चाँद की रुयत. "दर्शन" is Sanskritic but understood by all Hindi speakers. |
| `menu.moonSighting` | Moon Sighting… | चाँद देखना… | Formal रुयत-ए-हिलाल; infinitive is slightly informal for a menu. |
| `moon.phase.waxingGibbous` / `waningGibbous` | Waxing/Waning Gibbous | बढ़ता / घटता तीन-चौथाई चाँद | No standard Hindi astronomical term in everyday use; descriptive. |
| `moon.phase.firstQuarter` / `lastQuarter` | First/Last Quarter | पहली / आख़िरी चौथाई | Could be अर्ध चंद्र; kept to match the English. |
| `popover.moon.*` | 1st Qtr, 3rd Qtr, … | पहली चौ., आख़िरी चौ., पूरा, नया, बढ़ता, घटता | Very short labels; abbreviation चौ. may be unclear. |
| `moon.phase.a11y` | N days old | "%arg दिन की उम्र" | VoiceOver reads "चाँद, 5 दिन की उम्र"; `one` and `other` identical by design. |
| `Fasting is forbidden today` | forbidden | आज रोज़ा रखना हराम है | हराम is the fiqh term for fasting on Eid/Tashriq; alternative मना है (softer). |
| `Friday alone is discouraged…`, `Saturday alone…` | discouraged | मकरूह | Fiqh term for "discouraged"; plain-Hindi alternative "पसंदीदा नहीं". Day names: जुमा (शुक्रवार), शनिवार, गुरुवार. |
| `Shia tradition: commemoration day` | commemoration day | शिया परंपरा: स्मरण का दिन | Neutral wording; no ruling added. |
| `Sunni Sunnah fast` | Sunni Sunnah fast | सुन्नी परंपरा: सुन्नत रोज़ा | Both "सुन्नी" and "सुन्नत" terms must appear (glossary gate); slightly stiff. |
| `Adj` | Adj | समा. | Very short column header; "बदलाव" is another option. |
| `Calc'd → adj → Final` | | गणना → समा. → अंतिम | Same abbreviation. |
| `NEXT` | NEXT | अगली | Badge; feminine to agree with नमाज़. |
| `qiblah.panel.from` / `.to` | From / To | से / तक | One-word labels above the city; may read oddly without context. |
| `qiblah.panel.bearing` | Bearing | दिशा कोण | |
| `Implemented by` | | विकासकर्ता | Label before developer name. |
| `Mute` / `Unmute` family | | आवाज़ बंद / आवाज़ चालू; अज़ान बंद करें | Avoided the loanword म्यूट. |
| `Step %lld of %lld` | | %2$lld में से चरण %1$lld | Reorders the positional arguments. |
| `Tomorrow · %@` | | कल · %@ | कल is ambiguous (yesterday/tomorrow) in isolation; context is the section header. |
| `e.g. 1:30 PM` | | जैसे दोपहर 1:30 | The English example is localized because PM would otherwise stay Latin. |
| `hilal.criterion.odeh` / `yallop` | Odeh, Yallop | ओदेह, यैलप | Transliterations of surnames; spellings are guesses. HMNAO kept Latin (shared allowlist). |
| `calc.method.egypt.short` | Egyptian | मिस्र | Country name instead of adjective (glossary term). |
| `calc.method.mwl.short`, `isna.short` | MWL, ISNA | MWL, ISNA | Acronyms kept Latin (allowlisted for all languages). |
| `Her Majesty's Nautical Almanac Office…` | | हर मैजेस्टी के नॉटिकल अल्मनैक ऑफ़िस (HMNAO) | Office name transliterated. |
| `S-Curve`, `Map cells…`, `Crescent visibility…` | | S-वक्र, क्रांतिवृत्त, अक्षांश | Astronomy wording in standard Hindi textbook terms. |
| `Haptics` (`Prayer haptics`) | | नमाज़ पर हैप्टिक | Loanword; Apple Hindi term not verified. |
| `Alert tone` names | Gentle Breeze, Glass Bell, Hero, Soft Ping, Light Chime | हल्की हवा, काँच की घंटी, हीरो, हल्की पिंग, हल्की घंटी | Sound names are descriptive translations. |
| `settings.language.system` | System Language | सिस्टम की भाषा | |

## Cognates

No Latin words are allowed through `docs/i18n/cognates/hi.json` (left empty). Latin text that remains is covered by the shared allowlist: Iqamah, MWL, ISNA, HMNAO, and the technical tokens GPS, ARCL, ARCV, ICOP, q, W, V, f, which sit inside Hindi sentences.
