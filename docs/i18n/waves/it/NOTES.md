# Italian (it) translation notes

Translator: Claude (Sonnet 5.5). No native review. Input for the independent reviewer and a future native speaker.
Script/region: Latin, standard Italian (Italy). Typographic apostrophe U+2019 is used in all values (Apple's Italian UI does the same). Register: informal-neutral ("tu"), imperative for actions ("Tocca per cambiare"), infinitive-like short labels.

## Decisions that apply everywhere

- Prayer names transliterated (Fajr, Dhuhr, Asr, Maghrib, Isha, Tahajjud, Duha); Suhur, Iftar, Ramadan, Qibla, adhan (lowercase, masculine, invariable), Sunna, Kaaba.
- Plurals: `one` / `many` / `other`. `many` (CLDR: multiples of 1 000 000) uses "di": "%arg di minuti", "%arg di giorni". Signed counts keep `%arg` in every form.
- Clock times: "at <time>" is rendered "ore <time>" ("Asr ore 15:42") because "alle" is wrong for 1 o'clock ("all'1"); alternative: "alle".
- Minutes: "min" (count-neutral); hours "h". The English "m" is not used because Italian "m" reads as metres.
- Apple terms taken from this Mac's Italian resources: Impostazioni di Sistema, Generali, Elementi login, Privacy e sicurezza, Localizzazione, "Apri al login" (Launch at Login). iOS "Attività in tempo reale" (Live Activities) and "schermata di blocco" are from memory, not verified on disk; Dynamic Island kept in English.
- Uppercase-styled strings: CLOSE -> CHIUDI, STOP -> FERMA (avoids "STOP" equal to English), NEXT -> PROSSIMA, TIME FOR PRAYER -> ORA DELLA PREGHIERA.
- Compass: N S E O, NE NO SE SO (O = Ovest; W/NW/SW differ from English, others identical and allowed by the shared compass.* key exemption).
- Ordinals: 29th -> 29º (ASCII digits kept, masculine ordinal sign).

## Uncertain items

| id / key | English | Choice | Alternatives / why unsure |
|---|---|---|---|
| sunrise / `prayer.sunrise` | Sunrise | Sorgere del sole | "Alba" (Apple's weather word) rejected: Italian Muslims call Fajr "alba", so it would clash. "Shuruq" is the transliterated alternative. Long for the watch/widget. |
| `notification.prayerTime.body`, `watchTitle` | It is time for %@ / Time for %@ | È ora: %@ | "È ora di %@" is more natural but reads badly when %@ is "Sorgere del sole". |
| `It looks like you're in %@, ...` and watch variant | It looks like you're in %@ | Posizione rilevata: %1$@, a circa ... | The placeholder can be a place name or the fallback phrase `moveAlert.currentLocationFallback` ("una nuova località"); a preposition ("a/in") before it would be wrong for one of them, so a colon form is used. |
| crescent | crescent | falce | "luna crescente" means the waxing moon in Italian; "mezzaluna" is a possible alt for Hilal context. Moon phases follow Apple/Italian usage (Falce crescente, Gibbosa calante). |
| hilal / `Hilal Watch` | Hilal Watch | Osservazione dell'Hilal | "Hilal" kept as a loanword (masculine); "Avvistamento" is used for "Moon Sighting" and "Local Sighting". Alternative: "Controllo dell'Hilal". |
| arafah | Arafah | Arafat | Italian sources use both "Arafat" and "Arafa"; both are accepted alts. |
| eid | Eid | Eid | Italian Muslim organisations also write "Id al-Fitr / Id al-Adha". |
| suhoor | Suhoor | Suhur | Also written Suhoor/Sahur. |
| hijri | Hijri | hijri (lowercase adjective) | "Hijri Calendar" -> "Calendario hijri"; some write "Hijri" capitalised or "egiriano". |
| asr-standard | Standard (Shafi'i/Maliki/Hanbali) | Standard (shafi'ita/malikita/hanbalita) | Italian schools adjectives -ita; "Standard" as in Apple's Italian UI. |
| asr-hanafi / `Hanafi` | Hanafi | Hanafita | The short label is the adjective rather than the Arabic name (alt `Hanafi`). |
| calc-egypt | Egyptian General Authority of Survey | Autorità generale egiziana di rilevamento | Official Italian name not known; descriptive rendering. Short label "Egiziano". |
| calc-mwl | Muslim World League | Lega musulmana mondiale | Established Italian name; "Lega Musulmana Mondiale" is also seen. |
| calc-isna | ISNA | Società islamica del Nord America | Translated; acronym kept in short label. |
| `calc.method.jafari.name` | Ja'fari (Shia outside Iran) | Ja'fari (sciiti fuori dall'Iran) | "scuola giafarita" exists but is rare. |
| `calc.recommendedFor` | Recommended for %@ | Consigliato per: %@ | Colon avoids an article problem with country names (per il Canada / per gli Stati Uniti). |
| `Annual: Ashura (9+10 Muharram)` etc. | | Annuale: ... | "Annual" = "Annuale" (every year); "Monthly" = "Mensile". |
| `Friday alone is discouraged...` | | Digiunare solo di venerdì è sconsigliato. Valuta di aggiungere il giovedì o il sabato. | Faithful rendering of the makruh ruling ("sconsigliato"); owner to check fiqh wording. |
| `Sunni Sunnah fast` | | Digiuno di Sunna nella tradizione sunnita | Both "sunnita" and "Sunna" are required by the glossary gate. |
| laylat-al-baraah, mabath | | transliterated | No established Italian name. |
| `Optical aid` / `Optical aid needed` / `hilal.visibility.C` | | Strumento ottico / Serve uno strumento ottico / Potrebbe servire uno strumento ottico | "Ausilio ottico" is the more technical alternative. |
| `Alert tone`, tone names | | Suono di avviso; Brezza leggera, Campanella di vetro, Ping delicato, Rintocco leggero; Hero unchanged | Apple keeps "Hero" in Italian; others follow the English meaning. |
| `System` (appearance) | System | Sistema | Apple Italian uses "Automatico" for follow-system; kept "Sistema" to match the English label. |
| `Display` / `Display Size` | | Visualizzazione / Dimensione di visualizzazione | "Schermo" is the alternative. |
| `qiblah.panel.bearing` | Bearing | Orientamento | "Azimut" is exact but technical; "Direzione" would clash with the Qibla direction label. |
| `Calibrated` | Calibrated | Calibrata | Refers to the Qibla (feminine); could be "Calibrato" if it refers to the compass. |
| `Step %lld of %lld` | | Passaggio %1$lld di %2$lld | "Passo" is the alternative. |
| `qibla.visionOS.worldTrackingUnsupported` | World tracking | Il tracciamento del mondo | Apple's Italian ARKit term not verified. |
| `Hilal` arc/criterion descriptions | | translated faithfully | `Uses arc of light ARCL and ARCV` kept as in the source although ARCV is the arc of vision. Odeh/Yallop/HMNAO/ICOP symbols unchanged. |
| `%@ at %@`, `until %@ at %@` | | "ore", "fino a" | "fino a Asr" (not "ad Asr") because the placeholder can't elide. |
