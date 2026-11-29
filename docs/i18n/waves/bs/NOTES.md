# Bosnian (bs) translation notes

Region/script/variety: Bosnian as used in Bosnia and Herzegovina, Latin script, ijekavian (vrijeme, mjesec, lijevo/ulijevo). Bosnian-specific lexicon chosen over Croatian/Serbian where they differ (sačuvaj, otkaži, uslovi, tačno, sedmični, obavijest, sistemski, prijevod, mapa, kriterij). Religious vocabulary is Bosniak-Muslim usage (IZ u BiH): namaz, ezan, sabah, podne, ikindija, akšam, jacija, sehur, iftar, ramazan, bajram, kibla, hidžretski, sunnet, Mekka, Kaba, mezheb.

Register: buttons and short labels use the 2nd-person singular imperative (Sačuvaj, Otkaži, Nastavi), sentences use the polite 2nd-person plural (Dodirnite, Odaberite, vaša). Plain nominative structures ("Ezan: %@", "%@: smanji za 1 minutu") are used wherever a prayer-name placeholder would otherwise need a case ending (prayer names are inserted unchanged: Ikindija, Podne, Akšam ...). Plurals: bs one/few/other (1, 21 -> "minuta"; 2-4 -> "minute"; 5+ -> "minuta"); every signed count keeps the number. Literal digits stay ASCII ("29.", "25 km", "2°×2°"). Compass: S J I Z (SI SZ JI JZ). Uppercase-literal English keys (CLOSE, STOP, NEXT, TIME FOR PRAYER) are kept uppercase (ZATVORI, ZAUSTAVI, SLJEDEĆI, VRIJEME ZA NAMAZ); keys the app uppercases itself are given in normal case. System paths (System Settings -> General -> Login Items, Privacy & Security -> Location Services), Dynamic Island, iPhone, Mac stay English: Apple ships no Bosnian macOS/iOS (only Croatian, a different language), so no official Bosnian names exist to match. `cognates/bs.json` is empty (nothing identical to English needed beyond the shared allowlist).

All entries are low-resource and unreviewed by a native speaker; every doubt below should be checked.

| Id / key | English | Choice | Alternatives / why unsure |
|---|---|---|---|
| glossary `crescent` | crescent | srp (mjesečev srp) | polumjesec (ambiguous with half moon), mlađak. Used in Hilal texts, Waxing/Waning Crescent, Crescent Width. |
| glossary `moon-sighting`, key `Hilal Watch` | Moon Sighting / Hilal Watch | osmatranje mjeseca / Osmatranje hilala | opažanje/viđenje mlađaka; "Watch" could be "praćenje". |
| glossary `qibla` | Qibla | kibla | Standard Bosnian; one form throughout. |
| glossary `tahajjud` | Tahajjud | Teheddžud | Other spellings: Tehedžud. |
| glossary `duha`, `sunnah.duha.subtitle` | Duha / Morning Prayer | Duha; subtitle "Pretpodnevni (kušluk) namaz" | kušluk-namaz is the common Bosniak name; included so users recognise it. |
| glossary `sunnah` | Sunnah | sunnet | sunna/sunnah; "Sunnah Times" -> "Vremena sunneta". |
| glossary `ayyam-al-beed` | Ayyam al-Beed | Bijeli dani | "Ejjam-i bijd" (traditional). |
| glossary `tasua` | Tasu'a | Tasua | No established Bosnian convention known. Shia-specific; transliteration only. |
| glossary `mabath`, key `Annual: 27 Rajab ...` | Mab'ath an-Nabi | "Mab'as (početak poslanstva)" | Explanatory gloss added; term spelling unsure (Mebas?). |
| glossary `laylat-al-baraah` | Laylat al-Bara'ah | Lejletul-berat | "Berat", "Lejletu-l-berat". |
| glossary `arafah` | Arafah | Arefat ("Dan Arefata") | |
| glossary `tashriq` | Tashriq | tešrik | Dates written "11. Zu-l-hidždže (tešrik)". |
| months | Muharram, Rajab, Sha'ban, Shawwal, Dhul-Hijjah | Muharrem, Redžeb, Ša'ban, Ševval, Zu-l-hidždže | Capitalised in dates (could be lowercase); other accepted spellings in glossary alt. |
| glossary `eid-al-fitr`, `eid-al-adha` | Eid al-Fitr / al-Adha | Ramazanski bajram / Kurban-bajram | |
| glossary `calc-jafari` | Ja'fari (Shia outside Iran) | Džaferijski (šiiti izvan Irana) | Spelling of the school adjective unsure. |
| glossary `calc-egypt` | Egyptian General Authority of Survey / Egyptian | Egipatska opća geodetska uprava / "Egipat" | Short form is the bare country name (the adjective alone reads oddly as a label). |
| glossary `calc-mwl`, `calc-isna` | MWL, ISNA | Muslimanska svjetska liga, Islamsko društvo Sjeverne Amerike | Acronyms kept for the short names. |
| glossary `asr-standard` | Standard | Standardni | Watch label bare "Standardni". |
| glossary `live-activity`, keys `Live Activity (Dynamic Island)`, `Shows prayer countdown ...` | Live Activity | "Aktivnost uživo" | No Apple Bosnian name exists; Dynamic Island kept English. |
| `Approve in Login Items`, `settings.launchAtLogin.*`, `error.*locationServices*` | System Settings paths | kept English inside Bosnian sentences | No Bosnian macOS; user sees English/other OS UI. |
| `29th` / `29th Evening` | | "29." / "29. večer" | Alternative "29. veče". |
| `Fasting is forbidden today` | | Danas je post zabranjen | Faithful ("zabranjen"). |
| `Friday alone is discouraged...` / Saturday | | "Post samo petkom se ne preporučuje" | Neutral; the fiqh term (mekruh) not used so no ruling is added. |
| `Shia tradition: commemoration day` | | Šiitska tradicija: dan sjećanja | Check respect/accuracy. |
| `Sunni Sunnah fast` | | Sunnetski post kod sunita | |
| `moon.phase.*` | gibbous phases | "Rastući mjesec" / "Opadajući mjesec" | No everyday Bosnian word for gibbous; descriptive. New Moon = "Mlađak"; first/last quarter = "Prva/Posljednja četvrt". |
| `popover.moon.*` | very short | "1. četv.", "3. četv.", Pun, Mlađak, Opada, Raste | Short forms, check fit. |
| `Adj`, `Calc'd`, `Final` | table headers | Kor., Izrač., Konačno | "Korekcija" used for adjustment throughout. |
| `Appearance` | | Izgled | |
| `appearance.system` | System | Sistemski | |
| `hilal.share.text` | "of globe easily visible" | "%2$@ globusa lako vidljivo" | Sentence is telegraphic as in English. |
| `hilal.criterion.odeh` / `yallop` / `hmnao` | | kept Latin | Proper names (allowlisted). |
| `It looks like you're in %@ ...`, `You appear to be ...`, `moveAlert.currentLocationFallback` | | "na lokaciji: %1$@, oko %2$@ od sačuvanog grada (%3$@)"; fallback "vaša trenutna lokacija" | Restructured so no case ending is needed for the inserted place name. |
| `notification.prayerTime.body/watchTitle` | It is time for %@ | "Nastupilo je vrijeme: %@" / "Vrijeme: %@" | Avoids case endings of prayer names. |
| `until %@ at %@` | | "do namaza: %1$@ u %2$@" | |
| `from %@` | | "polazište: %@" | |
| `qiblah.panel.makkah` | Makkah al-Mukarramah | Mekka Mukerrema | |
| `complication.countdown.*`, `%@: %@%lldm` | h / m | "h", "min" | Bosnian minute abbreviation is "min". |
| `Iqamah` brand | | Latin | Religious word in Bosnian would be "ikamet"; not used. |
| `Implemented by` | | Razvoj | Neutral (avoids gendered "Razvio/Razvila"). |
| `Hi-res (3072 × 2304)` | | Visoka rezolucija | |
| `adhaan.name.tone_*` | tone names | Blagi povjetarac, Stakleno zvonce, Heroj, Tihi ping, Lagano zvonce | |
| `prayerRow.a11y.adjusted` | adjusted %lld min | plural variations "korekcija: %lld minuta/minute/minuta" | English plain, bs needs 3 forms. |
