# Hausa (ha) independent review

Reviewer: Claude (a different model from the translator). Scope: all 431 entries in `work.json` (398 own entries + 33 mirrors) against `translations.json` and `glossary.json`.

**Independence caveat.** I read `NOTES.md` early, together with the other inputs and before I wrote any verdicts, which breaks the brief's order. My verdicts may be anchored on the translator's doubts. Where I agree with a flagged doubt, the agreement is less independent than it looks.

**Low-resource caveat.** I am not a native Hausa speaker, and Hausa has little reference material for UI or Islamic terms. I applied only fixes I can support with a grammar or orthography rule or with the catalog's own consistency. I list every lexical preference I cannot verify under COULD-NOT-JUDGE and did not apply it.

## Verdict: needs fixes

The translation is usable and respectful. Prayer names follow Hausa-Muslim usage: Asuba, Azahar, La'asar, Magariba, Isha'i, plus Walaha and Tahajjud. Adhan is "kiran sallah", never an alarm word. Iftar is "buɗa baki", not "breakfast". Eid is Ƙaramar/Babbar Sallah. Fiqh wording is faithful: "An haramta azumi" (forbidden) and "Ba a so a keɓe … da azumi" (disliked, makruh), with no softening. Placeholders are intact and positional where needed, literal digits are ASCII, and Apple paths stay in English, which is right because Apple has no Hausa localisation. The main problems are:

- **Orthography:** "karfe" (o'clock) is written without its hook in 8 entries, and "Karamar Sallah" in 1.
- **Address:** second person is masculine (ka, kana, -nka) in 25 entries.
- **Respect and meaning:** a few entries change the meaning, for example "turn off this prayer" and "civilian calendar".
- **Word order:** in the plural substitutions the numeral comes before the noun.

| Category | Count |
|---|---|
| MUST-FIX | 5 |
| SHOULD-IMPROVE (applied in fixes.json) | 42 |
| COULD-NOT-JUDGE | 22 |
| Entries changed in fixes.json | 47 |
| Glossary changes (glossary-fixes.json) | 1 (`eid-al-fitr`) |

The 33 mirror entries are not in `translations.json`, so their fixes are made on the source entries.

## MUST-FIX (all applied)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| Mute this prayer | iqamah | Mute this prayer | Kashe wannan sallah | It reads "turn off / kill this prayer": the object is the prayer itself, not its sound. This is a respect problem. Other strings already say "kashe sautin". | Kashe sautin wannan sallah |
| Unmute this prayer | iqamah | Unmute this prayer | Kunna wannan sallah | Same problem: "switch on this prayer". | Kunna sautin wannan sallah |
| sunnah.duha.subtitle | iqamah | Morning Prayer | Sallar safe | "Sallar safe" (the morning prayer) is naturally read as the obligatory dawn prayer (Asuba/Subh), so the subtitle mislabels the voluntary Duha. The French review found the same problem. | Sallar hantsi (hantsi = forenoon, mid-morning). Native check requested (see COULD-NOT-JUDGE). |
| Civil | iqamah | Civil | Na farar hula | "Farar hula" means civilian, as opposed to military. That is the wrong sense of "civil": the option is the arithmetical calendar. | Na lissafi (the computed/arithmetical one). Native check requested. |
| qibla.visionOS.worldTrackingUnsupported | iqamah | World tracking is not supported on this device. | Wannan na'ura ba ta tallafa wa world tracking. | The negative perfective "ba ta … " needs its closing "ba". Every other negative in the catalog has it ("Ba a iya … ba"). | Wannan na'ura ba ta tallafa wa world tracking ba. |

## SHOULD-IMPROVE (all applied)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| Iftar at; Sunrise at %@; prayerRow.a11y.atTime; until %@ at %@ | iqamah | … at … | … karfe … | The standard spelling of "o'clock" is **ƙarfe**, with a hooked ƙ. The translator otherwise uses hooked letters (Ƙarshe, Ƙaramar Ƙara). | the same strings with "ƙarfe" |
| notification.fasting.iftar.bodyWithTime; notification.fasting.suhoor.bodyWithTime | IqamahCore | … Maghrib/Fajr at %2$@ | … karfe %2$@ | Same spelling error. | … ƙarfe %2$@ |
| at %@ · %@ | IqamahLiveActivity | at %1$@ · %2$@ | karfe %1$@ · %2$@ | Same spelling error. | ƙarfe %1$@ · %2$@ |
| %@ at %@ | IqamahWatchWidget | %1$@ at %2$@ | %1$@ karfe %2$@ | Same spelling error. | %1$@ ƙarfe %2$@ |
| fasting.prohibited.eidAlFitr | IqamahCore | Eid al-Fitr | Karamar Sallah | The standard spelling is **Ƙaramar** (from ƙarami/ƙarama, "small"). The catalog's own tone name is spelled "Ƙaramar Ƙara". | Ƙaramar Sallah (glossary updated) |
| %@ adjustment: %lld minutes; %lld minute adjustment; Current adjustment: %lld minutes | iqamah | %arg minutes | one "%arg minti" / other "%arg mintuna" | Hausa numerals follow the noun. The translator does this everywhere else ("minti 1", "minti 30", "kilomita 25", "kwana 6", "kwana %arg"), so "Gyaran 5 mintuna" reads machine-literal. The singular is the normal counting form. | one/other: "minti %arg" |
| Time until %@: %@ | iqamah | Time until %1$@: %2$@ | Lokaci zuwa %1$@: %2$@ | This is a literal calque ("time to X"). The countdown is the time that remains. | Lokacin da ya rage kafin %1$@: %2$@ |
| Time until next prayer | iqamah | Time until next prayer | Lokaci zuwa sallah ta gaba | Same calque. | Lokacin da ya rage kafin sallah ta gaba |
| Suhoor ends | iqamah | Suhoor ends | Sahur ya ƙare | The completive aspect means "suhoor has ended", which is wrong for a label shown before a future time. | Ƙarshen sahur |
| notification.fasting.tomorrow.body | IqamahCore | Suhoor preparations begin tonight | Shirin sahur ya fara a daren yau | The completive says "has begun"; the sibling string uses the future ("Sahur na farko zai fara"). | Shirin sahur zai fara a daren yau |
| Implemented by | iqamah | Implemented by | An aiwatar da shi daga | "daga" means "from". For the agent of a passive, Hausa uses "ta hannun" (by the hand of). | An aiwatar da shi ta hannun |
| 25 entries (listed below) | various | you / your | ka, kana, -nka, ɗinka, Ka taimaka | The masculine second person excludes female users. The translator flagged this, and the brief asks for gender-neutral address. I swept every entry to the gender-neutral plural or respectful **ku / -nku / kun / kuka / kuna**, or to the impersonal "a …". Bare imperatives (Zaɓi, Taɓa, Buɗe) are already neutral and stay. | see the list |

The 25 entries changed for gender-neutral address are:

- **iqamah:** Face North… ("sannan a taɓa"); Have you moved? ("Kun canza wuri?"); Iqamah is free… ("amfanar da ku … ku yi la'akari … al'ummarku … unguwarku … kuka amince"); Iqamah v1.6… ("ɗinku", "wurinku"); It looks like you're in… ("kuna a"); Local Sighting ("Ganuwa a Wurinku"); both "On launch…" strings; Select Your Location ("Zaɓi Wurinku"); Select the calculation method… ("yankinku"); Start Iqamah automatically… ("idan kun shiga"); We'll use your location… ("wurinku"); Your Location ("Wurinku"); betaNotice.message; moveAlert.currentLocationFallback; settings.language.nextLaunchNote.iOS ("da kuka buɗe").
- **IqamahCore:** error.reason.locationPermission; error.recovery.invalidCoordinates; error.recovery.locationDenied ("sannan a ba Iqamah izinin wuri"); error.recovery.locationRestricted ("na'urarku").
- **IqamahWatch:** You appear to be in… ("kuna a …. A canza?"); watch.locationSetup.detecting; watch.qibla.facing ("Kuna fuskantar Alƙibla ✓").
- **Widgets:** IqamahWatchWidget "Next prayer countdown on your watch face." ("agogonku"); IqamahWidget "Next prayer countdown for your location." ("wurinku").

`betaNotice.message` also changed its wording. "bayyana duk abin da ya yi kuskure" (reveal anything that made a mistake) became "sanar da mu duk abin da ya yi kama da kuskure" (tell us about anything that looks like an error), which matches the English "looks wrong".

## COULD-NOT-JUDGE (for a future native Hausa reviewer)

1. **Register of the gender fix.** I chose the 2nd person plural "ku" as both neutral and respectful. A native may prefer the impersonal "a …" everywhere, or may consider masculine generic "ka" acceptable. If so, revert my 25 address changes as a set, not one by one.
2. **sunnah.duha.subtitle "Sallar hantsi".** I am fairly but not fully sure that "hantsi" is the forenoon. Alternatives are "Sallar walaha" (which repeats the title) or "Sallar safiya".
3. **Civil "Na lissafi".** It now differs from "Tabular" = "Na jadawali", but "lissafi" is also used for "Calc'd". A native may know a better word for the arithmetical calendar.
4. **NEXT "NA GABA".** It is grammatical and generic. "MAI ZUWA" (upcoming) may be more natural for a badge; I did not change it.
5. **complication.countdown.hoursMinutes "%1$lldaw %2$lldm".** "aw" (awa) is the translator's own abbreviation, and mixing it with the English "m" is inconsistent. "s" (sa'a) or keeping "h" are options. Keeping "h" may trip `untranslated-english`.
6. **Gibbous:** "Wata Mai Raguwa/Ƙaruwa (Gibbous)" keeps an English word in parentheses. No Hausa term is known to me.
7. **Quarter phases:** "Kwata ta Farko/Ƙarshe" and "Kwata 1/3" use the loan "kwata". A native may prefer "rabin wata" phrasing.
8. **qiblah.panel.makkah "Makka Mai Daraja".** "Makka Mai Alfarma" is also common in Hausa Islamic writing.
9. **asr-standard "Daidaitacce".** This is a calque of "standard". Arabic used al-Jumhur (the majority). A Hausa scholar may prefer "Na Jumhur" or the school names alone.
10. **duha "Walaha"** vs "Duha": I believe "sallar walaha" is the established Hausa form. Please confirm.
11. **OK = "To".** It is common in speech; some localisations use "Yauwa" or "Na gane".
12. **Appearance "Bayyanar"** and **System "Tsarin"**: these are definite or linked forms used as standalone labels. They are probably acceptable (the definite suffix), but a native should confirm they don't read as truncated.
13. **Alert "faɗakarwa"** may read as "warning". "Sanarwa" is used for notifications.
14. **Prayer haptics "Girgiza lokacin sallah"**: "girgiza" (shake/vibration) is plausible.
15. **"Configure triggers + reminders…" = "Saita masu faɗakarwa…"**: "masu" usually refers to persons. "abubuwan faɗakarwa" may be better.
16. **"Shia tradition" = "Al'adar Shi'a"**: "al'ada" also has a colloquial sense (menses). In context it means custom, but a native should check that it carries no unintended reading.
17. **Mab'ath "Mab'ath na Annabi"** and **Ayyam al-Beed "Ayyamul Bid"** are transliterations with no confirmed Hausa usage.
18. **Launch at Login "Buɗe lokacin shiga"** is understandable but terse. The related messages say "farawa lokacin shiga".
19. **calc.recommendedFor "An ba da shawara don %@"** is literal. "Ana ba da shawarar sa a %@" may be more natural.
20. **Astronomy texts** (S-curve, HMNAO, Yallop, Odeh, map footnote) keep equator, ecliptic, arc of light/vision, q-value, grid, latitude, Mercator and photometric in English. This is probably the realistic choice, but I did not judge its fluency.
21. **error.invalidCoordinates** keeps "Coordinates", "latitude" and "longitude" in English.
22. **Organisation names** (Ƙungiyar Musulmin Duniya, Hukumar Binciken Ƙasa ta Masar, Cibiyar Nazarin Yanayin Ƙasa) have no established Hausa form that I can confirm. Hausa media also use "Ƙungiyar Musulmi ta Duniya" for the MWL.

## Glossary

I disagree with one term only, so `glossary-fixes.json` has a single entry:

- **eid-al-fitr:** `Karamar Sallah` → **`Ƙaramar Sallah`**, with the old spellings kept as alts. ƙ (U+0199) does not decompose under NFD, so the gate's diacritic folding would not match the old term against the corrected catalog value.

I agree with the other terms, or cannot judge them better than the translator (see COULD-NOT-JUDGE 8–10 and 17). Hilal is rendered "jinjirin wata" and the feature as "Kallon Jinjirin Wata", which follows the rule against paraphrasing Hilal as plain "moon". Adhan is "kiran sallah", and the alt "azan" is fine. The alt "Mgrb" in `maghrib` is just the short arc label.

## Agreement with the translator's NOTES.md

- **Masculine address:** the translator flagged it, and I fixed it.
- **"karfe":** the translator doubted the word itself, not its spelling. The word is right for "at <time>", but it needs the hooked ƙ.
- **Counting with the singular:** the translator noted it but did not apply it in the substitutions. I fixed the word order.
- **Civil / Tabular:** both were flagged. I fixed Civil.
- **Not flagged by the translator:** "Mute/Unmute this prayer", the Duha subtitle, the missing negative "ba", and the aspect of "Sahur ya ƙare".
