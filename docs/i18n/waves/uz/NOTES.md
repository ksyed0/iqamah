# Uzbek (uz) translation notes

Translator: Claude (wave 3, held language, low resource). Script and region: **Uzbek, Uzbekistan, Latin script** (modern official alphabet). No native speaker has reviewed anything; every doubt is listed below. Gates were dry-run in a scratch copy (apply + `check_catalogs.py --lang uz --require-glossary` and source gates: exit 0).

## Decisions that apply everywhere

- **Orthography:** `oʻ` `gʻ` use U+02BB; the tutuq sign in Arabic loanwords uses U+02BC (Shaʼbon, Kaʼba, Baroʼat, Jaʼfariy, Shofeʼiy). The glossary gate folds both to `'`. Native users may type plain `'`: check how the OS keyboard produces these.
- **Prayer names:** Bomdod, Peshin, Asr, Shom, Xufton, Quyosh chiqishi (sunrise), Tahajjud, Chosht (Duha). Azon, saharlik, iftor, Ramazon, Roʻza hayit, Qurbon hayit, hilol.
- **Register:** polite plural imperative ("-ing" forms: Tanlang, Oching) for sentences; buttons and toggles use the infinitive/noun (Saqlash, Yoqish). "siz" form implied, never "sen".
- **Brand:** "Iqamah" Latin, with Uzbek case suffixes attached directly where needed (Iqamahni ochish, Iqamahdan chiqish); elsewhere separated by a space (Iqamah ni). Suffix style is inconsistent on purpose where the apostrophe-less Latin brand reads better; reviewer may prefer one style.
- **Plurals:** Uzbek needs only one/other; leaves are identical ("%arg daqiqa"). The sign is preserved in signed counts.
- **Times with prepositions:** "at %@" is rendered without a case suffix on the time (", soat %@", " · %@", "vaqti: %@") because a suffix on a formatted number is unreliable.
- **Apple terms:** no uz.lproj exists on this Mac (only CoreEmoji). "System Settings", "General", "Login Items", "Privacy & Security", "Location Services", "Dynamic Island", "Watch" are kept in English inside Uzbek sentences. "Live Activity" is rendered descriptively (Jonli faollik).
- **Compass letters:** Sh (shimol), J (janub), Shq (sharq), Gʻ (gʻarb); intercardinals ShShq, ShGʻ, JShq, JGʻ. Sh and Shq both start with "Sh"; the intercardinals are 3 to 4 characters (limit 2-3 in the comment).

## Uncertain items

| id / key | English | choice | alternatives / why unsure |
|---|---|---|---|
| duha / prayer.duha | Duha | Chosht | Zuho / Duho. Chosht is the traditional Uzbek name, but the app also uses "Duha" for the sunnah window; check lay-user familiarity |
| isha | Isha | Xufton | Isha also understood; Xufton is the Uzbek traditional name |
| sunrise | Sunrise | Quyosh chiqishi | Long for narrow rows/widgets (15 chars); shorter "Quyosh" possible |
| tasua | Tasu'a | Tosuʼo | Spelling not verified in Uzbek sources |
| mabath | Mab'ath an-Nabi | Mabʼas an-Nabiy | No established Uzbek name found; 27 Rajab is popularly "Meʼroj kechasi" in Uzbekistan, which is a different commemoration (Isra and Miʼraj). Fiqh/owner check |
| ayyam-al-beed | Ayyam al-Beed | Ayyomi bayz | Alternate spellings (Ayyom al-bayz) |
| laylat-al-baraah | Laylat al-Bara'ah | Baroʼat kechasi | Established in Uzbek usage; confirm |
| asr-standard / asr.method.standard | Standard (Shafi'i/Maliki/Hanbali) | Standart (Shofeʼiy/Molikiy/Hanbaliy) | "Standart" is a Russian-style loan; "Oddiy" or "Jumhur" alternatives |
| calc-umm-al-qura | Umm Al-Qura | Umm al-Qura | Uzbek may write "Ummul Qura" |
| calc-egypt | Egyptian General Authority of Survey | Misr geodeziya bosh boshqarmasi | Descriptive translation of the authority's name |
| calc-isna / mwl | | Shimoliy Amerika islom jamiyati / Butunjahon musulmonlar ligasi | Descriptive; short labels keep acronyms ISNA/MWL |
| calc-jafari | Ja'fari (Shia outside Iran) | Jaʼfariy (Eron tashqarisidagi shialar) | "shia" as noun "shialar" |
| Civil (Hijri calendar) | Civil | Fuqarolik | Term for the civil calendar variant; unsure |
| Tabular | Tabular | Jadvalli | Same |
| live-activity | Live Activity | Jonli faollik | Apple's own Uzbek wording unknown |
| Fasting is forbidden today | | Bugun roʻza tutish harom | Fiqh register; "harom" is used in Uzbek; owner check |
| Friday/Saturday alone | discouraged | makruh | Fiqh term; owner check |
| notification.prayerTime.body | It is time for %@ | %@ vaqti kirdi | Reads naturally for prayers; for Sunrise ("Quyosh chiqishi vaqti kirdi") it is slightly odd |
| moon.phase.*Gibbous | Waxing/Waning Gibbous | Oʻsayotgan / Kamayayotgan oʻrkachsimon oy | Astronomical term unsure |
| popover.moon.firstQuarter / lastQuarter | 1st Qtr / 3rd Qtr | 1-chor. / 3-chor. | Abbreviation, very short |
| qiblah.panel.bearing / from / to | Bearing / From / To | Azimut / Qayerdan / Qayerga | Panel labels |
| complication.countdown.hoursMinutes | %1$lldh %2$lldm | %1$lld s %2$lld daq | Abbreviations; "s" for soat, "daq" for daqiqa; may be too long on a watch face |
| %@: %@%lldm (watch stepper) | Fajr: +2m | Bomdod: +2 daq | Same |
| 29th / 30th | 29th | 29-kech | "29th Evening" = 29-kechqurun; Uzbek ordinal suffix handled with hyphen |
| hilal.share.text | ... of globe easily visible | dunyoning %2$@ qismida hilol oson koʻrinadi | Sentence assembled from a percentage; fluent check needed |
| Adj / Calc'd | abbreviations | Tuz. / Hisob. | Very short column headers |
| Mute / Unmute | | Oʻchirish / Yoqish | Short; refers to adhan sound |
| Appearance vs Display | | Tashqi koʻrinish / Displey | "Koʻrinish" avoided to keep them distinct |
| Hijri day offset | offset | siljishi | Technical term |
| Shia tradition: commemoration day | | Shia anʼanasi: xotira kuni | Neutral wording |
| Crescent visibility paragraph | S-shaped band | S-simon polosa | Astronomy explanation; technical terms (ekliptika, kenglik) |
| Her Majesty's Nautical Almanac Office | | Qirollik dengiz almanaxi idorasi (HMNAO) | Descriptive |
| error.* strings | | | Technical; plain wording, quotes kept as ASCII |
| Step %lld of %lld | | Qadam %1$lld / %2$lld | Positional reordering |
| "from %@" | from | "%@ dan" | Suffix after a city name; vowel harmony not an issue for "dan" |
