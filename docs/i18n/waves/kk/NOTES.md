# Kazakh (kk) translation notes

Script and region: Kazakh as used in Kazakhstan, Cyrillic (special letters ә ғ қ ң ө ұ ү һ і). Low-resource language, no native review. Every string is `needs_review`. Strings are kept short; wording is conservative.

## Decisions that apply everywhere

- Register: polite "-ыңыз/-іңіз" imperative for instructions ("түртіңіз", "таңдаңыз"); sentence case; no uppercase styling (CLOSE, STOP, NEXT, TIME FOR PRAYER become Жабу, Тоқтату, Келесі, Намаз уақыты).
- Prayer names (Kazakh-Muslim usage): Таң, Бесін, Екінті, Ақшам, Құптан; Sunrise = Күн шығуы. Alternative for Fajr: Бамдат (alt in glossary).
- Fasting: ораза, сәресі (suhoor), ауызашар (iftar), Рамазан; Eid = Ораза айт / Құрбан айт; Qibla = Құбыла; adhan = азан.
- Compass: С О Ш Б; intercardinals СШ СБ ОШ ОБ (Kazakh map convention).
- Numbers: literal digits stay ASCII; ordinals use the short suffix "29-шы", "30-шы". Kazakh has no plural after a numeral, so every plural leaf (one and other) is the same text with the number kept.
- Apple/system names: Kazakh is not an Apple system language, so Apple's Kazakh terms were not looked up or found. The System Settings path (System Settings, General, Login Items, Privacy and Security, Location Services), "Live Activity (Dynamic Island)", "Dynamic Island", iPhone, Mac, Watch are kept in English. Only `Live Activity (Dynamic Island)` is fully Latin and is exempted in `docs/i18n/cognates/kk.json` (key list).
- Brand "Iqamah" is Latin, never sentence-initial-problematic (LTR); no Arabic-style bidi work needed.
- Mirrored keys (Adjustments, City, ...) are given once, in the iqamah catalog.

## Uncertain items

| id / key | English | Chosen | Alternatives / why unsure |
|---|---|---|---|
| fajr | Fajr | Таң | Бамдат is the traditional Kazakh name; DUMK/Kazakhstan apps list Таң. Which does a lay user expect? |
| duha, prayer.duha | Duha | Духа | Traditional Kazakh names (Қушлық, Ишрақ) not used; transliteration. Subtitle "Morning Prayer" = Таңертеңгі намаз. |
| tahajjud | Tahajjud | Тахаджуд | Тәһәжжүд, Тәһажжұд; no standard spelling. |
| hilal, Hilal Watch | Hilal Watch | Һилалды бақылау | Жаңа айды бақылау would be plainer. Һ is the Kazakh letter for Arabic ه. |
| crescent | crescent | орақ ай (shapes), жаңа ай (prose) | "жас ай"/"кәрі ай" are folk names; waxing/waning crescent = Өсетін/Кемитін орақ ай. |
| moon.phase.*Gibbous | Waxing/Waning Gibbous | Өсетін/Кемитін дөңес ай | No established term; "дөңес" (convex) is a calque. |
| hijri | Hijri | Һижри | Һижра/Хижри also used. |
| ayyam-al-beed | Ayyam al-Beed | Ақ күндер | Айямул-бид is the Arabic name; Ақ күндер is the Kazakh calque. |
| tasua, mabath | Tasu'a, Mab'ath an-Nabi | Тасуа, Мабғас ан-Наби | Transliterations only; these are Shia-observance terms with no Kazakh convention. |
| laylat-al-baraah | Laylat al-Bara'ah | Бараат түні | Well established in Kazakh usage. |
| months | Muharram, Rajab, Sha'ban, Shawwal, Dhul-Hijjah | Мұхаррам, Режеп, Шағбан, Шәууәл, Зұлхижжа | Spelling variants exist (Мухаррам, Рәжеб, Зулхижжа). |
| ashura | Ashura | Ашура | Әшүре is the older Kazakh form. |
| Shia / Sunni | Shia, Sunni | шиіт, Сүнни | Spelling of Сүнни/сүнниттер varies. |
| calc-isna, calc-mwl | ISNA, MWL | long names translated, short names stay as acronyms (alt ISNA / MWL) | Acronyms kept per glossary rule 4. |
| calc-egypt | Egyptian General Authority of Survey | Египеттің жалпы геодезия басқармасы | Literal; no established Kazakh name. |
| asr-standard, asr.method.standard | Standard (Shafi'i/Maliki/Hanbali) | Стандартты (Шафиғи/Мәлики/Ханбали) | Kazakh Hanafi-majority users may not know the term; the gloss in brackets is kept. |
| 85, 161 (Friday / Saturday alone) | ... is discouraged | ... ұнамсыз | "Ұнамсыз" renders makruh-style discouragement; check against the fiqh intended. Gloss kept neutral. |
| 83 | Fasting is forbidden today | Бүгін ораза ұстауға болмайды | Literal "is not allowed"; fiqh wording to be checked by the owner. |
| 29 | Mab'ath an-Nabi | Мабғас ан-Наби | "Мағбас" is an alt spelling. |
| 105 | charity message | қайырымдылық жасау | Avoided the religious word садақа to keep a neutral register. |
| 107, 268, 412 | Have you moved? alert | Қазіргі орныңыз: %1$@ — ... ; fallback "анықталған орын" | Sentence reordered so the fallback place name works grammatically ("Қазіргі орныңыз: анықталған орын"). %3$@ is followed by "қаласынан" (assumes a city name). |
| 238 | from %@ | %@ қаласынан | Same assumption (city). |
| 300 | until %1$@ at %2$@ | %2$@ — %1$@ уақытына дейін | Reordered with positional specifiers; reads as "<time> — until <prayer>". |
| 276, 425 | %1$@ at %2$@ | %1$@ — %2$@ | Kazakh has no short "at" form; dash used instead. |
| 14 | About | Туралы | Bare toolbar word; "Қолданба туралы" is clearer but longer. |
| 122, 207 | Mute / Unmute | Дыбысты өшіру / Дыбысты қосу | Longer than English; shorten to Өшіру / Қосу if the caption overflows. |
| 138, 226 | OK | Жарайды | Common Kazakh UI choice; "ОК" also widely used. |
| 59, 245 | Criterion | Критерий | Loanword; "Өлшем" is the native option. |
| 177, 111 | Dynamic Island, Live Activity | kept in English | No Apple Kazakh names (see above). |
| 295, 296, 346, 353 | System Settings paths | kept in English inside Kazakh sentences | Kazakh users usually run English or Russian system UI; confirm with a native speaker. |
| 279 | World tracking not supported | Бұл құрылғы кеңістікті бақылауды қолдамайды. | Apple's visionOS term for world tracking not known in Kazakh. |
| 427, 428, 395 | h / m abbreviations | сағ / мин | Count-neutral abbreviations for watch and complication text. |
| 110 | Launch at Login | Кіргенде іске қосу | Short; fully "Жүйеге кіргенде іске қосу" in the caption (179). |
| 224 | Mghrb | Ақшам | Already short (5 letters). |
