# German (de) translation notes

Translator: Claude. Every leaf is `needs_review`. Self-check: `apply_translations.py de --check --require-complete` passes; in a scratch copy of the repo (shared files untouched) the merge plus `check_catalogs.py --lang de --require-glossary` exited 0. 431 entries, 51 glossary terms.

## Decisions that apply everywhere

- **Region/register:** standard German (de, neutral DE/AT/CH). Informal "du" where a sentence needs a second person ("Wähle ...", "deinen Standort"); most UI labels and VoiceOver hints use neutral infinitive/noun forms in Apple's style ("Zum Ändern tippen", "Anpassungen zurücksetzen"); no Sie.
- **Prayer names:** Fadschr, Dhuhr (Zuhr on the narrow widget column), Asr, Maghrib, Ischa; sunrise is the plain "Sonnenaufgang". Tahajjud and Duha kept in Latin form. Month and event names use German "sch/dsch" transliteration (Schaban, Radschab, Schawwal, Dhul-Hidscha, Aschura, Taschriq, Hidschri); Muharram unchanged.
- **Other terms:** Adhan, Qibla (not Kibla), Sunna, Suhur, Iftar, Mekka, Mondsichel, Hilal-Sichtung for "Hilal Watch", Mondsichtung for "Moon Sighting", Kaaba, Schiiten/Sunniten adjectives.
- **Plurals:** de has `one`/`other`. Minutes "%arg Minute / %arg Minuten"; days "%arg Tag alt / %arg Tage alt". Signed counts keep the number in both forms. Count-neutral abbreviation "Min." / "Std." where the key is plural-exempt.
- **Digits and typography:** literal digits stay ASCII; German ordinal dots ("29. Abend", "9. Muharram"); en dash with spaces instead of em dash; "…" preceded by a space in progress labels ("Wird geladen …", Apple style) but not in menu titles ("Mondsichtung…"); „…“ quotes in error messages.
- **Compass:** N, S, O (Ost), W; NO, NW, SO, SW.
- **Apple terms:** "Anmeldeobjekte" (Login Items) verified on this Mac (LoginItems.appex de.lproj); "Systemeinstellungen", "Allgemein", "Datenschutz & Sicherheit", "Ortungsdienste", "Sperrbildschirm", "Live-Aktivität", "Watch-Einstellungen" written from memory of Apple's German UI, not verified on disk. Dynamic Island, iPhone, Mac kept Latin.

## Uncertain items

| id / key | English | Chosen | Alternatives / why unsure |
|---|---|---|---|
| suhoor | Suhoor | Suhur | Sahur (Turkish influence) is also very common in German. |
| adhan | Adhan | Adhan | Ezan among Turkish-German Muslims. |
| tahajjud | Tahajjud | Tahajjud | Tahadschud (sch-transliteration) is used in some German sources. |
| ayyam-al-beed, `Monthly: Ayyam al-Beed (13–15)` | Ayyam al-Beed | Ayyam al-Bid | Spelling varies (Bid, Bidh, Beed); "weiße Tage" is the German gloss. |
| laylat-al-baraah | Laylat al-Bara'ah | Lailat al-Bara'a | "Nacht der Vergebung" is the usual descriptive German name. |
| `Hilal Watch` (all uses) | Hilal Watch | Hilal-Sichtung | Kept "Hilal" per glossary; "Neumondsichtung" or "Hilal-Beobachtung" also possible. |
| hijri | Hijri | Hidschri | German often says "islamischer Kalender"; "Hidschri-Monat" is stiff. |
| `Friday alone is discouraged...`, `Saturday alone ...` | discouraged (makruh) | "wird nicht empfohlen" | Fiqh term "unerwünscht/verpönt (makruh)"; neutral wording chosen, owner to check doctrinal nuance. |
| `Fasting is forbidden today` | forbidden | "verboten" | "untersagt" or "haram" alternative. |
| `Shia tradition: commemoration day` | | Schiitische Tradition: Gedenktag | Checked literally; reviewer to confirm respect for Tasu'a. |
| `fasting.prohibited.eidAl*` | Eid al-Adha / al-Fitr | Opferfest (Eid al-Adha) / Fastenbrechenfest (Eid al-Fitr) | "Zuckerfest" is colloquial, avoided. Also avoids the value equalling English. |
| `moveAlert.currentLocationFallback` | your current location | deiner aktuellen Umgebung | Inserted after "in" (dative): "Es sieht so aus, als wärst du in deiner aktuellen Umgebung, etwa 5 km von X entfernt" reads slightly odd; no clean dative fallback for a free-standing place name. |
| `Have you moved?` | | Hast du den Standort gewechselt? | "moved" = travelled/relocated; alternatives "Bist du umgezogen?" (too permanent). |
| `NEXT` | NEXT | NÄCHSTES | Neuter (das Gebet); it also marks Sunrise (masculine), unavoidable in a badge. |
| `appearance.system` | System | Automatisch | Apple's German label for follow-system appearance. |
| `Final`, `Calc'd`, `Adj`, `Calc'd → adj → Final` | column headers | Endzeit, Ber., Anp. | Very short column headers; abbreviations are terse. |
| `Optical aid` | short form | Hilfsmittel | Short chip; full text says "Optisches Hilfsmittel". |
| moon.phase.waning/waxingGibbous | Gibbous | Abnehmender/Zunehmender Dreiviertelmond | Apple Calendar may say only "Abnehmender Mond". |
| `Hero` (tone) | Hero | Held | Apple's own German alert-tone name not checked. |
| `Hijri day offset` | offset | Tagesversatz | "Tagesanpassung" more everyday. |
| `Hi-res` | | Hohe Auflösung | |
| `Her Majesty's Nautical Almanac Office` | | "Nautical Almanac Office Ihrer Majestät" | Office name kept English inside German; HMNAO acronym not repeated. |
| calc names | | Karatschi, Teheran, Muslimische Weltliga | German exonyms; "Islamische Weltliga" also used. |
| `Mghrb` arc label | | Maghr | 5 characters. |
| `qibla.visionOS.worldTrackingUnsupported` | World tracking | World Tracking | Apple's German visionOS term not checked. |
| `Support`, `OK`, `Version %@`, `Standard` | | identical to English | Allowlisted in docs/i18n/cognates/de.json. |
