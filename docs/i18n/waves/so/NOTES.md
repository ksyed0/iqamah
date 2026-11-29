# Somali (so) translation notes

Translator: Claude (Task T, wave 3). Low-resource language, held (does not gate a release). No native speaker has reviewed anything; every leaf is `needs_review`. Strings are deliberately short and literal where unsure.

## Region / script calls
- Latin script (official Somali orthography): `c` = ayn, `x` = ha, `q`, `dh`, `sh`; hamza written `'`. Region: Somalia (standard Northern/Common Somali), not Kenyan/Ethiopian dialects.
- Prayer names follow the brief: Subax, Duhur, Casar, Maqrib, Cishe, Qorrax-soo-bax, Tahajjud, Duxa. Aadaan, Qiblada, Suxuur, Iftar, Soon, Ramadaan, Hilaal.
- Register: polite imperative, second person, no slang. Verbs like "taabo si aad u ..." for "tap to ...".
- Numerals: literal digits stay ASCII (29-ka, 25 km, 3072 x 2304). Ordinals as `N-ka`.
- Minute / hour abbreviations (count-neutral, plural-exempt keys): `daq` in text, `d` (minutes) and `sc` (hours) in the compact watch formats. Unsure `d`/`sc` are recognised; there is no standard Somali abbreviation.
- Plurals: Somali needs `one` and `other`. After a numeral the noun is singular (`5 daqiiqo`), so both forms are the same for minutes; `maalin` (one) vs `maalmood` (other) for days.
- Compass letters: Waqooyi = W (N), Koonfur = K (S), Bari = B (E), Galbeed = G (W), combinations WB WG KB KG. Doubt: the letter W now means north (Waqooyi) while English W means west; users with English habits may be confused. Alternative: keep N/S/E/W (would need allowlisting).
- Apple terms: Apple has no Somali localisation, so no Apple wording was available. "Login Items", "System Settings", "General", "Privacy & Security", "Location Services", "Dynamic Island", "Live Activity", "Watch" were kept in English (cognates entry for the Live Activity key).
- Uppercase source strings (CLOSE, STOP, NEXT, TIME FOR PRAYER) are translated to uppercase Somali (XIR, JOOJI, XIGA, WAKHTIGA SALAADDA) because the source value itself is uppercase. Keys marked "shown uppercased" are in normal case.

## Terms (glossary.json), highest-risk first
| id | English | Choice | Alternatives / doubt |
|---|---|---|---|
| isha | Isha | Cishe | Brief says Cishe. Everyday spelling is also Cishaa / Cisha'; "cishe" also means "about/approximately" in Somali, so it can read oddly in a sentence ("Cishe iyo Subax"). Native check needed. |
| sunrise | Sunrise | Qorrax-soo-bax | Shuruuq (Arabic loan). Hyphenation/spelling (qorrax vs qorax) not standardised. |
| mabath | Mab'ath an-Nabi | Mabcathka Nabiga | 27 Rajab is widely marked by Somalis as Isra iyo Micraaj; translated literally per the source. Owner to confirm. |
| laylat-al-baraah | Laylat al-Bara'ah | Habeenka Baraa'ah | Habeenka Nus Sacbaan (night of mid-Sha'ban), commonly said. |
| tasua | Tasu'a | Taasuuca | No established Somali spelling known. |
| ayyam-al-beed | Ayyam al-Beed | Maalmaha Cad | Ayyaamul Biid also heard. |
| hilal / crescent | Hilal / crescent | Hilaal (both) | One word for both; no distinct Somali word for the crescent shape found. "Hilal Watch" = Eegista Hilaalka (invented descriptive name). |
| moon-sighting | Moon Sighting | Arkidda Hilaalka | Eegista Dayaxa. Not an established phrase. |
| iftar | Iftar | Iftar | Afur is the everyday Somali word; Iftar kept as in the brief. |
| asr-standard | Standard | Caadi | Literal "usual/standard". Majority-position wording not used. |
| shia / sunni | Shia / Sunni | Shiico / Sunni | Somali also writes Suni. |
| live-activity | Live Activity | kept English | No Somali Apple term. |
| calc methods | MWL, ISNA, Egyptian, ... | MWL: Rabitada Caalamka Islaamka; ISNA: Ururka Islaamka ee Waqooyiga Ameerika; Egypt: Masar; Karachi: Karaaci; Jacfari | Organisation names translated by me, not verified against official Somali names. |
| months | Muharram, Sha'ban, Shawwal, Dhul-Hijjah | Muxarram, Sacbaan, Shawaal, Dhul-Xijjo | Spellings (Showaal, Dhul-Xijja) not verified. |
| eid | Eid al-Fitr / al-Adha | Ciidul Fitri / Ciidul Adxa | Ciid-ul-Fidri, Ciidul Adxaa also seen. |

## Strings I am unsure about
| key | English | My choice | Why unsure / alternative |
|---|---|---|---|
| `Cancel` | Cancel | Laabo | "Laabo" (withdraw) is my pick; alternative "Ka noqo". Not sure which is idiomatic on buttons. |
| `Done` | Done | Dhammaad | Alternative "Dhammaystir" or "Waa hagaag". |
| `Settings` / `menu.settings` | Settings | Habaynta | Alternative "Dejimaha". Also used: "Habaynta Xisaabinta". |
| `Mute` / `Unmute` family | Mute / Unmute | Aamusi / Shid codka | "Shid codka" = turn the sound on. No standard UI wording; "Aamusi" is clear. |
| `Detect my location` | Detect my location | Ogow goobtayda | Literal "know/detect"; alternative "Hel goobtayda". |
| `Auto-detect if I move > 25 km` | (same) | Si toos ah u ogow haddii aan ka durko 25 km ka badan | ">" rendered as "ka badan"; "durko" (relocate) verb is a guess. |
| `Calc'd`, `Adj`, `Final`, legend | column headers | Xisaab, Hag., Kama dambays, "Xisaab -> hag. -> Kama dambays" | Abbreviations are invented; "Kama dambays" (final) may be too long for the column. |
| `Calibrated` / `Recalibrate` | | La hagaajiyay / Dib u hagaaji | Same root as "adjustment" (hagaajin); may be confusing. |
| `Civil`, `Tabular` | Hijri calendar variants | Madani, Jaantus | Madani (civil) and Jaantus (table) are guesses. |
| `Criterion` | Criterion | Halbeegga | Alternative "Shuruud". |
| `Optical aid` / `Optical aid needed` | | Aalad muraayad (...ayaa loo baahan yahay) | "Aalad muraayad" = "glass instrument"; binoculars/telescope. |
| crescent S-curve text, Map cells text, Yallop, Odeh, HMNAO texts | astronomy | | Technical terms equator, ecliptic, latitude, Mercator, ARCL/ARCV, q-value, ICOP are left in Latin with Somali grammar around them; Somali astronomy vocabulary (qaanso for arc, ballac for width) is my best guess. Whole paragraphs need a native astronomer/reader. |
| `hilal.sighting.arcl` / `arcv` | Arc of Light / Arc of Vision | Qaansada Iftiinka / Qaansada Aragga | "Qaanso" (arc) guess. |
| `moon.phase.*` | phase names | Rubuca Koowaad, Dayax Buuxa, Rubuca Ugu Dambeeya, Dayax Cusub, Hilaal Kordhaya/Yaraanaya, Dayax Buuxa oo Kordhaya/Yaraanaya | Gibbous phases are descriptive ("full moon that is growing/shrinking"); nothing established found. "Kordhaya" = growing, "Yaraanaya" = shrinking. |
| `popover.moon.*` | 1st Qtr, 3rd Qtr, Full, New, Waning, Waxing | Rubuc 1, Rubuc 3, Buuxa, Cusub, Yaraanaya, Kordhaya | Short forms invented. |
| `sunnah.duha.subtitle` | Morning Prayer | Salaadda Barqada | Avoids repeating "Duxa". "Barqo" = early morning; unsure. |
| `sunnah.tahajjud.subtitle` | Night Prayer | Salaadda Habeenka | Fine, flagged only for review. |
| `Sunni Sunnah fast` | | Soon sunno ah ee Sunni | Rewritten for grammar: "fast that is sunnah, per Sunni". |
| `Friday alone is discouraged...` / `Saturday alone...` | makruh | "...in la soomo waa makruuh" | Fiqh term makruuh kept as a loanword. Ruling text translated faithfully, nothing added. |
| `Fasting is forbidden today` | | Soonku maanta waa xaaraan | xaaraan = haram. |
| `Annual: Ashura (9+10 Muharram)` etc. | | "Sannad kasta: ..." | "Annual" rendered "every year". |
| `Monthly: Ayyam al-Beed (13-15)` | | Bil kasta: Maalmaha Cad (13-15) | See term table. |
| `Hi-res (3072 x 2304)` | | Tayo sare | "high quality" instead of "high resolution". |
| `Approve in Login Items`, `settings.launchAtLogin.*`, `error.locationServicesDenied`, `error.recovery.locationDenied` | System Settings paths | System Settings, General, Login Items, Privacy & Security, Location Services kept in English | No Apple Somali wording to match. `Approve in Login Items` = "Ku ogolow Login Items". |
| `Launch at Login` | | Bilow marka la galo | "start when one logs in". |
| `Live Activity (Dynamic Island)` | | English kept | Cognates `keys` entry. |
| `Shows prayer countdown in Dynamic Island...` | | "...shaashadda xirnaanta" | "lock screen" = "shaashadda xirnaanta" is my literal wording. |
| `Iqamah is free and open source...` | | | "bangiga cuntada" (food bank) literal; "open source" left in English in parentheses. |
| `Iftar at` | | Iftar saacadda | Reads "Iftar at (time)". |
| `Iftar lead time: %lld min` and Suhoor equivalent | | Wakhtiga digniinta ... %lld daq | "daq" abbreviation invented. |
| `%@: %@%lldm`, `complication.countdown.*` | clock-style | `...d`, `...sc ...d` | `d` and `sc` unverified on a watch face. |
| `prayerRow.a11y.adjusted` | adjusted %lld min | la hagaajiyay %lld daq | |
| `qibla.visionOS.worldTrackingUnsupported` | | Raadraaca adduunka (world tracking) ... | Term kept in brackets. |
| `qiblah.panel.bearing` | Bearing | Xagal | "Xagal" = angle; bearing proper term not known. |
| `hilal.share.text` | ... via Iqamah | "... · ka Iqamah" | "via" rendered "ka" (from). |
| `hilal.share.encodeFailed` | Could not encode image. | Sawirka lama koodhayn karin. | "koodhayn" is a loan from "code"; alternative simpler wording needed. |
| `moveAlert.currentLocationFallback` | your current location | goobtaada hadda | Inserted mid-sentence; reads acceptably in the Somali sentence. |
| `error.invalidCoordinates` | latitude / longitude | ballac / dherer | Standard Somali for latitude/longitude unverified. |
| `adhaan.name.tone_*` | Gentle Breeze, Glass Bell, Hero, Soft Ping, Light Chime | Dabayl Jilicsan, Dawaco Muraayad, Geesi, Ping Jilicsan, Gilgil Fudud | Names of sounds; creative, unverified. |
| `appearance.*` | Dark / Light / System | Madow / Iftiin / Nidaam | "Iftiin" = light(ness); alternative "Cad". |
| `Prayer mat facing Qiblah direction` | | Sajaadada oo jihada Qiblada u jeedda | Sajaado (prayer mat). |
| `Qibla compass` | | Kombaska Qiblada | Kombas = loan. |
| `betaNotice.*`, `settings.language.*` | | | Standard phrasing, but untested by a native reader. |
| `Privacy` | Privacy | Qarsoodi | Alternative "Asturnaanta". |
| `Different organisations use different angles for Fajr and Isha.` | | ...Subax iyo Cishe | See Isha doubt. |
| `Evening` / `29th Evening` | | Fiid / Fiidka 29-ka | Fiid = evening. |

## Cognates
`docs/i18n/cognates/so.json`: value `OK`; key `Live Activity (Dynamic Island)`. Other identical words (Iftar, Tahajjud, ISNA, MWL, HMNAO, Odeh, Yallop, Tehran, Beta) are in the shared allowlist.
