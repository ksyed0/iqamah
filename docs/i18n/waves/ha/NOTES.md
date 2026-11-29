# Hausa (ha) translation notes

Translator: Claude. Low-resource language: no native review, no Apple Hausa resources on this Mac. Every item below needs a native Hausa Muslim reader.

## Region, script, register calls
- Latin boko script with hooked letters (ɓ ɗ ƙ); Nigeria/Niger neutral. Hooked letters were used throughout (Alƙibla, Ƙarshe, buɗa); a reader should confirm none are missing where Hausa requires them.
- Second person is the masculine default (ka, wurinka, kana). Hausa marks gender in "ka/ki"; this is a real doubt for female users. Many strings are impersonal imperatives or "a ..." to avoid it, but not all.
- "manhaja" = app, treated as feminine ("Iqamah tana ..."). Alternative: "aikace-aikace". Unsure which the community prefers.
- Prayer = "sallah"; the same word names the festival (Karamar/Babbar Sallah). Context separates them but it is ambiguous in "Eid" term.
- Counted units: "minti" (one) / "mintuna" (other); Hausa normally counts with the singular ("minti 5"), so both forms are acceptable. Plural-exempt count-neutral strings use "min" (latin allowlist).
- "at <time>" is rendered "karfe <time>" everywhere. Doubt: "karfe" strictly means o'clock; "da misalin" or "a" are alternatives. Affects prayerRow.a11y.atTime, "%@ at %@", Sunrise at %@, Iftar at, until %@ at %@, at %@ · %@, Maghrib/Fajr notification bodies.
- Apple terms: Apple has no Hausa localisation, so "System Settings → General → Login Items", "Privacy & Security > Location Services", "Dynamic Island", "Live Activity", "Login Items" stay English (keys: settings.launchAtLogin.*, error.locationServices*, error.recovery.locationDenied, Approve in Login Items, Live Activity (Dynamic Island), Shows prayer countdown...). iPhone, Mac, Watch settings stay Latin.
- Uppercase strings (CLOSE, STOP, NEXT, TIME FOR PRAYER) translated as RUFE, DAKATAR, NA GABA, LOKACIN SALLAH.
- Compass: A (Arewa), K (Kudu), G (Gabas), Y (Yamma); intercardinals AG AY KG KY (two-letter forms are my construction).
- Digits: literal digits stay ASCII (29, 30, 25 km, 3072 x 2304, 15 Sha'aban).
- Cognate keys recorded in docs/i18n/cognates/ha.json: Live Activity (Dynamic Island), complication.countdown.minutes, "%@: %@%lldm".

## Glossary doubts
| term id | choice | alternatives / doubt |
|---|---|---|
| fajr | Asuba | Subhi, Subuh |
| dhuhr | Azahar | Zuhr; same for widget short label |
| asr | La'asar | spelling La'asar vs Laasar |
| maghrib | Magariba (arc label Mgrb) | Maghariba; short form Mgrb is my abbreviation |
| isha | Isha'i | Isha |
| duha | Walaha | Duha; confirm which is used by Hausa Muslims |
| tahajjud | Tahajjud (subtitle "Sallar dare") | |
| sunrise | Fitowar rana | Hudowar rana |
| qibla | Alƙibla | Alkibla/Kibla |
| adhan | kiran sallah | azan |
| suhoor | Sahur | |
| iftar | Buɗa baki | |
| hilal / crescent | Jinjirin Wata ("Kallon Jinjirin Wata" = Hilal Watch) | "Hilal" is also used by some; "Kallon" (watching) vs "Ganin" |
| moon-sighting | Ganin Wata | |
| hijri | Hijira (kalandar Hijira) | |
| sunnah | Sunna | |
| makkah | Makka ("Makka Mai Daraja" for al-Mukarramah) | honorific is my rendering |
| ayyam-al-beed | Ayyamul Bid | no certain Hausa name for "white days"; transliterated |
| eid / fitr / adha | Sallah / Karamar Sallah / Babbar Sallah | |
| tashriq | Tashriƙ | |
| laylat-al-baraah | Lailatul Bara'a | Daren Nisfu Sha'aban |
| mabath | Mab'ath na Annabi | doubt |
| shaban / dhul-hijjah | Sha'aban / Zulhijja | Zulhajji also heard |
| calc names | MWL: Ƙungiyar Musulmin Duniya; ISNA: Ƙungiyar Musulunci ta Arewacin Amurka; Egyptian: Hukumar Binciken Ƙasa ta Masar (short Masar); Tehran institute: Cibiyar Nazarin Yanayin Ƙasa, Jami'ar Tehran ("Geophysics" rendered as "yanayin ƙasa", doubtful); Karachi: Jami'ar Kimiyyar Musulunci | organisation names have no established Hausa form |
| asr-standard | Daidaitacce (Shafi'i/Maliki/Hanbali) | "standard" calque; doubt |
| shia / sunni | Shi'a / Sunni | |

## Strings with doubts
| key | English | choice | doubt |
|---|---|---|---|
| Crescent visibility ... (long text) | S-curve explanation | translated with "equator", "ecliptic" kept Latin | astronomy vocabulary, low confidence |
| Her Majesty's Nautical Almanac Office ... | HMNAO text | "Ofishin Nautical Almanac na Mai Martaba Sarauniya"; "photometric" kept | low confidence |
| Uses arc of light ... / Uses crescent width ... | criteria | arc of light, arc of vision, q-value, arcminutes kept in English | no Hausa terms |
| Map cells show ... | map footnote | grid, latitude, Mercator kept | |
| hilal.sighting.arcl / arcv / width | Arc of Light / Vision / Crescent Width | Kusurwar Haske / Kusurwar Gani / Faɗin Jinjirin Wata | |
| moon.phase.waning/waxingGibbous | gibbous | "Wata Mai Raguwa/Ƙaruwa (Gibbous)" | no Hausa term known |
| moon.phase.a11y | %1$@, %2$ days old | "yana da kwana %arg" | Hausa counts with singular "kwana" |
| 29th / 30th / evenings | | "na 29", "Maraice na 29" | "maraice" chosen over "yamma" (yamma also means west) |
| OK / betaNotice.ok | OK | "To" | informal acknowledgement; alternative "Yayi" |
| Dismiss | Dismiss | Rufe (same as Close) | |
| Civil / Tabular | Hijri calendar variants | Na farar hula / Na jadawali | |
| Friday/Saturday alone | discouraged | "Ba a so a keɓe ... da azumi" (makruh) | fiqh wording, owner check |
| Fasting is forbidden today | | "An haramta azumi yau" | |
| Shia tradition: commemoration day | | "Al'adar Shi'a: ranar tunawa" | |
| Prayer haptics | | "Girgiza lokacin sallah" | "girgiza" (vibration); unsure |
| complication.countdown.hoursMinutes | %1$lldh %2$lldm | "%1$lldaw %2$lldm" | "aw" (awa) is my abbreviation |
| watch.qibla.turnLeft/Right | | "Juya %.0f° hagu/dama" | physical directions, not mirrored |
| A Free App for the Community | | "Manhaja ta Kyauta ga Al'umma" | |
| Local Sighting | | "Ganuwa a Wurinka" | |
| Optical aid | | "Na'urar taimakon gani" | |
| Alert / alert tone | | "faɗakarwa" | may be read as warning; alternative "sanarwa" is used for notifications |
| Adhaan tone names | Hero, Soft Ping, Glass Bell, Light Chime, Gentle Breeze | Jarumi, Ƙaramar Ƙara, Ƙararrawar Gilashi, Ƙaramar Ƙararrawa, Iska Mai Sanyi | invented, short |
| calc.recommendedFor | Recommended for %@ | "An ba da shawara don %@" | |
| error.* strings | | plain Hausa; "coordinates", "latitude", "longitude" kept English | |
| Hijri day offset | | "Bambancin ranar Hijira" | |
| Have you moved? | | "Ka canza wuri?" | masculine |
| betaNotice.* | | "Samfotin fassara"/"fassarar gwaji" | |

No strings were left untranslated.
