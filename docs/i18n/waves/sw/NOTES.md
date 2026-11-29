# Swahili (sw) translation notes

Translator: Claude. No native review has happened; every leaf is `needs_review`. Standard Kiswahili (Tanzania/Kenya),
Latin script, using the East African coastal Muslim vocabulary. Second person singular, polite imperative (Gusa, Chagua,
Tafadhali ...), sentence case. 431 entries; plural groups (one/other) for the 4 plural keys; both forms read
"dakika %arg" because Swahili nouns do not inflect after a numeral. Count-neutral abbreviations: dk (dakika), sa (saa);
signed count a11y string `prayerRow.a11y.adjusted` keeps %lld ("imerekebishwa %lld dk").

## Decisions that apply everywhere

- **Prayer names:** Alfajiri, Adhuhuri, Alasiri, Magharibi, Isha (coastal convention); Sunrise = Macheo; Tahajjud = Tahajudi;
  Duha = Dhuha. Short widget column header uses the variant Zuhuri; short banner arc label uses "Maghr".
- **Religious terms:** Adhana, Kibla, Daku (pre-dawn meal; alt Suhuri), Futari, Ramadhani, Hilali, Sunna, Makka, Idi,
  Swala (prayer, in running text). Months: Rajabu, Shaabani, Shawwali, Dhul-Hijja, Muharram.
- **Brand:** "Iqamah" stays Latin in every sentence (LTR language, no bidi handling).
- **Apple/system terms:** Apple ships no Swahili iOS/macOS/watchOS, so there are no official strings to copy. The System
  Settings path (System Settings → General → Login Items; Privacy & Security > Location Services; Watch Settings) and
  "Dynamic Island" are kept in English because that is what the user will actually see on screen. "Live Activity" is
  translated descriptively (Shughuli ya Moja kwa Moja).
- **Compass letters:** K (Kaskazini), Ku (Kusini), M (Mashariki), Mg (Magharibi); NE KM, NW KMg, SE KuM, SW KuMg. The
  letters are not standardised in Swahili (K is ambiguous between N and S without the second letter); Latin N/S/E/W is a
  possible alternative and is allowed by the gate.
- **Digits:** literal digits stay ASCII (29, 30, 25 km, 737, 3072 × 2304). "29th" / "30th" became the bare numbers
  (the label above says Jioni), as the Arabic pilot did.
- **Arrows** unchanged (LTR).

## Uncertain items

| key | English | chosen | alternatives / why |
|---|---|---|---|
| glossary `eid-al-adha`, `fasting.prohibited.eidAlAdha` | Eid al-Adha | Idi ya Adha | Coastal/Tanzanian usage is often "Idd el Hajj" / "Idi ya Hijja" (alt in glossary). |
| glossary `laylat-al-baraah`, annual 15 Sha'ban toggle | Laylat al-Bara'ah | Nisfu Shaaban | East African name of the night; the toggle reads "15 Shaabani — Nisfu Shaaban" (redundant but mirrors the English pattern). |
| `Annual: 27 Rajab — Mab'ath an-Nabi`, glossary `mabath` | Mab'ath an-Nabi | kept transliterated | No established Swahili name found. |
| `Hilal Watch` family, glossary `hilal`, `moon-sighting` | Hilal Watch / Moon Sighting… | Uangalizi wa Hilali / Uangalizi wa Mwezi… | "Mwandamo wa Mwezi" is the everyday East African phrase for moon sighting (kept as alt). The two titles are deliberately parallel. |
| `moon.phase.waxingGibbous`, `waningGibbous` | Waxing/Waning Gibbous | Mwezi Unaokua / Unaopungua Kupita Nusu | No common single Swahili word for "gibbous". |
| `Optical aid`, `Optical aid needed`, `hilal.visibility.C` | optical aid (binoculars/telescope) | Kifaa cha kuona (cha kuona = viewing device) | Alternative: Darubini (telescope/binoculars). |
| `calc.method.mwl.name`, glossary `calc-mwl` | Muslim World League | Rabita ya Ulimwengu wa Kiislamu | Alternative Ligi ya Dunia ya Kiislamu; Rabita is the Arabic name used in Swahili media. |
| `calc.method.egypt.*` | Egyptian General Authority of Survey / Egyptian | Mamlaka Kuu ya Upimaji ya Misri / Misri | Official body name rendered descriptively. |
| `asr.method.standard`, watch `Standard` | Standard | Kawaida | Literal "standard/usual"; alternative "Jumhuri" (majority) as in the Arabic pilot. |
| `Friday alone is discouraged...`, `Saturday alone is discouraged...` | discouraged (makruh) | Haipendezi kufunga ... peke yake | Plain wording; fiqh term would be "makuruhu". Please confirm the strength is right. |
| `Fasting is forbidden today` | forbidden | Kufunga ni haramu leo | "haramu" chosen as the fiqh register word. |
| `Shia tradition: commemoration day` | | Desturi ya Washia: siku ya kumbukumbu | Literal; reviewer should check respect and accuracy for Tasu'a. |
| `Sunni Sunnah fast` | | Funga ya Sunna kwa Masunni | Uses glossary Sunna + Masunni. |
| `Prayer`, `Mute this prayer`, etc. | prayer | swala | "sala" is also used; swala is the Tanzanian/coastal form. |
| `Mute` / `Unmute` family | Mute | Nyamazisha / Rudisha sauti | "Zima sauti" is the alternative for mute. |
| `Calc'd`, `Adj`, `Calc'd → adj → Final` | very short column headers | Hesabu, Rek., Hesabu → rek. → Mwisho | "Rek." is an abbreviation of rekebisho; check it is recognisable. |
| `Calculation` family | calculation | Kuhesabu / Njia ya Kuhesabu | "Ukokotoaji" (more technical) was the alternative. |
| `e.g. 1:30 PM` | | k.m. 1:30 PM | "k.m." = kwa mfano. Swahili clock names hours differently (hour 7 = saa moja); the app shows system-formatted times, so only the example is given in 12-hour English style. |
| `Live Activity (Dynamic Island)` and tooltip | | Shughuli ya Moja kwa Moja (Dynamic Island) | No Apple Swahili name; descriptive. |
| `Her Majesty's Nautical Almanac Office...` | | Ofisi ya Almanaki ya Urambazaji ya Ukuu Wake Malkia | Descriptive; abbreviation HMNAO elsewhere is kept. |
| `Iqamah is free and open source...` | food bank | benki ya chakula | Calque; "Banki ya chakula" is understood but not universal in East Africa. |
| `hilal.sighting.arcl/arcv`, Yallop/Odeh descriptions | arc of light / arc of vision | Pembe ya Mwanga / Pembe ya Kuona | "arcminutes" rendered "dakika-tao". Technical terms kept with the symbols ARCL/ARCV. |
| `watch.locationSetup.enableInSettings` | Enable location in Watch Settings | Washa huduma za eneo katika Settings za Watch | "Settings" left English because watchOS has no Swahili. |
| `Mute`/`NEXT` etc. uppercase labels | | IJAYO, FUNGA, SIMAMISHA, NI WAKATI WA SWALA | Plain uppercase words. |
| `complication.countdown.*` | 2h 14m | 2sa 14dk / 32dk | Count-neutral abbreviations; unsure they are recognised on a watch face. |
| `settings.language.restartAlert.title` | Restart to apply | Anza upya ili ibadilike | Idiomatic but loose. |
