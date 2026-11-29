# Spanish (es) translation notes

Region/script: Latin American neutral Spanish (es-419 register), Latin script. Second person: informal tuteo
("toca", "elige") consistent with Apple's Latin American UI; no voseo, no vosotros. Sentence case. Ordinals "29.º".
Gates run on a scratch copy of the repo (`apply` + `check_catalogs.py --lang es --require-glossary`): exit 0.
Plurals: es needs one / many / other (many = multiples of 1,000,000, so "%arg de minutos"); `prayerRow.a11y.adjusted`
gives all three identical forms ("ajustado %lld min").

| Id / key | English | Choice | Alternatives / doubt |
|---|---|---|---|
| prayer names | Maghrib | Magrib (brief) | Maghrib. Short arc label `banner.arc.maghribShort` is "Magrib" (6 chars, comment asks ~5) |
| sunrise | Sunrise | Salida del sol | Amanecer (means dawn in general) |
| qibla | Qibla/Qiblah | Qibla | Quibla, alquibla (RAE) |
| adhan | Adhan/Adhaan | adhan, invariable plural, masculine | adhán, azán (RAE) |
| suhoor | Suhoor | Suhur | Sahur, Suhoor |
| hilal / crescent | Hilal, crescent | hilal (kept), creciente | Hilal Watch = "Observación del hilal" (meaning translated, term kept) |
| moon phases | Waxing/Waning Crescent | "Luna creciente" / "Creciente menguante" | asymmetric because the glossary gate requires the word "creciente" in both; Spanish usually says "Luna menguante" for the waning crescent. Native check advised |
| moon-sighting | Moon Sighting… | Avistamiento lunar… | Observación de la luna |
| hijri | Hijri | hiyri | hijri, hégira |
| Hijri months | Rajab, Sha'ban, Dhul-Hijjah | Rayab, Shabán, Dhu al-Hiyya | Rajab, Shaban, Dhul-Hijjah. Spanish forms are from memory (es.wikipedia); unsure, native check advised |
| arafah | Day of Arafah | Día de Arafat | Arafah |
| ashura / tasua | Ashura, Tasu'a | Áshura, Tasu'a | no established Spanish form for Tasu'a |
| laylat al-baraah, mab'ath | | kept transliterated | "Noche de Bara'a", "Misión del Profeta" |
| eid forms | Eid al-Fitr/Adha | kept transliterated (cognates file) | Fiesta del Fin del Ayuno / del Sacrificio |
| calc-mwl | Muslim World League | Liga Mundial Musulmana, short "MWL" | LMM |
| calc-egypt | Egyptian General Authority of Survey | Autoridad General de Topografía de Egipto; short "Egipto" | |
| calc-jafari | Ja'fari | kept "Ja'fari" | Yafarí (rare) |
| schools | Hanafi, Shafi'i, Maliki, Hanbali | hanafí, shafií, malikí, hanbalí (lower-case adjectives, "Hanafí" alone as a label) | |
| shia / sunni | Shia, Sunni | chií, suní | chiita, sunita |
| live-activity | Live Activity | Actividad en vivo (Apple es-419) | es-ES: "en directo" |
| System Settings path | System Settings → General → Login Items | "Configuración del Sistema → General → Ítems de inicio" | es-419 macOS wording not verified on this Mac; es-ES uses "Ajustes del Sistema" / "Elementos de inicio" |
| Privacy path | Privacy & Security > Location Services | "Privacidad y seguridad > Servicios de localización" | verify against es-419 iOS/macOS |
| Dynamic Island, iPhone, Mac, Apple Watch, GPS | | kept Latin | Apple keeps these names |
| "a las" omitted | "at %@" with a time | Written as "%1$@: %2$@", "Salida del sol: %@", "hasta %1$@ (%2$@)" | "a las" would be wrong for 1:xx ("a la 1") |
| compass | NW, SW, W | NO, SO, O | Spanish uses O (oeste) |
| `watch/complication` units | "m" | "min" | "m" would also be understood; "min" avoids identical-to-English |
| `Iftar at` | | "Iftar:" | label before a time |
| `Hijri day offset` | | "Desfase del día hiyri: %1$@%2$lld" | |
| `popover.moon.*` | 1st Qtr / 3rd Qtr | "C. creciente" / "C. menguante" | Spanish names quarters by growth, not number |
| `qiblah.panel.makkah` | Makkah al-Mukarramah | "La Meca la Honrada" | "La Meca la Noble" |
| `qiblah.panel.to` | To | "Hacia" | "Hasta" |
| `Sunni Sunnah fast` | | "Ayuno de la Sunna (suní)" | |
| `Day-before time` | | "Hora del aviso previo" | |
| `Prayer haptics` | | "Vibración de oración" | |
| `adhaan.name.tone_hero` | Hero | "Héroe" | Apple's alert tone name; check Apple's es-419 name |
| `Beta`, `OK` | | kept (allowlist / cognates) | |
| `Atardecer` for "Evening" | Hilal Watch picker | "Atardecer del 29" | "Tarde/Noche del 29" |
| `Sunnah` (watch title) | | "Sunna" | |
