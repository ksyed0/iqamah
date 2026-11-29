# Bengali (bn) translation notes

Region/script: standard Bengali, Bengali script, Bangladesh-oriented vocabulary (নামাজ, রোজা, আজান, সাহরি, মহররম, জিলহজ), chosen to stay understandable in West Bengal. Polite "আপনি" register, imperative in "-ন" form. Digits written literally in the English source stay ASCII (e.g. "29 তারিখ", "25 কিমি"); format-specifier numbers follow the locale. No cognate words were needed (`docs/i18n/cognates/bn.json` unchanged, empty). The gates (`check_catalogs.py --lang bn --require-glossary`) passed on a scratch copy of the catalogs; the shared catalogs were not touched.

## Uncertain items

| Id / key | English | Choice | Alternatives / why |
|---|---|---|---|
| glossary `qibla` | Qibla | কিবলা | কেবলা (Bangla Academy spelling). Both common. |
| glossary `duha` | Duha | চাশত | দুহা. BD says "চাশতের নামাজ". Subtitle `sunnah.duha.subtitle` uses plain "সকালের নামাজ". |
| glossary `sunnah` | Sunnah | সুন্নত | সুন্নাহ. BD everyday usage is সুন্নত. |
| glossary `hilal` / `crescent` / `moon-sighting` | Hilal, crescent, Moon Sighting | হিলাল, চাঁদ (moon-phase names use অর্ধচন্দ্র), চাঁদ দেখা | "Hilal Watch" is rendered হিলাল পর্যবেক্ষণ (keeps the glossary term); menu item "Moon Sighting…" is চাঁদ দেখা…. Everyday Bengali is "নতুন চাঁদ". |
| glossary `ayyam-al-beed` | Ayyam al-Beed | আইয়ামে বীজ | আইয়ামুল বীজ. |
| glossary `tashriq`, `tasua`, `mabath` | Tashriq, Tasu'a, Mab'ath | তাশরীক, তাসুআ, মাবআস | Transliterations only. No established Bengali convention known for Tasu'a and Mab'ath. Needs native check. |
| glossary `laylat-al-baraah` | Laylat al-Bara'ah | শবে বরাত | Popular Bengali name, kept. |
| glossary `arafah` | Arafah | আরাফার (দিন) | Term stored as the genitive form so "Day of Arafah" matches; alts আরাফা, আরাফাহ. |
| `asr-standard` | Standard (Asr method) | সাধারণ | "প্রচলিত", "স্ট্যান্ডার্ড". Not a brand, so the meaning is translated. |
| glossary `live-activity` | Live Activity | লাইভ অ্যাক্টিভিটি | Apple ships no Bengali iOS, so no official name exists. "Dynamic Island" kept in Latin (#111, #177), as are the System Settings paths (#295, #296, #346, #353) and "Watch Settings" (#415), because the host OS UI is English. |
| #22 `Adj` | Adj | সম. | Very short column header (abbreviation of সমন্বয়). |
| #35 `Appearance` | Appearance | থিম | Light/dark/system picker; "চেহারা" or "অ্যাপিয়ারেন্স" are alternatives. |
| #315-#317 | Dark / Light / System | ডার্ক, লাইট, সিস্টেম | Common loan usage in Bengali UIs; গাঢ়/হালকা possible. |
| #43 `CLOSE`, #160 `STOP`, #128 `NEXT`, #193 `TIME FOR PRAYER` | uppercase badges | বন্ধ, থামান, পরবর্তী, নামাজের সময় | Bengali has no case. |
| #107, #268, #412 | move alert with `moveAlert.currentLocationFallback` | "…%1$@ এলাকায় আছেন" ; fallback "বর্তমান অবস্থানের" | The fallback is inserted mid-sentence; Bengali locative suffixes were avoided so both forms read acceptably. Fallback phrase is slightly awkward ("বর্তমান অবস্থানের এলাকায়"). |
| #85, #161 | "discouraged" (Friday/Saturday alone) | নিরুৎসাহিত | Neutral; "মাকরুহ" is the fiqh term but not used to avoid adding a ruling. |
| #83 | Fasting is forbidden today | আজ রোজা রাখা নিষিদ্ধ | Faithful. |
| #228-#235 compass | E N NE NW S SE SW W | পূ উ উ-পূ উ-প দ দ-পূ দ-প প | Bengali abbreviations of পূর্ব/উত্তর/দক্ষিণ/পশ্চিম; no standard abbreviations. |
| #237 | e.g. 1:30 PM | যেমন দুপুর 1:30 | Bengali day-part words used instead of AM/PM. |
| #269-#274 popover moon labels | 1st/3rd Qtr, Full, New, Waning, Waxing | প্রথম, শেষ, পূর্ণ, নতুন, ক্ষয়িষ্ণু, বর্ধিষ্ণু | Ordinal digits avoided. Moon "New Moon" long form is অমাবস্যা (astronomical conjunction). |
| #260-#267 | moon phases | প্রথম/শেষ চতুর্থাংশ, প্রায়-পূর্ণ, অর্ধচন্দ্র | "Gibbous" has no everyday word; "প্রায়-পূর্ণ চাঁদ" is descriptive. |
| #224 `banner.arc.maghribShort` | Mghrb | মাগরিব | No shorter natural form; 6 characters vs the ~5 suggested. |
| #58, #92, #213, #214 | Hilal astronomy texts | translated, symbols (q, ARCL, ARCV, W, V, ICOP, A–F) kept Latin | "S-shaped" written এস-আকৃতির; ecliptic = ক্রান্তিবৃত্ত; "photometric" = আলোকমিতিক. Technical wording needs a native astronomy-literate check. |
| #250-#252 | Arc of Light / Arc of Vision / Crescent Width | আলোর চাপ, দৃষ্টিচাপ, চাঁদের প্রস্থ | Term choices, no established Bengali. |
| #240, #241 | Odeh, Yallop | ওদেহ, ইয়ালপ | Transliterated per comment. |
| #320-#333 | method names | মিশরীয় জেনারেল অথরিটি অব সার্ভে, উত্তর আমেরিকার ইসলামিক সোসাইটি (ISNA), ইউনিভার্সিটি অব ইসলামিক সায়েন্সেস করাচি, মুসলিম ওয়ার্ল্ড লিগ, উম্মুল কুরা বিশ্ববিদ্যালয় | Partly translated, partly transliterated organisation names; MWL and ISNA acronyms kept. |
| #1, #6, #61, #259 | plural-with-count strings | one/other both given, identical text | Bengali uses numeral + classifier without plural marking. |
| #180 `Step %lld of %lld` | | "%2$lld-এর মধ্যে ধাপ %1$lld" | Reordered positional specifiers. |
| #275 `adjusted %lld min` | | "সমন্বয় %lld মিনিট" | Signed number kept by specifier. |
| #395, #427, #428 | watch/complication "m"/"h" | মি, ঘ | Short unit abbreviations; "ঘ" for hour is non-standard but compact. |
| #406 | Prayer haptics | নামাজের হ্যাপটিক | Loan term; no Bengali word. |
| #7, #396 | 24-Hour Time | 24 ঘণ্টার সময় | |
| #99, #185 | Iftar/Suhoor lead time | ইফতারের আগে: %lld মিনিট | Meaning: minutes before iftar/suhoor to notify. |
| #371-#380 notifications | | "ইফতারের আর %lld মিনিট" etc. | Natural reminder phrasing. |

No strings left untranslated. `Iqamah` stays Latin (brand), always followed by Bengali suffix with a hyphen where needed ("Iqamah-এর").
