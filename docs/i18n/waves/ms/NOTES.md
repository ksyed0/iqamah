# Malay (ms, Malaysia) translation notes

Variety: standard Malay as used in Malaysia (Latin script, Dewan Bahasa dan Pustaka spelling, JAKIM prayer names Subuh, Syuruk, Zohor, Asar, Maghrib, Isyak). Not Indonesian (no Zuhur/Magrib/Isya, no "Anda" capitalised: lowercase "anda"). Second person "anda" throughout; sentence case for sentences, title case kept where English uses it for titles/buttons.

Apple terms checked in this Mac's `ms` loctables (System Settings extensions): Settings = "Seting" (so "Seting Sistem" for System Settings, not verified as a whole), General = "Umum", Login Items = "Item Log Masuk", Privacy & Security = "Privasi & Keselamatan", Live Activities = "Aktiviti Langsung", Lock Screen = "Kunci Skrin". "Perkhidmatan Lokasi" (Location Services) and "Seting Sistem" were NOT found in a loctable; guessed from the pattern. Dynamic Island, iPhone, Mac, Apple Watch, GPS kept Latin.

All 431 entries translated; all gates (`check_catalogs.py --lang ms --require-glossary`, source gates) pass on a scratch copy of the catalogs with the translations applied.

## Uncertain items (for the reviewer / a native speaker)

| Id / key | English | Choice | Alternatives / why |
|---|---|---|---|
| glossary hilal, moon-sighting; `Hilal Watch`, `menu.moonSighting` | Hilal Watch / Moon Sighting… | "Cerapan Hilal" / "Cerapan Anak Bulan…" | "Rukyah Hilal", "Pemerhatian Hilal". Cerapan is the official Malaysian word for observation; two different phrasings (Hilal vs Anak Bulan) are used because the glossary has two required terms. |
| glossary sunnah | Sunnah (Times) | "sunat" ("Waktu Solat Sunat"; watch title just "Sunat") | "Sunnah" kept as alt. Standalone watch title "Sunat" could be misread (circumcision); "Sunnah" would be unambiguous but loses the Malay form. |
| glossary iftar | Iftar | "Berbuka" / "waktu berbuka" | "Iftar" is also understood in Malaysia; "berbuka puasa" is the everyday phrase. |
| glossary duha / tahajjud | Duha / Tahajjud | "Dhuha" / "Tahajud" | Spelling variants Duha, Tahajjud (kept as alts). |
| glossary calc-mwl | Muslim World League | "Liga Muslim Sedunia" | "Liga Dunia Islam", "Rabitah Alam Islami". No single official Malay name known. |
| glossary calc-egypt | Egyptian General Authority of Survey | "Pihak Berkuasa Am Ukur Mesir", short "Mesir" | Literal; short form drops "General Authority". |
| glossary calc-isna | Islamic Society of North America | "Persatuan Islam Amerika Utara (ISNA)" | Literal translation. |
| glossary laylat-al-baraah | Laylat al-Bara'ah | "Malam Nisfu Syaaban" | Malay uses Nisfu Syaaban; "Lailatul Baraah" kept as alt. |
| glossary mabath | Mab'ath an-Nabi | kept "Mab'ath an-Nabi" | Malaysian Sunni practice marks 27 Rejab as Israk Mikraj; the English describes a Shia observance, so the name is transliterated unchanged. Owner may want to confirm. |
| glossary tasua | Tasu'a | "Tasu'a" | Rare in Malay; no established form. |
| glossary eid(-al-fitr/-al-adha) | Eid ... | "Hari Raya Aidilfitri" / "Hari Raya Aidiladha" | Standard Malaysian forms; Aidiladha also "Hari Raya Haji / Korban". |
| glossary hijri | Hijri | "Hijrah" ("Kalendar Hijrah") | "Hijri" kept as alt. |
| glossary asr-standard / `asr.method.standard` | Standard (Shafi'i/Maliki/Hanbali) | "Piawai (Syafie/Maliki/Hanbali)" | "Standard" is also common in Malay UIs; Piawai is the DBP word. Shafi'i written "Syafie" (Malaysian usage). |
| `Friday alone is discouraged...`, `Saturday alone...` | discouraged | "tidak digalakkan" | Fiqh term would be "makruh"; kept the neutral wording of the source. Owner to confirm. |
| `Fasting is forbidden today` | forbidden | "diharamkan" | Matches the ruling for Eid and Tasyrik days; faithful. |
| `29th`, `29th Evening`, `Evening` | evening | "Ke-29", "Petang ke-29", "Petang" | Evening = petang (late afternoon/dusk) which matches sighting after Maghrib; "Malam" would mean night. |
| `Mute` / `Unmute` family | mute | "Bisukan" / "Nyahbisukan" | Apple Malay wording for mute not verified; "Senyapkan" is an alternative (and "Senyap" is used for the Silent adhaan choice). |
| `Adj`, `Calc'd`, `Final` | abbreviations | "Lar.", "Dikira", "Akhir" | "Lar." for pelarasan is not an established abbreviation; check column width. |
| `banner.arc.maghribShort` | Mghrb | "Magh" | 4 characters to fit under the dot; Maghrib is not otherwise abbreviated in Malay. |
| `watch.*` / complication `%lldmin`, `%1$lldj %2$lldmin` | m / h m | "min", "j" (jam) | Malay abbreviations are min and j; "m" alone would have equalled English (gate untranslated-english). Widgets may be a few characters longer than English; check on device. |
| `e.g. 1:30 PM` | PM | "cth. 1:30 PTG" | Malay PG/PTG (pagi/petang) for AM/PM; actual time text comes from the formatter. |
| compass.* | N S E W NE NW SE SW | U S T B TL BL Tg BD | Utara, Selatan, Timur, Barat, Timur Laut, Barat Laut, Tenggara, Barat Daya. S equals English (allowed by shared key exemption). |
| `qiblah.panel.bearing` | Bearing | "Azimut" | "Bearing" is also used by Malay speakers; Azimut is the technical Malay term. |
| `qiblah.panel.makkah` | Makkah al-Mukarramah | unchanged | In cognates (al-Mukarramah). |
| `moon.phase.*Gibbous` | Gibbous | "Bulan Cembung Membesar/Mengecil" | Gibbous is rarely named in Malay; "cembung" (convex) is descriptive. Waxing/waning: Membesar/Mengecil (alt: Menokok/Susut). |
| `hilal.sighting.arcl/arcv` | Arc of Light / Vision | "Arka Cahaya", "Arka Penglihatan" | "Arka" (arc) literal; astronomy term "lengkok" is an alternative. |
| `Uses crescent width ... Odeh` | arcminutes | "minit lengkok" | Standard Malay for arcminute. |
| `The S-Curve` | S-Curve | "Lengkung-S" | |
| `Tabular` | Tabular (calendar) | "Berjadual" | "Jadual"/"Aritmetik" alternatives. |
| `Live Activity (Dynamic Island)` | | "Aktiviti Langsung (Dynamic Island)" | Apple's own Malay name; Dynamic Island kept Latin. |
| `settings.launchAtLogin.*`, `error.locationServicesDenied`, `error.recovery.locationDenied` | System Settings paths | "Seting Sistem → Umum → Item Log Masuk"; "Seting Sistem > Privasi & Keselamatan > Perkhidmatan Lokasi" | First segments verified in this Mac's ms loctables; "Seting Sistem" and "Perkhidmatan Lokasi" assumed. |
| `Tahajjud and Duha prayer windows`, `sunnah.duha.subtitle` | | "Tempoh solat Tahajud dan Dhuha", "Solat Waktu Pagi" | "Solat Dhuha" would repeat the term already shown. |
| `Hijri day offset: %@%lld` | offset | "Ofset hari Hijrah" | "Anjakan" alternative. |
| `hilal.share.text` | ... of globe easily visible | "... %2$@ glob mudah dilihat" | Percentage placeholder precedes "glob"; reads as "12% glob mudah dilihat". |
| `moveAlert.currentLocationFallback` | your current location | "lokasi anda sekarang" | Inserted mid-sentence: "Nampaknya anda berada di lokasi anda sekarang, ..." is slightly awkward but mirrors the English. |

## Plurals and digits
Malay has only `other`; the four plural/substitution entries carry `other` only (minit, hari). Literal digits in the source (24, 25 km, 29th, 1:30, 3072 × 2304, 737, 9+10) stay ASCII; "29th" is written "ke-29".

## Cognates (docs/i18n/cognates/ms.json)
Only "OK" and "al-Mukarramah". Other identical values (Hanafi, Karachi, Tehran, Umm Al-Qura, Ja'fari, Maghrib, MWL, ISNA, HMNAO, Odeh, Yallop, Beta, km) are covered by the shared allowlist.
