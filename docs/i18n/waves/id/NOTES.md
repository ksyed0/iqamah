# Indonesian (id) translation notes

Language: Bahasa Indonesia (Indonesia), Latin script, LTR. Register: polite neutral, "Anda", imperative without "silakan" in UI labels (used in error recovery sentences). Prayer names follow the Kemenag/KBBI convention (Subuh, Zuhur, Asar, Magrib, Isya); salat (not shalat/sholat). Hijri months use KBBI spellings (Muharam, Syakban, Syawal, Zulhijah); Syaban/Dzulhijjah are listed as glossary alts.

Verification: `apply_translations.py id --check --require-complete` passes. The controller's gates were simulated on a scratch copy of the catalogs (`check_catalogs.py --lang id --require-glossary` exit 0, `ar` still green). Every leaf is `needs_review`.

## Decisions that apply everywhere

- No plural forms (only `other`): the four plural/substitution keys carry `other` only (`menit`, `berusia %arg hari`).
- Count-neutral unit "menit" is spelled out where room allows; watch/complication use `mnt` and `j` (jam), e.g. `2j 14mnt`.
- "Hilal Watch" is rendered **Pantau Hilal** everywhere; the menu item "Moon Sighting…" is **Rukyat Hilal…** (the established Indonesian term).
- Uppercase-styled sources (CLOSE, STOP, NEXT, TIME FOR PRAYER) stay uppercase Latin words: TUTUP, HENTIKAN, BERIKUTNYA, WAKTU SALAT.
- Compass: U S T B, TL BL TG BD (utara, selatan, timur, barat, timur laut, barat laut, tenggara, barat daya). `compass.S` equals English and is exempt through the shared allowlist.
- Apple terms taken from this Mac's Indonesian resources: Item Masuk (Login Items), Umum (General), Privasi & Keamanan, Pengaturan Sistem. "Layanan Lokasi" (Location Services) is Apple's standard Indonesian term but was not found on disk.
- Digits: literal digits kept ASCII (24, 25, 29, 30, 3072 x 2304).

## Uncertain items

| id / key | English | Choice | Alternatives / why unsure |
|---|---|---|---|
| glossary `live-activity`, key `Live Activity (Dynamic Island)` | Live Activity | kept English "Live Activity (Dynamic Island)" | Apple's Indonesian name (likely "Aktivitas Langsung") could not be found on this Mac or the simulator runtime; cognates/id.json allowlists Live/Activity/Dynamic/Island. Switch if verified. |
| glossary `mabath`, key `Annual: 27 Rajab — Mab'ath an-Nabi` | Mab'ath an-Nabi | Mab'ats an-Nabi | No settled Indonesian name for this Shia observance (Sunni Indonesians mark 27 Rajab as Isra Mikraj, a different event, deliberately not used). Alternatives: Mab'ath, Bi'tsah. |
| glossary `laylat-al-baraah`, key `Annual: 15 Sha'ban …` | Laylat al-Bara'ah | Malam Nisfu Syakban | Lailatul Baraah is the alternative (in alt). Nisfu Syakban is the usual Indonesian name. |
| glossary `iftar` | Iftar | Berbuka (alts Buka puasa, Iftar) | "Iftar" itself is widely understood in Indonesia; "berbuka" is the everyday verb form. Labels: `fasting.label.iftar` = Berbuka. |
| glossary `eid` | Eid | Id (stem of Idulfitri / Iduladha) | Bare "Id" is a very short substring, so the gate is weak for this term; the real checks are the two Eid terms. |
| glossary `makkah` | Makkah | Makkah | KBBI has Mekah; Kemenag and the English UI use Makkah. |
| `asr.method.standard`, watch `Standard` | Standard (Shafi'i/Maliki/Hanbali) | Standar (Syafi'i/Maliki/Hambali) | "Standar" is a plain translation; Indonesian apps often label it "Syafi'i". |
| `Fasting is forbidden today` | forbidden | Hari ini diharamkan berpuasa | "dilarang" is the softer alternative; haram is the fiqh term. |
| `Friday alone is discouraged…`, `Saturday alone…` | discouraged | dimakruhkan | makruh (fiqh term) rather than the generic "tidak dianjurkan". |
| `Adhaan muted — tap to unmute` and the Unmute keys | unmute | Aktifkan suara | Apple's own Indonesian for unmute may be "Bunyikan" or "Nyalakan Suara"; not verified. Mute = Bisukan. |
| `Display` vs `Appearance` | Display / Appearance | Layar / Tampilan | "Display Size" is "Ukuran tampilan" (natural), so the section name differs from the size label. |
| `Adj`, `Calc'd`, `Calc'd → adj → Final` | column abbreviations | Peny., Hitung, Hitung → peny. → Akhir | "Peny." is an unusual abbreviation; keeps column narrow. |
| `Her Majesty's Nautical Almanac Office…`, `Uses arc of light…` | institution names | kept English proper names (HMNAO, Indian Astronomical Ephemeris) | Descriptive Indonesian names would be inventions. |
| `qiblah.panel.bearing` | Bearing | Azimut | Alternative: Arah. Azimut is the technical term. |
| `Launch at Login` | Launch at Login | Buka saat Masuk | Mirrors Apple's own Indonesian "Buka saat Masuk" (found in LoginItems). |
| `29th`, `30th` | segmented labels | Ke-29, Ke-30 | The header above says "Malam" (Evening), so "Ke-29" reads "29th". |
| `popover.moon.*` | 1st Qtr / 3rd Qtr / Waning / Waxing | Kuartal 1 / Kuartal 3 / Menyusut / Membesar | Short labels; "Kuartal" is the common astronomy term (alternatives: Perempat). |
| `moon.phase.waning/waxing Crescent/Gibbous` | Waning Crescent etc. | Bulan sabit akhir/awal, Bulan cembung akhir/awal | Alternative: sabit tua / sabit muda. |
| `adhaan.name.tone_hero` | Hero | Pahlawan | Tone name; alternative: keep "Hero". |
| `hilal.share.text` | … of globe easily visible | dari bumi mudah terlihat | Literal "of globe" → "dari bumi". |
| `Crescent visibility follows … ecliptic` | astronomy paragraph | khatulistiwa, ekliptika, lintang | Technical vocabulary; astronomer review recommended. |
