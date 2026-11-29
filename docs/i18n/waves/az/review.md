# Azerbaijani (az) translation review

Reviewer: an independent model review, not the translator. No native speaker was available. Azerbaijani is a low-resource language for me. I judge grammar, suffix harmony, orthography and Islamic terminology with reasonable confidence. Where idiomatic preference or community usage (Azerbaijan, Shia-majority, QMİ conventions) decides the question, I list the item under COULD-NOT-JUDGE and do not change it.

## Verdict: needs fixes (minor)

The translation is solid. All 431 entries are present (mirror keys come from their source catalogs). Placeholders match the English in type and count, including the reordered `%1$@ / %3$@ / %2$@` in the "Have you moved?" alerts. I checked every changed string with a specifier diff. The plural substitutions use `one`/`other` with the same noun, which is correct for az (no inflection after numerals; `plain_ok`). Prayer names follow the QMİ calendar convention: Sübh, Günəş/Gün doğuşu, Zöhr, Əsr, Məğrib, İşa. Religious terms are respectful and nothing is secularised: azan, sahur, iftar, Ramazan/Qurban bayramı, Qiblə, Kəbə, "haramdır" for prohibited fasting. Ordinals 29-cu / 30-cu are correct, explicit uppercase strings use İ/ı correctly, and digits stay ASCII.

The problems are a few grammatically broken or machine-literal sentences in the astronomy texts, one orthography error in a proper name (Üm → Ümm), and some small idiom and casing issues.

| | Count |
|---|---|
| Entries reviewed | 431 (plus mirrors) |
| MUST-FIX | 1 |
| SHOULD-IMPROVE applied in fixes.json | 13 (14 entries in fixes.json, because Umm al-Qura appears in 3 keys) |
| SHOULD-IMPROVE suggested, not applied | 2 |
| COULD-NOT-JUDGE | 17 |
| Glossary changes (glossary-fixes.json) | 5 (calc-umm-al-qura, mabath, suhoor, tahajjud, arafah) |

## MUST-FIX

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Her Majesty's Nautical Almanac Office refinement of Yallop. …` | iqamah | Same q-value formula with a simplified 4-category scheme … | …Eyni q-qiyməti düsturu istifadə olunur, lakin … sadələşdirilmiş 4 kateqoriyalı sxemlə. | Broken sentence. The clause after "lakin" has no verb: it ends in the instrumental "sxemlə" with nothing to govern it. "istifadə olunur" also needs the ablative (düsturundan). | …Eyni q-qiyməti düsturundan istifadə olunur, lakin müasir fotometrik qiymətləndirmələri əks etdirən sadələşdirilmiş 4 kateqoriyalı sxem tətbiq edilir. |

## SHOULD-IMPROVE (applied in fixes.json)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Uses arc of light ARCL and ARCV …` | iqamah | Uses arc of light ARCL and ARCV to compute a q-value. | …işıq qövsü ARCL və görünmə qövsü ARCV istifadə olunur. | Normative "istifadə etmək/olunmaq" takes the ablative. The nominative reads as a calque. The symbols also read better in parentheses. | …işıq qövsündən (ARCL) və görünmə qövsündən (ARCV) istifadə olunur. … |
| `Uses crescent width W (arcminutes) …` | iqamah | Uses crescent width W (arcminutes) and arc of vision ARCV. | Hilalın eni W (bucaq dəqiqəsi) və görünmə qövsü ARCV istifadə olunur. | Same problem: ablative is needed. "(bucaq dəqiqəsi)" also dangles after the symbol. | Hilalın enindən (W, bucaq dəqiqəsi ilə) və görünmə qövsündən (ARCV) istifadə olunur. … |
| `%lld minute adjustment` | iqamah | %#@minutes@ adjustment | %arg dəqiqə düzəliş | "5 dəqiqə düzəliş" is noun + noun with no link. An attributive measure needs -lıq/-lik. The error string already uses "dəqiqəlik". | one/other: %arg dəqiqəlik → "5 dəqiqəlik düzəliş" |
| `Annual: 27 Rajab — Mab'ath an-Nabi` | iqamah | Mab'ath an-Nabi | Məb'əs günü | Modern Azerbaijani orthography drops the ayn apostrophe. Usage in Azerbaijan is "Məbəs" (Məbəs bayramı). | İllik: 27 Rəcəb — Məbəs günü |
| `Done` | iqamah | Done | Hazırdır | "Hazırdır" is a predicate ("it is ready"), not a button label. | Hazır |
| `popover.moon.full` | iqamah | Full | Dolu | "Dolu" is ambiguous: it also means "hail". Uppercased under a moon icon, "DOLU" reads oddly, and the full label is "Tam Ay". "Tam" has no i, so it is uppercase-safe. | Tam |
| `Notify night before fasting day` | iqamah | Notify night before fasting day | Oruc gününün əvvəlki gecəsi bildiriş göndər | The genitive construction is awkward. The natural form is "the night before the fasting day". | Oruc günündən əvvəlki gecə bildiriş göndər |
| `Umm Al-Qura` | iqamah | Umm Al-Qura | Üm əl-Qura | "Umm" has a double m. "Üm" is not a standard spelling. | Ümm əl-Qura |
| `calc.method.ummAlQura.name` | IqamahCore | Umm Al-Qura University, Makkah | Üm əl-Qura Universiteti, Məkkə | Same problem. | Ümm əl-Qura Universiteti, Məkkə |
| `calc.method.ummAlQura.short` | IqamahCore | Umm Al-Qura | Üm əl-Qura | Same problem. | Ümm əl-Qura |
| `hilal.monthLabel` | iqamah | … Confirms start of next Hijri month | …növbəti Hicri ayın… | Mid-sentence, "hicri" is an ordinary adjective and is written in lower case (hicri təqvim). Titles stay capitalised. | %@ — növbəti hicri ayın başlanğıcını təsdiqləyir |
| `error.hijriConversionFailed` | IqamahCore | Failed to convert %@ to Hijri calendar | …Hicri təqvimə… | Same casing problem. | %@ tarixini hicri təqvimə çevirmək mümkün olmadı |
| `error.prayerTimeCalculationFailed` | IqamahCore | Prayer time calculation failed: %@ | Namaz vaxtının hesablanması alınmadı: %@ | "alınmadı" is colloquial. Every other error uses "… mümkün olmadı". | Namaz vaxtını hesablamaq mümkün olmadı: %@ |

### Suggested, not applied (style decisions for the owner or a native reviewer)

| key | catalog | English | current | note |
|---|---|---|---|---|
| (register, many keys) | all | buttons / menu items | e.g. `menu.openMainWindow` "Əsas pəncərəni açın", `menu.quit` "Iqamah-dan çıxın" vs buttons "Saxla", "Bağla" | Menu items use the polite plural, but buttons use the bare imperative. Azerbaijani desktop UIs usually use the bare imperative for both ("Əsas pəncərəni aç", "Iqamah tətbiqindən çıx"). The translator's split is defensible, so I left it unchanged. If menus are changed, "Iqamah tətbiqindən çıx(ın)" also avoids a suffix on the Latin brand. |
| `Launch at Login` | iqamah | Launch at Login | Girişdə başlat | Understandable but terse. The caption already says "Sistemə girişdə…", so "Sistemə girişdə başlat" would be clearer if the space allows. |

## COULD-NOT-JUDGE (for a native reviewer)

1. **Duha:** "Zühə" vs "Zuha" / "Zöhə" / the older "Çaşt namazı". The subtitle `sunnah.duha.subtitle` repeats the name ("Zühə namazı"). The translator avoided "Səhər namazı", rightly, because it means Fajr colloquially.
2. **Ayyam al-Beed:** "Əyyami-beyz" spelling vs "Əyyamul-biz" vs plain "Ağ günlər".
3. **Tasu'a caption** `Shia tradition: commemoration day` → "anım günü". "Anım" is a modern, Turkish-influenced civic word. Shia usage in Azerbaijan may prefer "matəm günü" / "əza günü". This is a doctrinal and register call for the community.
4. **Compass abbreviations** Şm/Cn/Şr/Qr. The diagonals (ŞmŞr…) are 4 characters, but the comment asks for 2–3. Check the fit on the watch ring, or consider keeping the Latin N/E/S/W.
5. **MWL name:** "Müsəlman Dünyası Liqası" vs "Dünya Müsəlman Liqası" / "İslam Dünyası Liqası".
6. **Egyptian authority:** "Misir Ümumi Geodeziya İdarəsi". "Geodeziya" for "Survey" is plausible but unverified.
7. **Sünnə vs sünnət:** "sünnət namazı" is very common in Azerbaijani religious speech for Sunnah prayers, despite the other meaning. "Sünnə" is the bookish form.
8. **İşa vs Xüftən:** İşa matches QMİ calendars as far as I know. Xüftən is the traditional name in speech.
9. **Calendar options:** Civil → "Mülki", Tabular → "Cədvəl üsulu".
10. **`qiblah.panel.bearing` "Bucaq":** "Azimut" is the technical term. The translator chose "Bucaq" to avoid an i in an uppercased label (AZIMUT vs AZİMUT).
11. **`qiblah.panel.from` / `.to`:** "Haradan" / "Hara" use question words as labels. "Hara" sounds colloquial. Alternatives are "Başlanğıc" / "Təyinat", or "Haradan" / "Haraya".
12. **Complication `%lld sa %lld dəq`:** "sa" is not a standard abbreviation of "saat" ("s." or "saat" are more usual). Check the fit.
13. **`Prayer haptics` → "Namaz titrəyişi":** literal. "Namaz vaxtında titrəmə" may read better.
14. **Shafi'i:** "Şafei" vs "Şafii" (both occur in Azerbaijan).
15. **"Bu gün oruc tutmaq haramdır":** the religious ruling is correct for the Eid days. Whether a banner should say "haram" or "qadağandır" is a community-tone call.
16. **Casing of "Qiblə" mid-sentence** (e.g. `Face North, then tap to set Qibla direction`). Azerbaijani normally writes "qiblə" in lower case. I left the respectful capital.
17. **Moon phase "qabarıq Ay"** (gibbous) and "Tam Ay" vs the traditional "Bədr".

## Glossary (term-by-term, only where I disagree)

- **calc-umm-al-qura:** term "Üm əl-Qura" → **"Ümm əl-Qura"**, with alt "Ümmül-Qura". The double m is mandatory.
- **mabath:** term "Məb'əs" → **"Məbəs"**, with alts "Məb'əs" and "Məbəs bayramı". Modern orthography has no apostrophe.
- **suhoor:** remove the alt **"səhər yeməyi"**. It means ordinary breakfast, so it is exactly the kind of ambiguous alt that glossary.md §3 bans (cf. فطور for Iftar). With it in the list, a secularised paraphrase would pass the gate.
- **tahajjud:** remove the alt **"Təcəhhüd"**. It is a metathesis misspelling, not a variant.
- **arafah:** remove the alt **"Ərəfat"**. It names Mount Arafat, the place, not the Day of Arafah. I added the alt "Ərəfə günü".
- I agree with all other terms: Sübh, Gün doğuşu, Zöhr, Əsr, Məğrib, İşa, azan, iftar, Ramazan, hilal, Qiblə, Kəbə, Məkkə, the Hijri months, Ramazan/Qurban bayramı, Aşura, Tasua, Bəraət gecəsi, Cəfəri, Hənəfi, Standart, Şiə, Sünni and Canlı fəaliyyət. Duha, Əyyami-beyz, Şafei and MWL are in COULD-NOT-JUDGE above.

## Translator's NOTES.md (read after forming the verdicts above)

The translator's doubts largely match mine: Duha, Əyyami-beyz, Məb'əs, compass length, the haram wording and the MWL/Egypt names. Their uppercase-İ reasoning for "Bucaq" / "Haradan" is sound, which is why I did not force "Azimut". The one place I differ is "Dolu" for the full moon: "Tam" is just as uppercase-safe and is not ambiguous. Their register split (polite plural for hints and messages, bare imperative for controls) is acceptable. The only inconsistency is the menu items (see "Suggested, not applied").
