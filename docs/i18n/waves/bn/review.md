# Bengali (bn) independent review

Reviewer: a different model from the translator, working as a careful Bengali linguist with knowledge of Islamic terms. This is **not** a native review.
Scope: all 431 translatable entries in the 6 catalogs, checked against `work.json`, `translations.json`, `glossary.json`, `docs/i18n/glossary.md` and the Arabic pilot lessons. The 33 mirror entries are copies of their source keys, and none of their source keys changed. `NOTES.md` was read only after the verdicts below were formed.

## Verdict: needs fixes (small)

The translation is good. Its register is consistent (polite আপনি, imperative ending in -ন) and it uses Bangladesh Islamic vocabulary (নামাজ, রোজা, আজান, সাহরি, ইফতার, ফজর/যোহর/আসর/মাগরিব/এশা, চাশত, শবে বরাত, জিলহজ, মহররম). Placeholders are intact: positional reordering is correct in `Step %lld of %lld`, in the move alerts and in `%@: %@%lldm`. Both plural forms (one, other) are given, and the ASCII digit policy is followed. Nothing is offensive and nothing is doctrinally wrong. The fixes are about meaning: one Bengali word for "reminder" really means "remembrance", one string uses a meaningless loanword ("triggers") for the user-facing idea, and a few labels read like literal machine output.

| Count | |
|---|---|
| MUST-FIX | 2 rows (2 keys) |
| SHOULD-IMPROVE | 17 rows (19 keys) |
| Total keys changed in `fixes.json` | 21 |
| COULD-NOT-JUDGE | 12 |
| Glossary changes | none (`glossary-fixes.json` not written) |

Every changed value was checked by script before writing: the placeholder multiset is unchanged, and every `glossary_terms` id of the key still matches as a substring of the term or an alt.

## MUST-FIX

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Configure triggers + reminders on iPhone or Mac` | IqamahWatch | Configure triggers + reminders on iPhone or Mac | ট্রিগার ও স্মরণ iPhone বা Mac থেকে কনফিগার করুন | "ট্রিগার" means nothing to users. The "triggers" are the fasting days and schedules, which the Arabic pilot also had to fix. "স্মরণ" means remembrance (it is also used for dhikr), not a reminder notification. | রোজার দিন ও রিমাইন্ডার iPhone বা Mac থেকে ঠিক করুন |
| `notification.fasting.suhoor.title` | IqamahCore | %@ Suhoor reminder | %@ সাহরির স্মরণ | It reads as "remembrance of Suhoor". It should say "reminder". | %@ সাহরির রিমাইন্ডার |

## SHOULD-IMPROVE (all applied in `fixes.json`)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Local Sighting` | iqamah | Local Sighting | স্থানীয় দর্শন | দর্শন first means "philosophy" or "audience/visit". It does not mean sighting the moon. | স্থানীয়ভাবে চাঁদ দেখা |
| `Mute this prayer` / `Unmute this prayer` | iqamah | Mute / Unmute this prayer | এই নামাজ (আন)মিউট করুন | "Mute the prayer" is odd and slightly disrespectful. What gets muted is the adhan of this prayer. This is a VoiceOver label, so length does not matter. | এই নামাজের আজান মিউট করুন / এই নামাজের আজান আনমিউট করুন |
| `Optical aid` | iqamah | Optical aid | অপটিক্যাল সহায়তা | A literal loan translation that ordinary users will not understand. The comment says the meaning is binoculars or a telescope, and দূরবিন covers both in everyday Bengali. | দূরবিন প্রয়োজন |
| `Optical aid needed` | iqamah | Optical aid needed | অপটিক্যাল সহায়তা প্রয়োজন | Same problem. | দেখতে দূরবিন প্রয়োজন |
| `hilal.visibility.C` | IqamahCore | May need optical aid | অপটিক্যাল সহায়তা লাগতে পারে | Same problem. | দূরবিন লাগতে পারে |
| `Good conditions` | iqamah | Good conditions | ভালো পরিস্থিতি | পরিস্থিতি means "situation/circumstances". Sky or atmospheric conditions are অবস্থা, and অনুকূল is the usual collocation. | অনুকূল অবস্থা |
| `hilal.visibility.B` | IqamahCore | Visible under good conditions | ভালো পরিস্থিতিতে দৃশ্যমান | Same problem. | অনুকূল অবস্থায় দৃশ্যমান |
| `Suhoor lead time: %lld min` | iqamah | Suhoor lead time: %lld min | সাহরির আগে: %lld মিনিট | "Before Suhoor" suggests the start of the meal. The lead time is counted to the **end** of Suhoor (see comment, and the banner `Suhoor ends`). | সাহরি শেষের আগে: %lld মিনিট |
| `notification.fasting.iftar.body` | IqamahCore | Iftar in %lld min | ইফতারের আর %lld মিনিট | The sentence is incomplete without বাকি ("…minutes left"). | ইফতারের আর %lld মিনিট বাকি |
| `notification.fasting.iftar.bodyWithTime` | IqamahCore | Iftar in %1$lld min — Maghrib at %2$@ | ইফতারের আর %1$lld মিনিট — মাগরিব %2$@ সময়ে | Same problem. | ইফতারের আর %1$lld মিনিট বাকি — মাগরিব %2$@ সময়ে |
| `Prayer haptics` | IqamahWatch | Prayer haptics | নামাজের হ্যাপটিক | Ordinary users do not know "হ্যাপটিক". The Arabic pilot made the same change ("vibration at prayer time"). | নামাজের সময় ভাইব্রেশন |
| `sunnah.duha.subtitle` | iqamah | Morning Prayer | সকালের নামাজ | Colloquially, "সকালের নামাজ" is easily taken to mean Fajr. Duha is the forenoon prayer. | পূর্বাহ্ণের নামাজ |
| `Sunni Sunnah fast` | iqamah | Sunni Sunnah fast | সুন্নিদের কাছে সুন্নত রোজা | "সুন্নিদের কাছে" literally means "near/with the Sunnis". The idiomatic way to say "according to the Sunni view" is "সুন্নি মতে". | সুন্নি মতে সুন্নত রোজা |
| `qiblah.panel.makkah` | iqamah | Makkah al-Mukarramah | মক্কা আল-মুকাররমা | The established Bengali honorific is "মক্কা মুকাররমা", without the Arabic article. | মক্কা মুকাররমা |
| `e.g. 1:30 PM` | iqamah | e.g. 1:30 PM | যেমন দুপুর 1:30 | The caption shows the 12-hour format. The bn locale's time formatter prints AM/PM, not দুপুর, so the example would not match the times on screen. | যেমন 1:30 PM |
| `moon.phase.fullMoon` / `popover.moon.full` | iqamah | Full Moon / Full | পূর্ণ চাঁদ / পূর্ণ | পূর্ণিমা is the standard Bengali word. It pairs with অমাবস্যা, which is already used for New Moon. It is also short, and bare "পূর্ণ" ("full") is unclear. | পূর্ণিমা / পূর্ণিমা |
| `Keep current` | iqamah | Keep current | বর্তমানটি রাখুন | "Keep the current one" is vague in an alert button. | বর্তমান শহর রাখুন |

## COULD-NOT-JUDGE (for a future native reviewer, not changed)

1. **"at <time>" rendered "%@ সময়ে"** (`Sunrise at %@`, `prayerRow.a11y.atTime`, `%@ at %@`, `at %@ · %@`, the Maghrib/Fajr notification tails). It is understandable but slightly literal. A native speaker may prefer "%@-এ" or "সূর্যোদয়: %@". It is consistent across keys, so it was left alone.
2. **Moon phases:** প্রথম/শেষ চতুর্থাংশ, or প্রথম/শেষ পাদ? Gibbous is rendered প্রায়-পূর্ণ চাঁদ. Crescent is rendered অর্ধচন্দ্র, which could be read as "half moon". বাঁকা চাঁদ is an alternative. The popover short forms প্রথম/শেষ are ambiguous ("first/last") taken out of context.
3. **Calculation method names** are partly transliterated and partly translated (মিশরীয় জেনারেল অথরিটি অব সার্ভে, ইউনিভার্সিটি অব ইসলামিক সায়েন্সেস, ইনস্টিটিউট অব জিওফিজিক্স, তেহরান বিশ্ববিদ্যালয়). The alternative is fully Bengali names such as মিশরীয় সাধারণ জরিপ কর্তৃপক্ষ. Both styles occur in Bengali media.
4. **Madhhab spellings:** শাফিঈ/মালিকি/হাম্বলি/হানাফি follow Bangla Academy rules, but BD religious print often has শাফেয়ী/মালেকী/হাম্বলী/হানাফী. The current alts cover them.
5. **Asr "Standard" = সাধারণ** ("general/ordinary"). It is fine with the school gloss, but the watch shows the bare word. Alternatives are প্রচলিত and জুমহুর.
6. **"Sunnah Times" = সুন্নত সময়.** Tahajjud and Duha are often called নফল নামাজ in BD, so নফল নামাজের সময় may be more accurate. The `sunnah` glossary term constrains this choice.
7. **Tasu'a (তাসুআ vs তাসুয়া) and Mab'ath (মাবআস আন-নবী):** there is no settled Bengali usage. Ask a Bengali Shia speaker.
8. **Hijri calendar options** Civil = সিভিল (transliterated) and Tabular = সারণিভিত্তিক.
9. **Astronomy texts** (S-curve, HMNAO, Yallop, Odeh): ক্রান্তিবৃত্ত, আলোকমিতিক, দৃষ্টিচাপ, আলোর চাপ, and "জ্যামিতিকভাবে সূর্য থেকে দূরে" for "geometrically elongated".
10. **`qiblah.panel.from` = শুরু** ("start") and **`qiblah.panel.bearing` = বেয়ারিং.** Possible alternatives are অবস্থান/যেখান থেকে and দিগংশ.
11. **Compass abbreviations** উ/দ/পূ/প and the hyphenated pairs: there is no standard set.
12. **`Dismiss` = বাদ দিন.** Android bn uses খারিজ করুন, and বন্ধ করুন is also possible.

## Translator's glossary choices

I agree with every term (BD conventions: ফজর, যোহর, আসর, মাগরিব, এশা, চাশত, কিবলা, আজান, সাহরি, ইফতার, রমজান, হিজরি, সুন্নত, সুন্নি, শিয়া, শবে বরাত, জিলহজ, মহররম, ঈদুল ফিতর, ঈদুল আজহা, কাবা, মক্কা). I have no term-level disagreement, so no `glossary-fixes.json` was written.

Two observations do not need a change:
- `crescent` = চাঁদ ("moon") is generic. Rule 7 warns against "moon" for Hilal. Here, though, the feature name keeps হিলাল, and the crescent strings say নতুন চাঁদ in context. The gate cannot tell the generic word from the specific one, so a native reviewer should watch this.
- `arafah` is stored in the genitive form (আরাফার). It works with the substring gate, and the alt আরাফা covers the base form.

The translator's NOTES.md (read last) flags the same uncertain areas as items 2, 3, 5, 7 and 9 above. I disagree with two of its stated choices: "দুপুর 1:30" for the AM/PM example, and "নামাজের হ্যাপটিক". Both are fixed. The "স্মরণ" = reminder problem was not flagged in NOTES.md.
