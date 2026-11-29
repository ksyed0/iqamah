# Urdu (ur) independent review

I reviewed this as a different model from the translator. I was not a native speaker, and no native speaker took part.

**Verdict: needs fixes.** The translation is good overall. The religious terms are right and the fiqh framing is respectful. The Apple terms are faithful; I checked them against the Urdu resources in the iOS 27.2 simulator. Placeholders and plurals are intact, and the RTL arrow handling is correct. The problems are 2 grammar or meaning errors and a set of consistency and naturalness fixes.

**Counts:** 431 entries reviewed, plus 33 mirrors (watch, Live Activity and widget copies are checked through their source keys).
- Must-fix: 2
- Should-improve: 18 (all applied in `fixes.json`)
- Could-not-judge: 14

`fixes.json` changes 20 keys. Each key sits under its source catalog only, so the apply step writes the mirror copies. A scratch check compared every changed node with `translations.json`:
- same structure
- same placeholder multiset
- state `translated`

Every rewrite keeps its required glossary term (ہلال, رویت ہلال, قبلہ, Iqamah, ISNA, کراچی).

## Must-fix

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Uses crescent width W … Validated against 737 ICOP observations …` | iqamah | Validated against 737 ICOP observations | 737 ICOP مشاہدات کے خلاف جانچا گیا | "کے خلاف" is a calque of "against" and means "in opposition to". The sentence says the criterion was tested *contrary to* the observations, which is the opposite of the meaning. It also used رؤیت with hamza (see below). | …قوس رویت ARCV… 737 ICOP مشاہدات سے پرکھا گیا۔ … |
| `hilal.share.text` | iqamah | … · %2$@ of globe easily visible · … | دنیا کے %2$@ حصے میں آسانی سے نظر آنے والا | The participle has no noun and no predicate, so the line breaks off in the middle ("…in X% of the world, the easily visible"). | رویت ہلال · %1$@ · دنیا کے %2$@ حصے میں ہلال آسانی سے نظر آ سکتا ہے · بذریعہ Iqamah |

## Should-improve (all applied)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Uses arc of light ARCL and ARCV …` | iqamah | arc of vision | قوس رؤیت | Spelling is inconsistent: رؤیت with hamza here, رویت everywhere else (glossary, Hilal Watch). | قوس رویت |
| `hilal.sighting.arcv` | iqamah | Arc of Vision | قوس رؤیت | Same as above. | قوس رویت |
| `Tap to set adhaan for %@` | iqamah | Tap to set adhaan for %@ | %@ کے لیے اذان مقرر کرنے کے لیے ٹیپ کریں | "کے لیے" appears twice, which is clumsy. | %@ کی اذان مقرر کرنے کے لیے ٹیپ کریں |
| `Mute this prayer` | iqamah | Mute this prayer | اس نماز کو میوٹ کریں | Literally "mute the prayer". It reads oddly, even irreverently, in Urdu. The button mutes the sound. | اس نماز کی آواز میوٹ کریں |
| `Unmute this prayer` | iqamah | Unmute this prayer | اس نماز کو اَن میوٹ کریں | Same as above. | اس نماز کی آواز اَن میوٹ کریں |
| `Prayer mat facing Qiblah direction` | iqamah | Prayer mat facing Qiblah direction | جائے نماز، قبلہ کی سمت کی طرف | Machine-literal: "سمت کی طرف" is redundant. The idiomatic form is قبلہ رخ. | قبلہ رخ جائے نماز |
| `Tomorrow · %@` | iqamah | Tomorrow · %@ | کل · %@ | Bare کل means both "yesterday" and "tomorrow". CLDR/Foundation `ur` gives آئندہ کل for named "tomorrow" (checked with RelativeDateTimeFormatter). | آئندہ کل · %@ |
| `Optical aid` | iqamah | Optical aid | بصری مدد | "بصری مدد" means "visual aid" in general. Category C means binoculars or a telescope, and the three C labels did not match each other. دوربین is the everyday word for both. | دوربین سے |
| `Optical aid needed` | iqamah | Optical aid needed | بصری آلے کی مدد درکار | Same as above. | دوربین درکار |
| `hilal.visibility.C` | IqamahCore | May need optical aid | بصری آلے کی ضرورت پڑ سکتی ہے | Same as above. | دوربین کی ضرورت پڑ سکتی ہے |
| `Auto-detect if I move > 25 km` | iqamah (mirrored to watch) | Auto-detect if I move > 25 km | اگر میں 25 کلومیٹر سے زیادہ دور جاؤں تو خودکار طور پر معلوم کریں | It is a full conditional sentence (~60 chars) for a toggle title, and it is mirrored to the watch. | 25 کلومیٹر سے زیادہ دور جانے پر خودکار شناخت |
| `Appearance` | iqamah | Appearance | ظاہری شکل | Apple's Urdu "Appearance" is شکل (26 of 26 occurrences in the iOS runtime). | شکل |
| `calc.method.isna.name` | IqamahCore | Islamic Society of North America (ISNA) | اسلامک سوسائٹی آف شمالی امریکا (ISNA) | A hybrid: transliterated "آف" joined to the Urdu "شمالی امریکا". Urdu press uses the transliterated name. | اسلامک سوسائٹی آف نارتھ امریکا (ISNA) |
| `calc.method.karachi.name` | IqamahCore | University of Islamic Sciences, Karachi | جامعہ علوم اسلامیہ، کراچی | The institution's own name is جامعۃ العلوم الاسلامیہ (Binori Town). | جامعۃ العلوم الاسلامیہ، کراچی |
| `error.locationServicesDenied` | IqamahCore | …enable location services in System Settings > … > Location Services. | …لوکیشن کی خدمات میں لوکیشن سروسز فعال کریں۔ | One sentence uses two names for the same Apple feature. Apple's term is لوکیشن کی خدمات (32 of 32). | …← لوکیشن کی خدمات میں جا کر انہیں فعال کریں۔ |
| `error.locationServicesRestricted` | IqamahCore | Location services are restricted… | لوکیشن سروسز محدود ہیں | Use Apple's term (see above). | لوکیشن کی خدمات محدود ہیں |
| `error.recovery.locationRestricted` | IqamahCore | …to enable location services. | لوکیشن سروسز فعال کرنے… | Use Apple's term (see above). | لوکیشن کی خدمات فعال کرنے… |
| `error.invalidQiblahAngle` | IqamahCore | Invalid Qibla angle: %@° | غلط قبلہ زاویہ: %@° | Missing possessive, so it reads "wrong-Qibla angle". | قبلہ کا غلط زاویہ: %@° (…) |

## Checked and fine (deliberately not changed)

- **Dismiss → برطرف کریں.** In general Urdu this means "dismiss from a job". Apple's Urdu still uses it: بر طرف کریں / برطرف کریں, 157 occurrences. It is kept for Apple fidelity.
- **Beta → بیٹا.** It is a homograph of "son". Apple's Urdu uses it for Beta (8 occurrences), so it is kept. See could-not-judge.
- **Settings → سیٹنگ**, **General → عام**, **Privacy & Security → رازداری اور تحفظ** are Apple's own strings. The same holds for **Done → ہو گیا**, **About → تعارف**, **Haptics → ہیپٹک** and **Live Activities → لائیو سرگرمیاں**.
- **Device (ڈیوائس) is masculine** in Apple Urdu (دوسرے ڈیوائس: 262 occurrences), so «دوسرے ڈیوائس پر» is correct.
- **Gender agreement** is right throughout: اذان and نماز are feminine (چل رہی ہے, اگلی), and لائیو سرگرمی is feminine (دکھاتی ہے).
- **Religious terms:**
  - fasting on Eid is حرام
  - singling out Friday or Saturday is پسندیدہ نہیں (soft but correct)
  - شوال کے 6 روزے, یوم عرفہ, عاشورہ (9 اور 10 محرم), تاسوعا, ایام تشریق, ایام بیض, شب برات and بعثت نبوی are all correct
  - the Sunni/Shia captions are neutral
- **Plurals:** Urdu has one/other. منٹ and دن do not inflect, and both forms keep `%arg`, so the sign is preserved.
- **Signed VoiceOver strings without LRM** (`%@ adjustment: %lld minutes`, `Current adjustment…`, `prayerRow.a11y.adjusted`) are spoken only, so there is no visual bidi risk.
- **AM/PM:** `ur` DateFormatter output is Latin AM/PM, so «مثلاً 1:30 PM» is right.
- **Arrows:** → becomes ← in sequences and paths, and › is kept because it is Bidi-mirrored. The Qibla left/right instructions are not flipped. This is correct.

## Could not judge (for a future native reviewer)

1. **Sunnah Times → «سنت نمازوں کے اوقات»** (also Show Sunnah Times, the collapsed/expanded labels, and the watch "Sunnah" → سنت). In Pakistani Hanafi usage, «سنت نمازیں» most often means the sunnah rak'ahs that go with the fard prayers. Tahajjud and Chasht are usually called نفل/نوافل, so «نفل نمازوں کے اوقات» may be clearer. Changing it is a framing decision, and the `sunnah` glossary term would need نفل/نوافل as an alt.
2. **Compass abbreviations** ش / ج / مش / مغ and the NBSP pairs (ش مش …). No established Urdu convention exists. Apple shows Latin N/E/S/W or full words (شمال، مشرق). The pairs also appear inside «%2$@ کی طرف %1$.0f° رخ کریں» on the watch.
3. **`complication.countdown.hoursMinutes` «گھ».** Foundation `ur` has no hour abbreviation: abbreviated, brief and short all give «2 گھنٹے اور 14 منٹ». So «گھ» is invented and probably not understood. A native speaker should choose between «گھنٹے» (longer) and another compact form.
4. **Waxing/Waning Gibbous «…تقریباً پورا چاند».** This is a paraphrase. Apple's Urdu has «گھٹتا ہوا نیم بریں چاند» (1 occurrence), but I am not sure «نیم بریں» is understood. «محدب» is the technical alternative.
5. **«عالمی رویت», «ہلال کی عالمی رویت», «رویت کا پیمانہ»** for "visibility". رویت means sighting, and in Pakistan it suggests the official ruet; «مرئیت» or «نظر آنے کا امکان» may be more exact for a computed map.
6. **Civil «سول» / Tabular «جدولی»** (Hijri calendar variants). «حسابی» is a possible alternative for Civil.
7. **macOS System Settings path** «سسٹم سیٹنگ ← عام ← لاگ اِن آئٹمز». It is built from iOS terms, and macOS Urdu is unverified. "Login Items" has no Apple Urdu string.
8. **From / To «آغاز / منزل»** labels in the Qiblah panel.
9. **«شیعہ روایت کے مطابق: یادگاری دن»** (Tasu'a). Shia readers may expect wording tied to mourning (عزاداری). This needs a Shia reader.
10. **«بیٹا»** for Beta. It matches Apple but is a homograph of "son"; «آزمائشی» is the alternative if the owner prefers clarity to Apple fidelity.
11. **`moveAlert.currentLocationFallback`** «موجودہ لوکیشن». Inserted into the sentence it reads "you are in current location". This is acceptable but stiff.
12. **«معیاری»** for the Asr "Standard" method on the watch, which has no school gloss.
13. **Watch «نماز پر ہیپٹک»** (Prayer haptics). It follows the Apple pattern «کامیاب توثیق پر ہیپٹک», but «نماز کے ہیپٹک» may read better.
14. **Bidi pass on device** for the LRM-bearing strings:
    - ‎2°×2°, ‎60°, ‎-90
    - ‎3072 × 2304
    - the V = ARCV − f(W)‎ formula
    - Hijri offset ‎%1$@%2$lld

## Glossary

I agree with the translator's term choices: فجر، طلوع آفتاب، ظہر، عصر، مغرب، عشاء، تہجد، چاشت، قبلہ، اذان، سحری، افطار، رویت ہلال، ہجری، ایام بیض، عرفہ، شب برات، بعثت، ذی الحجہ، رابطہ عالم اسلامی، ام القریٰ، جعفری، حنفی/شافعی/مالکی/حنبلی، شیعہ، سنی, and the Latin brand "Iqamah".

There is one change, in `glossary-fixes.json`:
- **`calc-isna`:** «اسلامک سوسائٹی آف شمالی امریکا» becomes «اسلامک سوسائٹی آف نارتھ امریکا» (alt ISNA). The old form was a hybrid, as above.

Two items are notes only, not changes:
- **`sunnah`:** see could-not-judge 1. If the owner chooses نوافل, add «نفل» and «نوافل» as alts.
- **`calc-karachi`:** the term کراچی is unchanged. Only the full name was corrected.
