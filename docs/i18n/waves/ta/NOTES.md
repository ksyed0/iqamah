# Tamil (ta) translation notes

Translator: Claude. Every leaf is `needs_review`; no native speaker has reviewed it. Gates (placeholder, plural, wrong-script, glossary, cognates) were run on a scratch copy of the repo and pass; the shared catalogs were not touched.

## Region / script calls
- Tamil script only. Neutral across Tamil Nadu / Sri Lanka / Malaysia / Singapore; Tamil-Muslim usage for religious terms as requested.
- Prayer names: ஃபஜ்ர், லுஹர், அஸர், மஃக்ரிப், இஷா; sunrise = சூரிய உதயம்; Duha = ளுஹா; Tahajjud = தஹஜ்ஜுத்.
- Adhan = பாங்கு; fasting = நோன்பு; Suhoor = ஸஹர்; Iftar = இஃப்தார்; Ramadan = ரமலான்; Qibla = கிப்லா; Eid = பெருநாள்; Sunnah = ஸுன்னத்; Makkah = மக்கா; Hijri = ஹிஜ்ரி; mosque = பள்ளிவாசல்; prayer (salah) = தொழுகை.
- Register: polite neutral; buttons and labels use short imperative/infinitive forms (தொடரவும், சேமி, மூடு, ரத்துசெய்). The mix of "-வும்" (polite) and bare imperative (சேமி, மூடு, நிறுத்து) follows Apple's Tamil UI habit but is not fully uniform; a native pass should unify it.
- Digits: literal digits stay ASCII (29-ஆம், 25 கி.மீ., 24 மணி). Ordinals use "-ஆம்" suffix with a hyphen.
- Plurals: only `one` and `other` (CLDR); Tamil nouns after numerals are the same in practice, so one = singular noun (நிமிடம், நாள்) and other = plural (நிமிடங்கள், நாட்கள்). Signed counts keep %arg in both forms.
- Latin retained on purpose: Iqamah (brand, suffixes attached with a hyphen, e.g. Iqamah-ஐ), iPhone, Mac, Watch, GPS, Dynamic Island, MWL, ISNA, HMNAO, ARCL/ARCV/ICOP/q/V/W symbols. No cognates file entries were needed (cognates/ta.json stays empty).
- Time units: நிமி. (minute, in running text), நி (very short, watch), ம (hour, complication), கி.மீ. (km).
- Arrows (→ ›) are kept: Tamil is LTR.

## Doubts (for the reviewer and a future native speaker)

| key / term | English | choice | alternatives / why unsure |
|---|---|---|---|
| adhan | Adhan/Adhaan | பாங்கு | அதான் is understood and used in Sri Lanka/Malaysia media; பாங்கு chosen as the Tamil Nadu Muslim word. Stem பாங்க in glossary alt covers inflections (பாங்கை). |
| asr-standard, `asr.method.standard`, watch `Standard` | Standard (Shafi'i/Maliki/Hanbali) | நிலையான (ஷாஃபிஈ/மாலிகி/ஹன்பலி) | Plain "standard". Alternative: ஜும்ஹூர் or "பெரும்பான்மை முறை". Unsure it is clear alone on the watch. |
| hilal / crescent / Hilal Watch | Hilal Watch | பிறை கண்காணிப்பு | பிறை is the established Tamil word for the new crescent; ஹிலால் avoided. "Moon Sighting" = பிறை பார்த்தல். Waxing/Waning Crescent = வளரும்/தேயும் பிறை (Tamil also has வளர்பிறை/தேய்பிறை as lunar fortnights, which are Hindu-calendar loaded). |
| `moon.phase.*Gibbous`, `*Quarter` | Waxing/Waning Gibbous, First/Last Quarter | வளரும்/தேயும் முக்கால் நிலவு; முதல்/கடைசி கால்பகுதி | Astronomical Tamil terms are not standardised; wording is descriptive. New Moon = புதிய நிலவு (அமாவாசை avoided as Hindu-calendar loaded). |
| `fasting.*` Tashriq, Ayyam al-Beed, Tasu'a, Mab'ath | Islamic observances | தஷ்ரீக், அய்யாமுல் பீள், தாசூஆ, மப்அஸ் அந்-நபி | Transliterations; spelling not standardised (பீள்/பீழ், தாசூஆ/தாசுஆ). Mab'ath: Tamil Sunnis know 27 Rajab mainly as Mi'raj night; kept the app's Shia term transliterated. |
| laylat-al-baraah | Laylat al-Bara'ah | பராஅத் இரவு | Common Tamil-Muslim name (Shab-e-Barat); not a literal rendering of "15 Sha'ban". |
| Eid names | Eid al-Fitr / Eid al-Adha | நோன்புப் பெருநாள் / ஹஜ்ஜுப் பெருநாள் | Established Tamil names; ஈத்/ஈது and ரம்ஜான்/பக்ரீத் colloquial alternatives. |
| `Fasting is forbidden today` | Fasting is forbidden today | இன்று நோன்பு நோற்பது தடைசெய்யப்பட்டுள்ளது | Faithful and neutral; ஹராம் (Arabic term) not used. Owner to confirm fiqh register. |
| `Friday alone is discouraged...` / Saturday | discouraged | ...நோன்பிருப்பது ஊக்குவிக்கப்படுவதில்லை | Literal "is not encouraged"; the fiqh word மக்ரூஹ் (makruh) would be stronger and was not added. Owner to confirm. |
| `Crescent visibility follows...` | astronomy text | முழு உரை | "ecliptic" rendered சூரியனின் தோற்றப் பாதை (descriptive, no standard Tamil term in lay use); "geometrically elongated" rendered வடிவியல் ரீதியாக விலகல் (elongation = விலகல்). Reviewer: astronomy accuracy. |
| `Her Majesty's Nautical Almanac Office ...` | HMNAO description | HM கடல்சார் பஞ்சாங்க அலுவலகம் (HMNAO) | "Her Majesty's" abbreviated to HM; "almanac" = பஞ்சாங்கம் (also used for Hindu almanac; no other common Tamil word). Same for "Indian Astronomical Ephemeris" = இந்திய வானியல் பஞ்சாங்கம். |
| `hilal.criterion.odeh/yallop` | Odeh, Yallop | ஓடே, யல்லப் | Transliterated names; spelling of ஓடே uncertain (ஒதே / ஒடே). |
| `hilal.sighting.arcl/arcv` | Arc of Light / Vision | ஒளி வில் / பார்வை வில் | "arc" as வில் (bow/arc); descriptive. |
| calc method names | MWL, ISNA, Egyptian, Karachi, Tehran, Umm Al-Qura, Ja'fari | முஸ்லிம் உலக லீக், வட அமெரிக்க இஸ்லாமிய சங்கம் (ISNA), எகிப்திய பொது நில அளவை ஆணையம், கராச்சி, தெஹ்ரான், உம்முல் குரா, ஜஃபரி | No established Tamil forms for the organisations; descriptive translations. Short forms MWL/ISNA kept Latin as in other languages; Egyptian short = எகிப்து. |
| `live-activity` | Live Activity (Dynamic Island) | நேரடிச் செயல்பாடு (Dynamic Island) | No Tamil system resources are on this Mac, so Apple's own Tamil name could not be checked. Dynamic Island kept Latin. |
| System Settings path | System Settings → General → Login Items; Privacy & Security > Location Services | கணினி அமைப்புகள் → பொது → உள்நுழைவு உருப்படிகள்; தனியுரிமை & பாதுகாப்பு > இருப்பிடச் சேவைகள் | From memory of Apple's Tamil wording; not verified (macOS has no Tamil UI; iOS Tamil strings may differ: சிஸ்டம்/அமைப்புகள்). |
| `compass.*` | N S E W + intercardinals | வ தெ கி மே; வகி வமே தெகி தெமே | Tamil direction initials (வடக்கு, தெற்கு, கிழக்கு, மேற்கு). Single-letter initials are not an established convention. |
| `watch.qibla.face` | Face %1$.0f° %2$@ | நோக்கு %1$.0f° %2$@ | Terse; "நோக்கு" = face/look toward. |
| `watch.qibla.turnLeft/Right` | Turn %.0f° left/right | இடப்புறம்/வலப்புறம் %.0f° திரும்பு | Physical directions. |
| `prayerRow.a11y.atTime` | %1$@ at %2$@ | %1$@: %2$@ | Tamil "at (time)" needs a postposition after the formatted time (மணிக்கு) that reads badly after "5:12 AM"; colon used instead. Same for `%@ at %@` widget (space only) and `at %@ · %@`. |
| `Sunrise at %@` | | சூரிய உதயம்: %@ | Same reason (no "at"). |
| `until %@ at %@` | | %1$@ வரை (%2$@) | Same reason. |
| `notification.prayerTime.body` | It is time for %@ | %@ நேரம் வந்துவிட்டது | Does not say "prayer" so it also reads right for Sunrise. |
| `notification.fasting.iftar.body` etc. | Iftar in %lld min | இஃப்தாருக்கு %lld நிமி. | Count-neutral abbreviation நிமி. (plural-exempt). Watch short form நி. |
| `Select adhaan for %@`, `No adhaan set for %@` | | %@ க்கான / %@ பாங்கு ... | A prayer name followed by a case suffix as a separate word (Tamil joins suffixes to the noun; impossible with a runtime placeholder). Same for `%@ இலிருந்து`. |
| `Iqamah is free and open source...` | charity message | ...பள்ளிவாசல், உணவு வங்கி... | "food bank" = உணவு வங்கி (literal). |
| `Hi-res` | | உயர் தெளிவு | |
| `appearance.*` | Dark/Light/System | இருண்டது / ஒளிரும் / கணினி | Apple Tamil may use இருள்/ஒளி/சிஸ்டம். |
| `Calibrated`, `Recalibrate` | | சீராக்கப்பட்டது, மறுசீரமை | |
| `settings.language.beta` | Beta | பீட்டா | Transliterated; "Beta" Latin would also be understood. |
| `Adj`, `Calc'd`, `Final` | table headers | சீர், கணக்கு, இறுதி | Very short column abbreviations. |
| `Local Sighting` | | உள்ளூர் பார்வை | |
| `qiblah.panel.*` | Bearing / From / To | திசைக்கோணம் / தொடக்கம் / சேருமிடம் | |
| `moveAlert.currentLocationFallback` | your current location | உங்கள் தற்போதைய இருப்பிடம் | Inserted into a sentence where the case suffix follows the placeholder as a separate word ("%1$@ பகுதியில்"). |
