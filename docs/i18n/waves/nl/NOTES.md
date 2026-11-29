# Dutch (nl) translation notes

Translator: Claude. Every leaf is `needs_review`. `apply_translations.py nl --check --require-complete` passes (431 entries, 51 glossary terms). Catalog gates were not run (controller does); I emulated the glossary-term, placeholder and "equals English" checks locally and found no failures.

## Decisions that apply everywhere

- **Region/register:** neutral Netherlands/Belgium Dutch (nl). Informal "je/jouw" wherever a second person is needed ("Kies je locatie", "als je je hebt verplaatst"); most labels and VoiceOver hints use Apple's imperative/noun style ("Tik om te wijzigen", "Herstel aanpassingen"). No "u".
- **Prayer names:** Fajr, Dhuhr (Zuhr on the narrow widget column), Asr, Maghrib ("Magh." as the banner abbreviation), Isha; sunrise is the plain "Zonsopgang". Tahajjud and Duha kept Latin. Dutch transcriptions (Fadjr, Zoehr/Dohr, Ischa) exist in Dutch-Moroccan/Turkish usage but there is no single convention, so the international spelling was used.
- **Other terms:** adhan (lower case mid-sentence, plural "adhans"), Qibla (one spelling), Sunnah, suhoor, iftar, Ramadan, Hilal, Mekka, Kaaba, maansikkel, Hijri. Eid names carry the Dutch feast name: "Suikerfeest (Eid al-Fitr)", "Offerfeest (Eid al-Adha)". Hijri month names stay in the Arabic transliteration (Sha'ban, Rajab, Shawwal, Muharram, Dhul-Hijjah).
- **Feature names:** "Hilal Watch" = "Hilal-waarneming", "Moon Sighting" = "Maanwaarneming".
- **Plurals:** nl has `one`/`other`. Minutes "%arg minuut / %arg minuten", days "%arg dag oud / %arg dagen oud". Count-neutral "min" where the key is plural-exempt; hours "u" in the complication ("2u 14m").
- **Digits and typography:** literal digits stay ASCII; Dutch ordinals "29e"; en dash with spaces instead of em dash; "…" attached to the word ("Laden…") as Apple does; ‘…’ quotes in error messages. Compass: N, Z, O, W; NO, NW, ZO, ZW.
- **Apple terms:** "Open bij inloggen" (Launch at Login) and "Inlogonderdelen en extensies" (Login Items & Extensions) read from LoginItems.appex nl localisation on this Mac; "Algemeen", "Privacy en beveiliging", "Live activiteiten", "Toegangsscherm" (lock screen) also confirmed from system extensions. "Systeeminstellingen" and "Locatievoorzieningen" written from memory of Apple's Dutch UI, not verified on disk. Dynamic Island, iPhone, Mac, Apple Watch/Watch kept Latin.

## Uncertain items

| id / key | English | Chosen | Alternatives / why unsure |
|---|---|---|---|
| suhoor | Suhoor | suhoor | Dutch transcription "soehoer" and "sahoor" also used; international spelling chosen for recognisability. |
| adhan | Adhan/Adhaan | adhan | "adhaan", "azan", Turkish-Dutch "ezan" also used. |
| sunnah | Sunnah | Sunnah | Dutch transcription "soenna". |
| dhuhr | Dhuhr | Dhuhr | Zoehr/Dohr in Moroccan-Dutch usage; no verified Dutch convention. |
| fajr / isha | Fajr, Isha | Fajr, Isha | Fadjr/Ischa possible. |
| Eid names | Eid al-Fitr / Eid al-Adha | Suikerfeest (Eid al-Fitr), Offerfeest (Eid al-Adha) | Both Dutch names are common; the parentheses keep the Arabic name for glossary matching. "Suikerfeest" is sometimes seen as colloquial. |
| `Have you moved?` | | Ben je op een andere locatie? | "moved" = travelled/relocated; "Ben je verhuisd?" is too permanent. |
| `moveAlert.currentLocationFallback` | your current location | je huidige omgeving | Reads as "in je huidige omgeving, ongeveer X van Y"; no clean fallback for a free-standing place name. |
| `Friday alone is discouraged...`, `Saturday alone...` | discouraged (makruh) | "wordt afgeraden" | Fiqh term "makruh"/"onwenselijk"; neutral wording, owner to check doctrinal nuance. |
| `Fasting is forbidden today` | forbidden | "verboden" | "niet toegestaan" or "haram". |
| `Shia tradition: commemoration day` | | Sjiitische traditie: herdenkingsdag | Reviewer to confirm respect for Tasu'a; "sjiitisch" per Van Dale, "shia" also appears. |
| shia / sunni | | sjiitisch / soennitisch | Dutch Van Dale spelling; "sunni"/"shia" common in Muslim media. |
| laylat-al-baraah | Laylat al-Bara'ah | kept in Arabic transliteration | No Dutch convention known; "Nacht van de vergeving" is only descriptive. |
| ayyam-al-beed | Ayyam al-Beed | kept | "witte dagen" is the Dutch gloss. |
| tashriq | Tashriq | "(tashriq-dag)" | No Dutch convention. |
| `Hilal Watch` | Hilal Watch | Hilal-waarneming | "Hilalwacht", "Maansikkelwacht", "Hilal-uitkijk" possible. |
| `Moon Sighting…` | | Maanwaarneming… | "Maanzichting" (rare). |
| `hilal.sighting.arcv` / `arcl` | Arc of Vision / Arc of Light | Zichtbaarheidsboog / Lichtboog | Technical Dutch terms not verified against Dutch astronomy sources. |
| moon.phase.waning/waxingGibbous | Gibbous | Afnemende/Wassende bolle maan | Apple Dutch may say only "Afnemende/Wassende maan". |
| popover.moon.* | 1st/3rd Qtr | 1e kw. / 3e kw. (3rd Qtr = last quarter) | Very short; "L. kw." alternative. |
| `Hero` (tone) | Hero | Held | Apple's own Dutch alert-tone name not checked. |
| `appearance.system` | System | Automatisch | Apple's Dutch label for follow-system. |
| `Reset` | | Herstel | Apple Dutch also uses "Stel opnieuw in" / "Zet terug"; short label chosen. |
| `Unmute` | | Geluid aan | Apple Dutch wording for unmuting; "Dempen opheffen" alternative. |
| `Cancel` | | Annuleer | Apple Dutch imperative. |
| `Save` | | Bewaar | "Sla op" is the alternative (Apple Dutch uses "Bewaar"). |
| `Final`, `Calc'd`, `Adj`, `Calc'd → adj → Final` | column headers | Eind, Ber., Aanp. | Very short abbreviations. |
| `Optical aid` | short form | Hulpmiddel | Full text says "Optisch hulpmiddel nodig". |
| `Hijri day offset` | offset | Hijri-dagverschil | "Dagcorrectie". |
| `Hi-res` | | Hoge resolutie | |
| `Her Majesty's Nautical Almanac Office` | | Nautical Almanac Office van Hare Majesteit | Office name partly kept English. |
| `Implemented by` | | Ontwikkeld door | "Gemaakt door". |
| `Prayer haptics` | | Haptiek bij gebed | Apple Watch Dutch term for haptics not checked. |
| `Qibla compass` | | Qibla-kompas | "kompas" is the correct Dutch spelling (not "compass"). |
| `Mghrb` | | Magh. | Abbreviation invented to fit under the dot; verify with a native speaker. |
| `Live Activity` | | Live activiteit | macOS says "Live activiteiten"; iOS wording unverified. |
| `BETA` badge | Beta | Bèta | Apple Dutch uses "bèta". |
| Maghrib in widget/short | Zuhr | Zuhr | Identical to English; allowlisted shared word. |
