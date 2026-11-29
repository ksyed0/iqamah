# French (fr) translation notes

Translator: Claude. Every leaf is `needs_review`. Self-check: a scratch copy of the repo was merged with `apply_translations.py fr` and `check_catalogs.py --lang fr --require-glossary` exited 0 (no shared file was touched). 431 entries.

## Decisions that apply everywhere

- **Region/register:** neutral international French (France, Maghreb, West Africa); formal "vous" imperative/polite form ("Appuyez", "Choisissez"); infinitive for menu/toggle labels. No Canadian-only terms.
- **Prayer names:** Fajr, Dhuhr, Asr, Maghrib, Isha (transliteration, as French-speaking Muslims write them); sunrise is the plain phrase "Lever du soleil" (Chourouk kept as glossary alt).
- **Elision problem:** a prayer name is injected in `%@`, so "de/d'" before it would be wrong (d'Asr vs de Fajr). Strings are worded to avoid a preposition that elides: "Heure : %@", "C'est l'heure : %@", "Diminuer l'ajustement : %@", "ajustement : ...", "avant %@".
- **Plurals:** fr categories `one` (0 and 1), `many` (million-scale, takes "de"), `other`. Minutes: "%arg minute" / "%arg de minutes" / "%arg minutes"; days likewise. Signed counts keep the number in every form. Needed cognates `minute`, `minutes` (the plural forms equal English).
- **Typography:** non-breaking space (U+00A0) before ":" and narrow no-break space (U+202F) before "?" "!" ";" and inside "« »"; apostrophes are typographic (U+2019) between letters. Literal digits stay ASCII (25 km, 29, 737). "Display size %lld percent" is written "pour cent" (no %% needed).
- **Apple terms** read from this Mac (LoginItems/GeneralSettings/SecurityPrivacy extensions, fr): Réglages Système, Général, **Ouverture** (Login Items), Confidentialité et sécurité, Service de localisation. iOS "Activités en direct" (Live Activities) from memory, not verified on disk; "Dynamic Island", iPhone, Mac, Watch kept Latin.
- **Gender of badge "NEXT":** "SUIVANTE" (prayer is feminine); it also marks Sunrise, where masculine would be needed.
- **Compass:** N S E O (Ouest), NE NO SE SO (French uses O, not W).

## Uncertain items

| id / key | English | Chosen | Alternatives / why unsure |
|---|---|---|---|
| suhoor | Suhoor | Souhour | Suhoor, Sohour, Shour, Sahur all circulate; no single French spelling. |
| iftar | Iftar | Iftar | Maghreb often says "Ftour". |
| tashriq | Tashriq | Tachriq | Tachrik also seen; rare in French. |
| tasua | Tasu'a | Tasoua | Rare; Tassoua also possible. |
| ashura | Ashura | Achoura | Standard in French. |
| muharram / shaban / shawwal / dhul-hijjah | Hijri months | Mouharram / Chaabane / Chawwal / Dhou al-Hijja | French spellings are not standardised (Moharram, Chaaban, Dhu al-Hijja). |
| eid forms | Eid al-Fitr / al-Adha | Aïd al-Fitr / Aïd al-Adha | Maghreb: "Aïd el-Fitr", "Aïd el-Kebir". |
| laylat-al-baraah | Laylat al-Bara'ah | Laylat al-Bara'a | French Muslims often say "Nuit du 15 Chaabane"; transliteration kept for fidelity. |
| mabath | Mab'ath an-Nabi | Mab'ath du Prophète | No French convention. |
| arafah | Day of Arafah | jour d'Arafat | Standard French. |
| ayyam-al-beed | Ayyam al-Beed | "jours blancs, Ayyam al-Bid" | Both given so the string is understood and matches glossary. |
| hijri | Hijri | hégirien | Masculine used with calendrier/mois/jour. |
| hilal watch | Hilal Watch | Observation du Hilal | "Veille du Hilal", "Guet du Hilal". Menu item "Moon Sighting…" = "Observation du croissant…". |
| crescent / hilal | Hilal, crescent | Hilal kept as feature name; "croissant" elsewhere | Mixed use is intentional. |
| asr.method.standard | Standard (Shafi'i/Maliki/Hanbali) | Standard (chaféite/malikite/hanbalite) | Lay users may not know the adjectives; "Standard" is also the cognate French word. |
| asr-hanafi | Hanafi | Hanafite | Latin "Hanafi" is allowlisted, but the French adjective is hanafite. |
| calc-egypt | Egyptian General Authority of Survey | Autorité générale égyptienne de topographie ("Survey" = topographie/arpentage); short "Égypte" | Short form is a country name, not the adjective. |
| calc-mwl | Muslim World League | Ligue islamique mondiale | The official French name of the Rabita; "Ligue du monde musulman" is also used. |
| calc-jafari | Ja'fari (Shia outside Iran) | Ja'fari (chiites hors d'Iran) | |
| calc.recommendedFor | Recommended for %@ | Recommandée : %@ | Avoids "pour le/la" article problem with country names; feminine agrees with "méthode". |
| qiblah.panel.makkah | Makkah al-Mukarramah | La Mecque la Noble | Alternative: La Mecque honorée / vénérée. |
| qiblah.panel.bearing | Bearing | Azimut | "Direction", "Cap". |
| qiblah.panel.from / to | From / To | De / Vers | |
| notification.prayerTime.* | It is time for %@ / Time for %@ | "C'est l'heure : %@" / "Heure : %@" | Natural "l'heure de/du %@" breaks with elision and with Sunrise; colon form is correct but terse. |
| notification.fasting.iftar.title | %@ Iftar approaches | %@ L'Iftar approche | |
| Sunnah Times | Sunnah Times | Horaires de la Sunna | "Prières surérogatoires" would be clearer to lay users; glossary term Sunna kept. |
| Sunni Sunnah fast | Sunni Sunnah fast | Jeûne de la Sunna (tradition sunnite) | Literal "Jeûne sunnite de la Sunna" is redundant. |
| Have you moved? | Have you moved? | Avez-vous changé de lieu ? | "Avez-vous déménagé ?" would mean changed residence. |
| moveAlert.currentLocationFallback | your current location | votre position actuelle | Reads "à votre position actuelle" in the sentence; slightly stiff. |
| Location / Position | Location | Position | "Localisation" is Apple's wording only for the Service de localisation path. |
| Done | Done | Terminé | Apple French. |
| Prayer haptics | Prayer haptics | Retour haptique de prière | |
| complication.countdown.hoursMinutes | 2h 14m | "2 h 14 min" | Longer than "2h14"; "%lld" would print 5 not 05, so the clock style "2h14" was not used. |
| %@: %@%lldm | Fajr: +2m | Fajr : +2 min | "m" means metres in French, so "min". |
| banner.arc.maghribShort | Mghrb | Magh. | Added to glossary alt so the gate matches. |
| popover.moon.* | 1st Qtr, Waning ... | 1er qu., Décr., Croiss. | Very short abbreviations; uppercased by the UI. Check width. |
| 29th / 30th | 29th | 29e | "Soir du 29" for the evening labels. |
| Iqamah v1.6 alert | | | Kept "v1.6" literal. |
| Live Activity | Live Activity (Dynamic Island) | Activité en direct (Dynamic Island) | iOS wording from memory, not verified on disk. |
| NEXT | NEXT | SUIVANTE | See above. |
| tap | Tap to ... | Appuyez | Same word used for Mac clicks, since English says "tap" everywhere; watch uses "touchez". |
