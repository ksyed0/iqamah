# Persian (fa, Iran) independent review

**Verdict: needs fixes.** The translation is good overall: idiomatic, consistent and respectful, with correct fiqh terms (مکروه, حرام, مستحبی, نافله), correct Hijri, Eid and Shia/Sunni framing, all placeholders intact and sound bidi handling. One systemic must-fix (the Fajr prayer name), one grammar must-fix, and a set of polish items.

Counts: entries reviewed 431 (mirrors excluded). MUST-FIX **2**, SHOULD-IMPROVE **26**, so **28 entries** are in `fixes.json`. COULD-NOT-JUDGE **14**. Glossary change: 1 (`fajr`, see `glossary-fixes.json`).

Placeholder sets were checked by script for every fix (no count or type change). Plural nodes were left unchanged: fa uses one/other with identical forms and `%arg` kept, which is correct.

## MUST-FIX

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `prayer.fajr` | Core | Fajr | اذان صبح | «اذان صبح» names the *call* (as in Iranian timetables), not the prayer. It is also inconsistent with the bare ظهر/عصر/مغرب/عشاء. The value is substituted into adhaan templates and doubles up: «اذان اذان صبح: …» (`Adhaan for %@: %@…`), «بی‌صدا کردن اذان اذان صبح» (`Mute %@ adhaan`), «فعال‌سازی صدای اذان اذان صبح», «انتخاب اذان برای اذان صبح», «اذانی برای اذان صبح تنظیم نشده است», «برای تنظیم اذان اذان صبح…», and «کاهش اذان صبح به اندازهٔ 1 دقیقه». | صبح |
| `error.invalidQiblahAngle` | Core | Invalid Qibla angle: %@° (must be 0-360) | زاویهٔ قبلهٔ نامعتبر: … | The ezafe chain attaches «نامعتبر» to «قبله» ("angle of the invalid Qibla"). | زاویهٔ نامعتبر قبله: %@° (باید از 0 تا 360 باشد) |

Notes on the Fajr fix:
- «اذان صبح» remains correct where the adhan itself is meant: `adhaan.name.fajrRecording` «اذان صبح %@», and «اذان صبح ساعت %2$@» in the suhoor notification. Those are unchanged.
- `notification.prayerTime.body` «وقت %@ فرا رسیده است» now reads «وقت صبح فرا رسیده است». That is acceptable, but «وقت نماز %@» was not used because the same loop can post Sunrise (giving «وقت نماز طلوع آفتاب»).

## SHOULD-IMPROVE (all applied in fixes.json)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `About Iqamah`, `menu.about` | app | About Iqamah | درباره Iqamah | Missing ezafe, inconsistent with «دربارهٔ رؤیت هلال» | دربارهٔ Iqamah |
| `Adhaan muted — tap to unmute` | app | | …برای پخش دوباره ضربه بزنید | «پخش دوباره» means "replay", not "unmute" | اذان بی‌صدا است — برای فعال‌سازی صدا ضربه بزنید |
| `Unmute all adhaan sounds` | app | | فعال کردن صدای… | Inconsistent with the other unmute strings («فعال‌سازی») | فعال‌سازی صدای همهٔ اذان‌ها |
| `Asr Method` | app | Asr Method | روش عصر | Reads as "the Asr way"; Arabic was fixed the same way | روش محاسبهٔ عصر |
| `Decrease %@ by 1 minute` / `Increase …` | app | | کاهش %@ به اندازهٔ 1 دقیقه | "Decrease Fajr" is odd; match the VoiceOver twins | کاهش / افزایش زمان %@ به اندازهٔ 1 دقیقه |
| `Export Hilal Map` | app | | برون‌بری نقشهٔ هلال | «برون‌بری» is an Academy coinage few users know | خروجی گرفتن از نقشهٔ هلال |
| `Her Majesty's Nautical Almanac Office…` | app | Her Majesty's | …اعلیحضرت | «اعلیحضرت» is the king's title; a queen is «علیاحضرت» | same text with علیاحضرت |
| `Iftar at` | app | Iftar at | افطار در | Calque «در» + time; a label before a time | وقت افطار |
| `Sunrise at %@` | app | | طلوع آفتاب در %@ | "at <time>" is «ساعت» in Persian, and the translation already uses ساعت in `at %@ · %@` and the notifications | طلوع آفتاب ساعت %@ |
| `prayerRow.a11y.atTime` | app | %1$@ at %2$@ | %1$@ در %2$@ | same as above | %1$@ ساعت %2$@ |
| `until %@ at %@` | app | | تا %1$@ در %2$@ | same as above | تا %1$@ ساعت %2$@ |
| `%@ at %@` | WatchWidget (mirrored to Widget) | | %1$@ در %2$@ | same as above | %1$@ ساعت %2$@ |
| `Iftar lead time: %lld min` | app | | زمان پیش از افطار: … | "time before iftar" does not convey a reminder lead time | یادآوری پیش از افطار: %lld دقیقه |
| `Suhoor lead time: %lld min` | app | | زمان پیش از پایان سحری: … | same as above | یادآوری پیش از پایان سحری: %lld دقیقه |
| `Select Your Location` | app | | انتخاب موقعیت شما | Literal; a Persian title would be imperative or reflexive | موقعیت خود را انتخاب کنید |
| `until next` | app | | تا بعدی | Incomplete in Persian | تا نماز بعدی |
| `e.g. 1:30 PM` | app | | مثلاً 1:30 بعدازظهر | The fa_IR formatter's PM symbol is «ب.ظ.» (verified with DateFormatter), so the example should match what the app shows | مثلاً 1:30 ب.ظ. |
| `hilal.criterion.odeh` | app | Odeh | عودة | Arabic ة; Persian orthography writes the name «عوده» | عوده |
| `calc.method.tehran.name` | Core | | مؤسسه ژئوفیزیک… | Missing ezafe (the translation uses ـهٔ everywhere else) | مؤسسهٔ ژئوفیزیک دانشگاه تهران |
| `Approve in Login Items` | app | | تأیید در «موارد ورود» | **Apple ships no Persian macOS/iOS UI.** System Settings.app has no fa.lproj on this Mac (ar, he, tr and others are present), so a Persian user's System Settings is in English or another language and the Persian path names match nothing on screen. The comment says "keep the path as macOS names it". | تأیید در Login Items |
| `settings.launchAtLogin.approvalInfo` | app | | …تنظیمات سیستم ← عمومی ← موارد ورود… | same as above; Latin path kept as one LTR run with → unflipped | …لطفاً در System Settings → General → Login Items تأیید کنید. |
| `settings.launchAtLogin.error` | app | | same | same as above | …System Settings → General → Login Items را باز کنید. |
| `error.locationServicesDenied` | Core | | …تنظیمات سیستم ← حریم خصوصی و امنیت ← خدمات مکان… | same as above; the source's `>` is kept | …در System Settings > Privacy & Security > Location Services فعال کنید. |
| `error.recovery.locationDenied` | Core | | تنظیمات سیستم را باز کنید… | same as above. Starts with «لطفاً» so the paragraph does not start with a Latin letter | لطفاً System Settings را باز کنید، به Privacy & Security > Location Services بروید و… |

Of the 26 should-improve items, 24 have their own row. `About Iqamah`/`menu.about` and Decrease/Increase each count as two entries.

## COULD-NOT-JUDGE (for a native reviewer / owner)

1. **Compass letters:** ش/شر/ج/غ with ش‌شر, ش‌غ, ج‌شر, ج‌غ. «شر» for East is unusual. Alternatives are full words (شمال, شرق) or the خاور/باختر letters. A native designer should pick.
2. **«تعدیل» for "adjustment"** across all adjustment strings is consistent and understandable. Iranian prayer apps also use «تنظیم دستی» / «تصحیح».
3. **Asr «استاندارد»** vs «جمهور» (the ar choice). «استاندارد» is clearer to lay users, and the full label lists the three schools.
4. **Laylat al-Bara'ah «شب برات»:** in Iran «نیمهٔ شعبان» is far more common. «شب برات» is known (and is the South-Asian name). The 15 شعبان in the label carries the meaning either way.
5. **MWL name:** «رابطه العالم الاسلامی» (Arabic name, used in Iranian media) vs «رابطهٔ جهان اسلام».
6. **«احدب فزاینده / کاهنده»** and «تربیع اول/آخر» are correct astronomy terms, but not everyday words.
7. **`Calc'd` «محاسبه‌شده»** in a "keep very short" column; check the width on device.
8. **Watch `%@: %@%lldm`** spells out «دقیقه». It fits in my estimate, but the complication uses «د». Pick one style after a device check.
9. **`Done` «تمام»** vs «انجام شد» / «تأیید»: both are in use.
10. **Live Activity «فعالیت زنده»:** Apple has no Persian name (no fa UI), so any wording is the app's own. Fine as is.
11. **Ordinals «29ام» / «غروب 29ام»:** acceptable with ASCII digits. «شب 29ام» may suit the Hilal sense better.
12. **Bidi device pass in fa-IR:** the LRM before `%1$@%2$lld` and `-90`, the Latin System Settings runs, and the HMNAO parenthesis. Foundation's fa `%lld` output already carries its own LRM + U+2212 (`‎−۲`), so signed counts should render correctly.
13. **«امشب رؤیت هلال»** (main.hilalWatchTonight) is a fragment. It is OK as a subtitle; «امشب: رؤیت هلال» is an option.
14. **Tasu'a caption «روز یادبود در سنت شیعه»:** faithful to the source. A Shia reader may expect «سوگواری» (mourning). This is an owner/scholar call.

## Glossary view (only where I disagree)

- **fajr:** term «اذان صبح» → **«صبح»**, alts «اذان صبح», «نماز صبح», «فجر» (glossary-fixes.json). Reason: see must-fix 1. The bare form parallels the other four prayer names. «اذان صبح» stays valid wherever the call itself is meant, and is still matched as a substring.
- All other terms agree: «عشاء», «ضحی/چاشت», «تهجد/نماز شب», «اوقات نافله», «رؤیت هلال», «هجری قمری» (a good catch for Iran), «عید قربان», «ایام‌البیض», «تشریق», «تاسوعا/عاشورا», «مبعث», «اهل سنت», «Iqamah» Latin.

## Translator's flagged doubts (read after forming the verdicts)

I agree with NOTES.md on everything except Fajr, which the translator chose deliberately from Iranian timetables but without checking the composed adhaan templates. On the System Settings paths, the translator's doubt is confirmed: there is no Persian Apple UI, so Latin paths are used.
