# Pashto (ps) independent review

Reviewer: Claude Opus 5.5 (a different model from the translator). I am not a native speaker. Pashto is low-resource, so this review only flags what I can defend from grammar, dictionary meaning and Islamic terminology. Anything regional or idiomatic goes under COULD-NOT-JUDGE.

## Verdict: needs fixes (small)

On the whole the translation is careful. Gender and number agreement is mostly right: the infinitive takes plural agreement in `روژه نیول حرام دي`, and `کمېدونکې محدبه سپوږمۍ` and `کمېدونکی هلال` agree. The fiqh wording is faithful (حرام for fasting on Eid, مکروه for fasting Friday or Saturday alone). The Afghan prayer and Eid names are used, and the Sunni/Shia framing is neutral. Placeholders, the LRM before signed numbers, the flipped → arrows and the kept › all follow WAVE_PROCEDURE. Mirrored keys are given once under their source catalog, as the procedure says.

- Entries reviewed: 431 (398 unique plus 33 mirrors)
- MUST-FIX: 4 (3 for the "optical aid" meaning error, 1 for a gender agreement error)
- SHOULD-IMPROVE, applied in fixes.json: 9
- COULD-NOT-JUDGE: 16
- fixes.json holds 13 entries. glossary-fixes.json changes 1 term (live-activity).

## MUST-FIX

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Optical aid` | iqamah | Optical aid | نظري مرسته | نظري means "theoretical", so this reads as "theoretical help". "Optical" here means binoculars or a telescope. | دوربین |
| `Optical aid needed` | iqamah | Optical aid needed | نظري مرستې ته اړتیا ده | Same error | دوربین ته اړتیا ده |
| `hilal.visibility.C` | IqamahCore | May need optical aid | کېدای شي نظري مرستې ته اړتیا وي | Same error | کېدای شي دوربین ته اړتیا وي |
| `Live Activity (Dynamic Island)` | iqamah | Live Activity (Dynamic Island) | ژوندۍ فعالیت (Dynamic Island) | فعالیت is masculine (an Arabic loan in -at, like حکومت and وخت). ژوندۍ is the feminine form and does not agree. | ژوندی فعالیت (Dynamic Island) |

## SHOULD-IMPROVE (all applied in fixes.json)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `e.g. 1:30 PM` | iqamah | e.g. 1:30 PM | لکه 1:30 ماسپښین | ماسپښین is also the common name of the Dhuhr prayer, which is confusing in a prayer app. The system's ps time format shows the CLDR PM marker غ.و. (غرمې وروسته), so the example should match what users actually see. | لکه 1:30 غ.و. |
| `adhaan.name.silent` | IqamahCore | Silent | غلی | غلی describes a quiet person ("silent, still"). The sound option means "no sound". | بې غږه |
| `adhaan.name.tone_breeze` | IqamahCore | Gentle Breeze | نرمه نسیم | نسیم is masculine, so the feminine نرمه does not agree. The native Pashto word for breeze, وږمه (feminine), fits better. | نرمه وږمه |
| `error.invalidAdjustment` | IqamahCore | …outside allowed range… | …له روا حد څخه بهر دی… | روا/ناروا carries the religious sense "permissible/forbidden" (halal). An app about prayer should not call a numeric range روا. | …له مجاز حد څخه بهر دی… (rest unchanged) |
| `from %@` | iqamah | from %@ | له %@ | The circumposition is incomplete. With a bare city name it reads as unfinished. | له %@ څخه |
| `qiblah.panel.from` | iqamah | From | له | A bare preposition cannot stand alone as an uppercase panel label. In VoiceOver it gives "له: کابل". | مبدأ |
| `qiblah.panel.to` | iqamah | To | ته | A bare postposition used as a label gives "ته: مکه مکرمه". | مقصد |
| `settings.language.reportIssue` | iqamah | Report a translation issue | د ژباړې ستونزه راپور کړئ | "راپور کړئ" is a calque. The idiom is "د … راپور ورکړئ". | د ژباړې د ستونزې راپور ورکړئ |
| `sunnah.duha.subtitle` | iqamah | Morning Prayer | د سهار نفل | سهار is this app's name for Fajr, so the line reads as "Fajr's nafl". The translator flagged this too. Duha is prayed after sunrise. | د لمر راختو وروسته نفل |

## COULD-NOT-JUDGE (for a future native reviewer)

| key / term | current | question |
|---|---|---|
| dhuhr (`prayer.dhuhr`, `widget.prayer.dhuhrShort`) | غرمه | I lean towards **ماسپښین**. As far as I know it is the usual written Afghan name too (prayer timetables, "د ماسپښین لمونځ"), not only Pakistani usage. Both are attested, so I left it unchanged. If it is changed, update the glossary at the same time. The PM example no longer uses ماسپښین either way. |
| asr | مازیګر | Spelling: مازدیګر is the more etymological/literary form. Both are common. |
| duha | چاښت | Is the Pashto spelling څاښت preferred over the Dari-influenced چاښت? |
| `Civil` (Hijri calendar option) | مدني | مدني can also read as "Medinan", which is ambiguous in an Islamic calendar picker. Possible alternatives: حسابي (arithmetical) or ملکي. |
| `تعدیل` family (Adjustments, Adj, adjustment strings) | تعدیل / تعدیلات | Native سمون (plural سمونونه) may sound more natural for per-prayer minute adjustments. تعدیلات is an Arabic broken plural. |
| `Iftar lead time` / `Suhoor lead time` | د افطار مخکې یادونه | Standard grammar wants له/تر … مخکې. د … مخکې is common in speech, so I left it. |
| plural-exempt minute strings (`Iftar lead time`, `prayerRow.a11y.adjusted`, notifications) | %lld دقیقې | "1 دقیقې" is wrong for n=1. Fixing it needs a plural group, which changes the structure, so it is out of scope for this review. |
| watch/complication abbreviations | دق, س, کم (km) | No standard Pashto abbreviation exists. کم also means "less". Consider کیلومتره or keeping "km". |
| Mute family | غږ بندول / غږ پرانیستل | Is "open the sound" natural for unmute? Possible alternatives: غږ چالانول, or بې غږه کول for mute. |
| `Sunnah Times, collapsed/expanded` | ټول شوي / غځېدلي | ټول is ambiguous with "all". Possible alternative: پټ شوي / ښکاره شوي. |
| moon phases | لومړۍ څلورمه, محدبه سپوږمۍ | These are scholarly calques. Would native readers prefer ربع اول / ربع اخر? |
| `Step %lld of %lld` | ګام %1$lld له %2$lld | Word order is calqued from English. |
| laylat-al-baraah | شب برات | It is the Persian phrase, though widely used by Afghans. Would د برات شپه be better? |
| asr-standard | معیاري | Lay users may not see that this means the majority (جمهور) method. |
| `Shia tradition: commemoration day` | د شیعه ګانو په دود | The tone seems acceptable. Possible alternative: د شیعه مذهب له مخې. |
| astronomy long strings (S-curve, Yallop, Odeh, HMNAO) | ایکلیپټیک, عرض البلد … | Pashto astronomy terminology is thin. The meaning is preserved, but a native reviewer should check the fluency. |

## Glossary choices

I agree with the translator's terms except the following:

- **live-activity**: ژوندۍ فعالیت → **ژوندی فعالیت** (masculine agreement). The change is in glossary-fixes.json.
- **dhuhr**: I prefer ماسپښین. Because I am not certain, I did not file a glossary change (see COULD-NOT-JUDGE).
- **duha**: the spelling چاښت vs څاښت needs native confirmation.
- I agree with the rest: سهار, ماښام, ماسخوتن, اختر/کوچنی اختر/لوی اختر, سحرۍ, قبله, اذان, هلال, ایام البیض and the method names.

## Translator's flagged doubts (read after forming verdicts)

The translator's NOTES.md flagged the same doubts I found independently: Dhuhr, the Duha subtitle, the PM marker, the To/From labels, the "1 دقیقې" case and the Mute family. We differ on Dhuhr, where the NOTES call ماسپښین Pakistani usage and I believe it is standard in Afghanistan as well. NOTES.md did not flag the two errors I classed as MUST-FIX: نظري ("theoretical") and the feminine ژوندۍ. It listed live-activity as uncertain only because no Apple term exists.
