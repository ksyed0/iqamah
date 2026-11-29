# Bosnian (bs) independent review

Reviewer: a different model from the translator. This is not a native review. Bosnian is low-resource for me: I list as could-not-judge anything that depends on IZ BiH house style or living usage I cannot verify.

**Verdict: needs fixes** (small). The translation is good overall: the Bosniak religious vocabulary (namaz, ezan, podne, ikindija, akšam, jacija, sehur, iftar, ramazan, bajram, kibla, hidžretski, mezheb) is correct and respectful. The Bosnian lexicon (uslovi, tačno, sedmični, ugao, sačuvaj) is consistent, the ijekavian forms are correct, and every placeholder is intact. The plural forms are right everywhere: one = minuta/dan, few = minute/dana, other = minuta/dana.

Scope: 431 translatable entries (the 33 mirrored keys inherit the source catalog). I checked all of them. Items below:

- MUST-FIX: 4, all applied in `fixes.json`.
- SHOULD-IMPROVE: 11, all applied in `fixes.json`.
- COULD-NOT-JUDGE: 10, not changed.
- `fixes.json` holds 15 entries in total. The placeholders in each were verified identical to the current value.

## MUST-FIX (broken grammar)

Bosnian dates take the month in the genitive: "10. muharrema", like "10. januara". The translation used the nominative after the ordinal day.

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Annual: 15 Sha'ban — Laylat al-Bara'ah` | iqamah | Annual: 15 Sha'ban — … | Godišnje: 15. Ša'ban — Lejletul-berat | month in the nominative after the date | Godišnje: 15. Ša'bana — Lejletul-berat |
| `Annual: 27 Rajab — Mab'ath an-Nabi` | iqamah | Annual: 27 Rajab — … | Godišnje: 27. Redžeb — Mab'as (…) | same | Godišnje: 27. Redžeba — Mab'as (početak poslanstva) |
| `Annual: Ashura (9+10 Muharram)` | iqamah | … (9+10 Muharram) | Ašura (9. i 10. Muharrem) | same | Godišnje: Ašura (9. i 10. Muharrema) |
| `Annual: Tasu'a (9 Muharram)` | iqamah | … (9 Muharram) | Tasua (9. Muharrem) | same | Godišnje: Tasua (9. Muharrema) |

These entries need no change: "6 dana Ševvala" and "Zu-l-hidždže" are already in the genitive. The glossary gate still passes, because the stems ša'ban, redžeb and muharrem are substrings of the new forms.

## SHOULD-IMPROVE (applied)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `%@ · playing` | iqamah | %@ · playing | %@ · svira | "svirati" means playing music or an instrument. That is a colloquial and slightly irreverent word for the ezan. | %@ · reprodukuje se |
| `Her Majesty's Nautical Almanac Office refinement…` | iqamah | HM Nautical Almanac **Office** | …koju je izradio Nautički almanah Njenog Veličanstva… | names the publication (the almanac), not the office that wrote the criterion | …koju je izradio Ured za nautički almanah Njenog Veličanstva… (rest unchanged) |
| `Iqamah is free and open source…` | iqamah | …donating to a worthy cause in your community — your local mosque, a food bank… | …o doniranju u dobrotvorne svrhe u vašoj zajednici — vašoj lokalnoj džamiji, narodnoj kuhinji… | The list after the dash attaches to "zajednici", so it reads as "in your community, that is, the mosque". The possessive should be the reflexive "svojoj". | …razmislite o donaciji za dobru svrhu u svojoj zajednici — lokalnu džamiju, narodnu kuhinju ili bilo koju humanitarnu organizaciju kojoj vjerujete. |
| `Mute this prayer` | iqamah | Mute this prayer | Utišaj ovaj namaz | "silence this prayer": what gets muted is the ezan, not the prayer | Utišaj ezan za ovaj namaz |
| `Unmute this prayer` | iqamah | Unmute this prayer | Uključi ovaj namaz | "turn this prayer on": wrong object | Uključi ezan za ovaj namaz |
| `Reset` | iqamah | Reset (display size to 100%) | Vrati | "Vrati" alone ("return/give back") is truncated | Vrati podrazumijevano (matches the VoiceOver label "Vrati podrazumijevanu veličinu prikaza"; avoids Croatian-leaning "zadano") |
| `Configure triggers + reminders on iPhone or Mac` | IqamahWatch | triggers + reminders | Podesite okidače i podsjetnike na iPhone ili Mac uređaju | "okidači" is a machine-literal rendering. The triggers are the fasting days. iPhone and Mac should be declined. | Podesite dane posta i podsjetnike na iPhoneu ili Macu |
| `Prayer haptics` | IqamahWatch | Prayer haptics | Vibracija pri namazu | reads as "vibration while praying", the opposite of the intent | Vibracija za namaz |
| `watch.qibla.face` | IqamahWatch | Face %1$.0f° %2$@ | Okrenite se %1$.0f° %2$@ | reads as "rotate by 58°", not "face the 58° bearing" | Okrenite se prema %1$.0f° %2$@ |
| `watch.qibla.turnLeft` | IqamahWatch | Turn %.0f° left | Skrenite %.0f° ulijevo | "skrenuti" means to turn off a path (driving or walking). Body rotation is "okrenuti se". | Okrenite se %.0f° ulijevo |
| `watch.qibla.turnRight` | IqamahWatch | Turn %.0f° right | Skrenite %.0f° udesno | same | Okrenite se %.0f° udesno |

I considered and left these unchanged, because they are acceptable:

- "Mjesečev srp u opadanju/rastu" is long, but it fits its slot.
- "Osmatranje mjeseca…" in the menu, against "Osmatranje hilala" in the window title. This follows the English, which also differs.
- "u Dynamic Island" without a case ending.
- "Preporučeno za: %@". The colon is a workaround for case.

## COULD-NOT-JUDGE (for a native reviewer)

1. **Fajr = "Sabah".** The IZ BiH takvim and the Vaktija apps label the first time "Zora" (dawn), and the prayer is sabah-namaz. The app's Fajr row is that dawn time, and Suhoor ends at it ("Sehur završava … — sabah u …"). "Zora" may therefore be the established UI convention. I believe it is, but I did not change the glossary. A native reviewer should decide. If "Zora" is chosen, it affects `prayer.fajr`, `adhaan.name.fajrRecording` ("Sabahski ezan"), `notification.fasting.suhoor.bodyWithTime`, and "sabah i jaciju" in `Different organisations…`.
2. **Hijri month capitalisation.** Bosnian orthography lowercases month names, and probably Islamic months too ("u mjesecu ramazanu", "10. muharrema"). The translation lowercases "ramazana" in running text but capitalises Muharrem, Redžeb, Ša'ban, Ševval and Zu-l-hidždže. One rule should be chosen.
3. `qiblah.panel.makkah`: "Mekka Mukerrema". The usual Bosnian forms may be "Mekka el-Mukerrema" or "Mekke-i Mukerreme".
4. `Annual: 27 Rajab — Mab'ath an-Nabi`: the spelling "Mab'as". Bosnian may use "Bi'set" or "Mebas". The explanatory gloss is fine.
5. Tasua, Lejletul-berat, Bijeli dani, tešrik and Dan Arefata: these are plausible, but I cannot confirm the spelling conventions.
6. `menu.quit` "Zatvori Iqamah" and the other macOS-style verbs: Bosnian has no Apple localisation to match.
7. The System Settings paths are kept in English (`Approve in Login Items`, `settings.launchAtLogin.*`, `error.*locationServices*`). This is defensible, but users running a Croatian OS would see "Postavke sustava…". The decision belongs to the owner.
8. `29th Evening`: "29. večer" vs "29. veče". Both are used in Bosnia.
9. `notification.prayerTime.body`: "Nastupilo je vrijeme: %@". This is correct, but "Nastupio je vakat: %@" may be the more idiomatic Bosniak phrasing.
10. `Fasting Mode`: "Način posta" vs "Režim posta". "Način" follows the Croatian Apple pattern but can read as "manner of fasting".

## Glossary choices

I agree with the translator's term choices. Every term is correct Bosniak usage or a reasonable transliteration. The only one I dispute is `fajr` (Sabah vs Zora), and it is listed above as could-not-judge rather than changed. I wrote no `glossary-fixes.json`.

Note: `Time until %@: %@` and `until %@ at %@` insert "namaz" ("Sljedeći namaz: …", "do namaza: …"). I checked the code. The menu-bar popover's next-event logic uses `PrayerID.obligatory`, which excludes Sunrise, so calling the target a namaz is accurate and the strings are left as they are.
