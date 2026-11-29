# Malayalam (ml) independent review

Reviewer: Claude (a different model from the translator). I am not a native speaker. Malayalam is a low-resource language for me, so I have kept the verdicts strict. I fixed only what I am confident about. Anything that needs a Kerala-Muslim native ear is listed under "Could not judge".

## Verdict: needs fixes (small)

- Entries reviewed: 431 catalog entries (398 source entries in translations.json; the 33 mirror entries inherit their source). All 6 catalogs are covered, and none is missing.
- **Mechanics are clean.**
  - Placeholders are intact, and positional ones can be reordered.
  - Both plural nodes have `one` and `other`. Both carry the same text with the number kept. That is correct, because Malayalam nouns do not inflect after a numeral.
  - The text uses atomic chillus throughout and has no legacy `്‌ZWJ` sequences.
  - It has 28 ZWNJs, all after a virama, and they are correct.
  - It has no native digits, and the text is NFC.
- **Register:** the polite imperative is consistent and the address uses gender-neutral നിങ്ങൾ.
- **Religious terms:** respectful, with no secularising paraphrase.

| Class | Count |
|---|---|
| MUST-FIX | 2 |
| SHOULD-IMPROVE (applied in fixes.json) | 8 entries |
| COULD-NOT-JUDGE | 17 |
| Glossary changes (glossary-fixes.json) | 3 terms (alts only) |

`fixes.json` holds 10 entries: the 2 MUST-FIX entries plus the 8 SHOULD-IMPROVE entries.

## MUST-FIX

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| sunnah.duha.subtitle | iqamah | Morning Prayer | പ്രഭാത നമസ്കാരം | **Doctrinal / meaning error.** In Malayalam, and in Kerala-Muslim writing, പ്രഭാത നമസ്കാരം is the standard gloss for the dawn prayer, i.e. Subh/Fajr. Under ളുഹാ it tells the user that Duha is Fajr. The comment says Duha is the *mid-morning* voluntary prayer. | പൂർവാഹ്ന നമസ്കാരം (forenoon prayer) |
| Unmute all adhaan | iqamah | Unmute all adhaan | എല്ലാ ബാങ്കും ശബ്ദം ഓണാക്കുക | **Broken grammar.** The accusative ബാങ്കും is followed by a second object, ശബ്ദം ("all adhan-ACC sound turn on"). | എല്ലാ ബാങ്കും ഓണാക്കുക (mirrors "Mute all adhaan" = എല്ലാ ബാങ്കും നിശ്ശബ്ദമാക്കുക) |

## SHOULD-IMPROVE (all applied in fixes.json)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| Mute this prayer | iqamah | Mute this prayer | ഈ നമസ്കാരം നിശ്ശബ്ദമാക്കുക | This literally says "silence this salah", which is the prayer itself, not its adhan. It reads oddly and could suggest a silent prayer. | ഈ നമസ്കാരത്തിന്റെ ബാങ്ക് നിശ്ശബ്ദമാക്കുക |
| Unmute this prayer | iqamah | Unmute this prayer | ഈ നമസ്കാരത്തിന്റെ ശബ്ദം ഓണാക്കുക | This is the pair of the row above, with the same issue ("the sound of the prayer"). Changed together so both strings name the adhan. | ഈ നമസ്കാരത്തിന്റെ ബാങ്ക് ഓണാക്കുക |
| Uses arc of light ARCL and ARCV… | iqamah | Uses arc of light ARCL and ARCV to compute a q-value. … | ARCL, ARCV എന്നീ പ്രകാശ കമാനങ്ങൾ ഉപയോഗിച്ച് … | Meaning shift: the translation calls *both* ARCL and ARCV "arcs of light". ARCV is the arc of vision (see `hilal.sighting.arcv` = ദർശന കമാനം). | പ്രകാശ കമാനം ARCL-ഉം ARCV-യും ഉപയോഗിച്ച് ഒരു q-മൂല്യം കണക്കാക്കുന്നു. (rest unchanged) |
| popover.moon.new | iqamah | New | പുതിയത് | പുതിയത് means "the new one / a new thing", which does not work as a moon-phase label. | പുതുചന്ദ്രൻ (same stem as `moon.phase.newMoon`) |
| popover.moon.waning | iqamah | Waning | ക്ഷയം | The bare word ക്ഷയം is the everyday Malayalam word for tuberculosis (ക്ഷയരോഗം), and it is shown uppercase-styled as a stand-alone label under the moon. | ക്ഷയിക്കുന്നു |
| popover.moon.waxing | iqamah | Waxing | വളർച്ച | Changed together with "Waning" so the pair has the same verbal form. | വളരുന്നു |
| hilal.criterion.odeh | iqamah | Odeh | ഒദെ | The surname (Mohammad Odeh, عودة) is pronounced with a long O. Malayalam marks vowel length, so the short ഒ is a different vowel. | ഓദെ |
| Enable | IqamahWatch | Enable | പ്രവർത്തനക്ഷമമാക്കുക | This 9-syllable verb is too long for a watch toggle. The phone UI already uses ഓണാക്കുക for the same action (`Enable Fasting Mode` = നോമ്പ് മോഡ് ഓണാക്കുക). | ഓണാക്കുക |

I checked all the replacements:
- Placeholders are unchanged. None of these keys has a placeholder, and no node with substitutions was touched.
- The text is NFC with atomic chillus.
- The glossary gate still passes. The adhan alt stem ബാങ്ക matches ബാങ്കും.

## COULD-NOT-JUDGE (for a future native Kerala-Muslim reviewer)

1. **Generic "prayer": നമസ്കാരം vs നിസ്കാരം.** The translation uses നമസ്കാരം consistently in all 22 occurrences. The traditional Sunni (Samastha) audience says നിസ്കാരം, and the prayer names chosen (സുബ്ഹി, ളുഹർ) belong to that register. Both forms are correct. The owner or a native speaker should decide which audience to target.
2. **ض/ظ transliteration is inconsistent.**
   - ളുഹർ and ളുഹാ use the Kerala ള convention.
   - റമദാൻ, ഈദുൽ അദ്ഹ and അയ്യാമുൽ ബീദ് use ദ for the same letter (റമളാൻ / അള്ഹാ / ബീള് in the ള system).
   - The translator's notes say റമദാൻ came from the brief, so I changed nothing.
   - A native reviewer should choose one system.
3. **Duha ളുഹാ vs ദുഹാ.** The two forms are visually close to ളുഹർ (Dhuhr), one vowel sign apart, in the same list.
4. **Asr "Standard" = സാധാരണ.** It means "ordinary/usual". That is acceptable, but a reviewer may prefer a "majority" sense (as Arabic الجمهور) or സ്റ്റാൻഡേർഡ്.
5. **Mab'ath an-Nabi = നബിയുടെ മബ്അസ്.** This is a transliteration. The Kerala Shia community is very small, so I cannot verify the usage.
6. **Tasu'a താസൂആ and Tashriq തശ്‌രീഖ്.** I cannot judge how familiar lay readers are with these.
7. **Eid: formal ഈദുൽ ഫിത്ർ / ഈദുൽ അദ്ഹ vs colloquial ചെറിയ പെരുന്നാൾ / ബലി പെരുന്നാൾ.** The formal names are correct. The colloquial ones may read more naturally in Kerala.
8. **Fiqh wording.**
   - "discouraged" is rendered അഭികാമ്യമല്ല; the fiqh term would be കറാഹത്ത്.
   - "forbidden" is rendered നിഷിദ്ധം; the fiqh term would be ഹറാം.
   - The neutral choices are faithful. Whether a fiqh label is preferred is the owner's call.
9. **Moon phases.**
   - New Moon is പുതുചന്ദ്രൻ, a calque. The translator avoided അമാവാസി on purpose.
   - Full Moon is പൂർണചന്ദ്രൻ / പൂർണം; the alternative is പൗർണമി.
   - Gibbous is ഗിബ്ബസ്, a loan word.
10. **Watch countdown abbreviations `%1$lldമ %2$lldമി` / `%lldമി`.** മ and മി for hour and minute are not an established standard. They are also not spaced, unlike the full മിനിറ്റ് used elsewhere. Their legibility on a watch needs a native check.
11. **Hijri calendar variants Civil = സിവിൽ and Tabular = ടാബുലർ.** These are loan words, and I do not know an established Malayalam term.
12. **Apple UI names.** Login Items, System Settings paths, Dynamic Island, Watch Settings and Live Activity (ലൈവ് ആക്റ്റിവിറ്റി) are kept in Latin script or as phonetic loans. I could not verify whether Apple ships Malayalam UI wording.
13. **Case suffixes hyphenated onto placeholders** (`%@-ന്`, `%@-ൽ നിന്ന്`, `Iqamah-നെക്കുറിച്ച്`). They are correct, but they read stiffly when the value ends in "AM/PM" or in a Malayalam vowel.
14. **Evening = സന്ധ്യ.** The alternative is വൈകുന്നേരം.
15. **Astronomy terms.**
    - ക്രാന്തിവൃത്തം for ecliptic.
    - പ്രകാശ കമാനം / ദർശന കമാനം for arc of light / arc of vision.
    - ഫോട്ടോമെട്രിക്.
    - "ഇന്ത്യൻ ജ്യോതിശാസ്ത്ര എഫെമെറിസ്" translates a publication's proper name, which might better stay "Indian Astronomical Ephemeris".
16. **Compass abbreviations** വ/തെ/കി/പ and വ.കി/വ.പ/തെ.കി/തെ.പ, plus the surname Yallop = യാലോപ്പ്.
17. **Minor abbreviation consistency.** "കി.മീ.-ൽ" (move alert) vs "കി.മീ" without the final period (watch Qibla distance). Both are acceptable.

## Translator's glossary choices

I agree with every term choice:
- സുബ്ഹി, ളുഹർ, അസർ, മഗ്‌രിബ്, ഇശാ, ളുഹാ, തഹജ്ജുദ്
- ബാങ്ക്, അത്താഴം, നോമ്പുതുറ, ഖിബ്‌ല, ഹിജ്‌റ
- മാസപ്പിറവി for Hilal/moon-sighting (idiomatic and better than a bare ഹിലാൽ)
- ബറാഅത്ത് രാവ്, മക്കത്തുൽ മുകർറമ, മുസല്ല, ശാഫിഈ/ഹമ്പലി
- Latin "Iqamah"

The disagreements are about gate safety of the alternatives only, and are written to `glossary-fixes.json`:

| term | change | reason |
|---|---|---|
| duha | drop alt ദുഹ | It is a substring of the Dhuhr alt ദുഹർ, so a Dhuhr string would satisfy the Duha term. |
| crescent | drop alt പിറ | It is a substring of common unrelated words (പിറന്നാൾ, പിറകിൽ), which would let a missing term pass the gate. |
| isha | drop alt ഇശ | It is an over-broad two-letter stem. |

A simulation of the glossary gate shows that every current string still passes without these alternatives.

I also record the ض/ظ inconsistency from item 2 above as a glossary-level question for the native reviewer.

## After my verdicts: translator's NOTES.md

I read NOTES.md only after writing the verdicts above.
- **Doubts the translator flagged that I agree with:** Odeh (fixed to ഓദെ), the moon-phase labels (partly fixed), the watch abbreviations, നിസ്കാരം vs നമസ്കാരം, and Standard = സാധാരണ.
- **Problems the translator did not flag:** the Duha subtitle meaning Fajr, the broken grammar in "Unmute all adhaan", "Mute this prayer", the ARCL/ARCV mislabel, and ക്ഷയം.
