# Arabic pilot: translation notes (Task 15a)

Entries where the translator (Claude, Task 15a) was unsure about register, term choice or ambiguity.
Input for the independent review (Task 15b). Every `ar` leaf in every catalog is `needs_review`;
the full list is the generated [`../NEEDS_REVIEW.ar.md`](../NEEDS_REVIEW.ar.md).

## Decisions that apply everywhere

- **Brand:** the Latin "Iqamah" is kept everywhere (comments say "do not translate"; the home-screen name stays Latin; إقامة also means "residence", so «إنهاء إقامة» would be ambiguous). Strings are worded so they do not *start* with the Latin brand (a first strong Latin character would make the bidi paragraph LTR). Owner may switch to the logotype إقامة; the glossary accepts both.
- **Compass letters:** Arabic ش ج ق غ (N S E W) and شق شغ جق جغ (NE NW SE SW). `untranslatable.json` exempts `compass.*` only for Latin-script languages, so the gate requires Arabic letters.
- **Numerals:** only format specifiers produce numbers; literal digits in the English source (25 km, 29th, 15 Sha'ban, 3072 × 2304, 737) are kept as ASCII digits, never hard-coded Arabic-Indic.
- **Minutes abbreviation:** plural-exempt keys use the count-neutral د (min) and س (h); counted VoiceOver strings use full nouns with six plural forms.
- **Signed counts** (`%@ adjustment: %lld minutes`, `Current adjustment: %lld minutes`, `prayerRow.a11y.adjusted`): every plural form keeps the number, so the minus sign is never dropped.
- **"at <time>"** is rendered الساعة <time> consistently.
- **Arrows:** `→` in navigation/sequence strings is flipped to `←` (it is not Bidi-mirrored); `›` is Bidi-mirrored and kept; physical left/right in the Qibla turn hints are not flipped.
- **Apple terms** were taken from Apple's own Arabic resources on this Mac/simulator: إعدادات النظام، عام، عناصر تسجيل الدخول (macOS), الأنشطة المباشرة (iOS). Dynamic Island was not found on disk.
- **Uppercase-styled English** (CLOSE, STOP, NEXT, TIME FOR PRAYER): Arabic has no case; plain words are used.

## Entries

| catalog | key | English | Arabic | why unsure |
|---|---|---|---|---|
| IqamahCore | `asr.method.standard` | Standard (Shafi'i/Maliki/Hanbali) | الجمهور (الشافعي/المالكي/الحنبلي) | الجمهور (majority position) per glossary; many Arabic prayer apps label this method الشافعي or «المذاهب الثلاثة». Reviewer: is الجمهور understood by lay users? |
| IqamahCore | `calc.method.egypt.short` | Egyptian | الهيئة المصرية | Short form 'Egyptian' rendered الهيئة المصرية (the authority) rather than the bare adjective المصرية. |
| IqamahCore | `calc.method.isna.short` | ISNA | ISNA | Acronym ISNA kept (glossary rule 4). |
| IqamahCore | `calc.method.mwl.short` | MWL | MWL | Acronym MWL kept (glossary rule 4). Arabic users may expect رابطة العالم; kept Latin for the narrow status item/toolbar. |
| IqamahCore | `calc.recommendedFor` | Recommended for %@ | موصى به في %@ | 'Recommended for Canada' → موصى به في كندا (in, not for); the method is the implied subject (masc.). |
| IqamahCore | `notification.fasting.iftar.body` | Iftar in %lld min | الإفطار بعد %lld د | Count-neutral abbreviation د for minutes (plural-exempt rule). Unsure whether د is widely recognised in notifications; alternative is the full noun with plurals. |
| IqamahCore | `notification.fasting.iftar.bodyWithTime` | Iftar in %1$lld min — Maghrib at %2$@ | الإفطار بعد %1$lld د — المغرب الساعة %2$@ | As above (د); 'Maghrib at %@' → المغرب الساعة %@. |
| IqamahCore | `notification.fasting.suhoor.body` | Suhoor ends in %lld min | ينتهي السحور بعد %lld د | Count-neutral د as above. |
| IqamahCore | `notification.fasting.suhoor.bodyWithTime` | Suhoor ends in %1$lld min — Fajr at %2$@ | ينتهي السحور بعد %1$lld د — الفجر الساعة %2$@ | Count-neutral د as above. |
| IqamahCore | `notification.fasting.tomorrow.body` | Suhoor preparations begin tonight | تبدأ تحضيرات السحور الليلة | Literal 'Suhoor preparations begin tonight'; استعد للسحور الليلة would be more idiomatic. |
| IqamahCore | `notification.hilal.body` | Look for the crescent moon ~30 minutes after sunset. | تحرَّ الهلال بعد غروب الشمس بنحو 30 دقيقة. | تحرَّ (seek out) is the religious register for looking for the crescent; ابحث عن would be plainer. |
| IqamahCore | `notification.prayerTime.body` | It is time for %@ | حان وقت %@ | حان وقت %@ (not حان وقت صلاة %@) so it also reads correctly for الشروق. |
| IqamahWatch | `%@: %@%lldm` | %1$@: %2$@%3$lldm | %1$@: %2$@%3$lldد | Compact minute suffix د (e.g. الفجر: +2د). |
| IqamahWatch, iqamah | `Auto-detect if I move > 25 km` | Auto-detect if I move > 25 km | الاكتشاف التلقائي إذا ابتعدت أكثر من 25 كم | '>' rendered in words (أكثر من). |
| IqamahWatch | `Configure triggers + reminders on iPhone or Mac` | Configure triggers + reminders on iPhone or Mac | اضبط المحفزات والتذكيرات على iPhone أو Mac | '+' rendered as و; iPhone/Mac kept in Latin as Apple does. |
| IqamahWatch | `Prayer haptics` | Prayer haptics | الاهتزاز عند الصلاة | الاهتزاز عند الصلاة ('vibration at prayer time'); Apple's Arabic for haptics is اللمس/الاهتزاز. |
| IqamahWatch | `Standard` | Standard | الجمهور | Watch label, kept short as الجمهور (glossary asr-standard). May be opaque without the (Shafi'i/Maliki/Hanbali) gloss that the phone shows. |
| IqamahWatch, iqamah | `compass.N` | N | ش | Compass letters: ش ج ق غ (north, south, east, west) and two-letter شق شغ جق جغ for intercardinals. The untranslatable allowlist covers compass.* only for Latin-script languages, so Arabic needs Arabic letters. Two-letter intercardinal forms are less standard than the single letters. |
| IqamahWatch, iqamah | `compass.NE` | NE | شق | See compass.N. |
| IqamahWatch | `watch.qibla.face` | Face %1$.0f° %2$@ | اتجه %1$.0f° %2$@ | اتجه %1$.0f° %2$@ → 'اتجه 58° شق'; the two-letter direction is terse. |
| IqamahWatch | `watch.qibla.turnLeft` | Turn %.0f° left | استدر %.0f° لليسار | Left/right are physical directions here: not mirrored for RTL. |
| IqamahWatchWidget, IqamahWidget | `%@ at %@` | %1$@ at %2$@ | %1$@ الساعة %2$@ | Inline widget/complication 'Asr at 3:42 PM' → العصر الساعة 3:42 م; في would be shorter if space is tight. |
| IqamahWatchWidget | `complication.countdown.hoursMinutes` | %1$lldh %2$lldm | %1$lldس %2$lldد | Clock-style س/د abbreviations, e.g. 2س 14د. Unsure these are recognised on a watch face; Apple's own Arabic uses full words in places. |
| IqamahWatchWidget | `complication.countdown.minutes` | %lldm | %lldد | As above. |
| iqamah | `%@ adjustment: %lld minutes` | %1$@ adjustment: %2$#@minutes@ | تعديل %1$@: %2$#@minutes@ [minutes: zero: %arg دقيقة / one: %arg دقيقة / two: %arg دقيقة / few: %arg دقائق / many: %arg دقيقة / other: %arg دقيقة] | Signed count: every plural form keeps %arg so the sign is spoken (a bare دقيقتان for two would drop '−'). With digits, '2 دقيقة' is the common UI compromise rather than formal دقيقتان. |
| iqamah | `%lld minute adjustment` | %#@minutes@ adjustment | تعديل بمقدار %#@minutes@ [minutes: zero: %arg دقيقة / one: دقيقة واحدة / two: دقيقتين / few: %arg دقائق / many: %arg دقيقة / other: %arg دقيقة] | Absolute count: one/two forms drop the number (دقيقة واحدة / دقيقتين, genitive after بمقدار). |
| iqamah | `29th` | 29th | 29 | Segment label rendered as the bare number 29 (the header label above it says المساء). Alternative: الـ29. |
| iqamah | `29th Evening` | 29th Evening | مساء 29 | مساء 29 ('evening of the 29th'); ليلة 29 is also used colloquially. |
| iqamah | `Approve in Login Items` | Approve in Login Items | وافِق في عناصر تسجيل الدخول | عناصر تسجيل الدخول from Apple's LoginItems.appex display name. |
| iqamah | `Calc'd → adj → Final` | Calc'd → adj → Final | المحسوب ← التعديل ← النهائي | Arrows flipped to ← because the columns read right-to-left in Arabic. |
| iqamah | `Civil` | Civil | المدني | Hijri calendar variant: المدني (civil). Foundation calls it التقويم الإسلامي المدني. |
| iqamah | `Current adjustment: %lld minutes` | Current adjustment: %#@minutes@ | التعديل الحالي: %#@minutes@ [minutes: zero: %arg دقيقة / one: %arg دقيقة / two: %arg دقيقة / few: %arg دقائق / many: %arg دقيقة / other: %arg دقيقة] | Signed count, same choice as above. |
| iqamah | `Dismiss` | Dismiss | إخفاء | إخفاء (hide) for the banner close tooltip and the notice dismiss button. |
| iqamah | `Fasting is forbidden today` | Fasting is forbidden today | يحرُم الصيام اليوم | يحرُم (is prohibited, fiqh register) chosen over ممنوع. |
| iqamah | `Friday alone is discouraged. Consider adding Thursday or Saturday.` | Friday alone is discouraged. Consider adding Thursday or Saturday. | يُكره إفراد الجمعة بالصيام. فكّر في إضافة الخميس أو السبت. | يُكره إفراد الجمعة بالصيام: the fiqh phrasing (makruh) for 'discouraged'. |
| iqamah | `Her Majesty's Nautical Almanac Office refinement of Yallop. Same q-value formula with a simplified 4-category scheme reflecting modern photometric estimates.` | Her Majesty's Nautical Almanac Office refinement of Yallop. Same q-value formula with a simplified 4-category scheme reflecting modern photometric estimates. | تحسين لمعيار يالوب أجراه مكتب التقويم البحري لصاحبة الجلالة. يستخدم صيغة قيمة q نفسها مع تصنيف مبسّط من 4 فئات يعكس التقديرات الضوئية الحديثة. | Office name translated descriptively; reviewer may prefer keeping 'HMNAO' in parentheses. |
| iqamah | `Hijri day offset: %@%lld` | Hijri day offset: %1$@%2$lld | تعديل اليوم الهجري: %1$@%2$lld | 'offset' → تعديل (adjustment) rather than the literal إزاحة. |
| iqamah | `Iftar lead time: %lld min` | Iftar lead time: %lld min | التنبيه قبل الإفطار: %lld د | Count-neutral د; 'lead time' rendered as التنبيه قبل الإفطار (reminder before Iftar). |
| iqamah | `Iqamah is free and open source. If it brings you benefit, please consider donating to a worthy cause in your community — your local mosque, a food bank, or any charity you trust.` | Iqamah is free and open source. If it brings you benefit, please consider donating to a worthy cause in your community — your local mosque, a food bank, or any charity you trust. | تطبيق Iqamah مجاني ومفتوح المصدر. إن وجدت فيه نفعًا، فنرجو أن تفكّر في التبرع لقضية خيّرة في مجتمعك — مسجدك المحلي، أو بنك طعام، أو أي جمعية خيرية تثق بها. | Starts with تطبيق so the paragraph begins with an Arabic letter (a Latin first word would make the bidi paragraph LTR). 'food bank' → بنك طعام (calque; Arabic: بنك الطعام is used in Egypt/Gulf). |
| iqamah | `Keep current` | Keep current | الإبقاء على الحالية | الإبقاء على الحالية (feminine, agrees with المدينة). |
| iqamah | `Live Activity (Dynamic Island)` | Live Activity (Dynamic Island) | النشاط المباشر (الجزيرة الديناميكية) | النشاط المباشر matches Apple's 'الأنشطة المباشرة'. الجزيرة الديناميكية is my rendering of Dynamic Island; I could not find Apple's Arabic string on disk (Apple may keep 'Dynamic Island' in Latin). |
| iqamah | `Mute all adhaan` | Mute all adhaan | كتم الأذان لكل الصلوات | 'all adhaan' rendered as الأذان لكل الصلوات (adhan for all prayers), avoiding the rare plural أذانات. |
| iqamah | `NEXT` | NEXT | التالية | التالية is feminine, agreeing with the implied صلاة. |
| iqamah | `Open main window →` | Open main window → | فتح النافذة الرئيسية ← | Arrow flipped to ← (forward is leftwards in RTL). › in 'Hilal Watch ›' is Bidi_Mirrored and is left as is. |
| iqamah | `Saturday alone is discouraged. Consider adding Friday.` | Saturday alone is discouraged. Consider adding Friday. | يُكره إفراد السبت بالصيام. فكّر في إضافة الجمعة. | As above. |
| iqamah | `Shia tradition: commemoration day` | Shia tradition: commemoration day | التقليد الشيعي: يوم إحياء ذكرى | Rendered literally; reviewer should check this is respectful and accurate for Tasu'a. |
| iqamah | `Shows prayer countdown in Dynamic Island and on the lock screen all day` | Shows prayer countdown in Dynamic Island and on the lock screen all day | يعرض العد التنازلي للصلاة في الجزيرة الديناميكية وعلى شاشة القفل طوال اليوم | Dynamic Island as above; شاشة القفل is Apple's term. |
| iqamah | `Suhoor lead time: %lld min` | Suhoor lead time: %lld min | التنبيه قبل نهاية السحور: %lld د | Count-neutral د; التنبيه قبل نهاية السحور. |
| iqamah | `Sunni Sunnah fast` | Sunni Sunnah fast | صيام مسنون عند أهل السنة | صيام مسنون عند أهل السنة; uses glossary مسنون and new glossary term sunni (أهل السنة). |
| iqamah | `Tabular` | Tabular | الجدولي | Hijri calendar variant: الجدولي. |
| iqamah | `e.g. 1:30 PM` | e.g. 1:30 PM | مثال: 1:30 م | PM → م (Arabic locale marker). |
| iqamah | `hilal.criterion.hmnao` | HMNAO | HMNAO | Acronym kept (allowlisted). |
| iqamah | `hilal.criterion.odeh` | Odeh | عودة | Odeh = Mohammad Shawkat Odeh (Jordanian astronomer), Arabic surname عودة. |
| iqamah | `hilal.criterion.yallop` | Yallop | يالوب | Transliterated يالوب. |
| iqamah | `hilal.evening.d29` | 29th Evening | مساء 29 | Same as '29th Evening'. |
| iqamah | `moon.phase.a11y` | %1$@, %2$#@days@ | %1$@، عمر القمر %2$#@days@ [days: zero: %arg يوم / one: يوم واحد / two: يومان / few: %arg أيام / many: %arg يومًا / other: %arg يوم] | عمر القمر + plural days; many = يومًا (accusative tamyiz). zero = '0 يوم'. |
| iqamah | `moon.phase.newMoon` | New Moon | المحاق | المحاق (astronomical new moon) rather than القمر الجديد; reviewer to confirm for lay users. |
| iqamah | `popover.moon.firstQuarter` | 1st Qtr | تربيع أول | Very short popover labels: تربيع أول / تربيع أخير. |
| iqamah | `prayerRow.a11y.adjusted` | adjusted %lld min | zero: معدَّل %lld دقيقة / one: معدَّل %lld دقيقة / two: معدَّل %lld دقيقة / few: معدَّل %lld دقائق / many: معدَّل %lld دقيقة / other: معدَّل %lld دقيقة | Removed from plural-exempt.json; Arabic gets six plural forms (English stays plain). Signed, so every form keeps %lld. معدَّل = 'adjusted' (masc., agrees with the row/prayer time). |
| iqamah | `qiblah.panel.bearing` | Bearing | زاوية الاتجاه | زاوية الاتجاه (bearing angle); السَّمت is the technical term but less familiar. |
| iqamah | `settings.language.beta` | Beta | تجريبي | تجريبي for Beta (Apple uses بيتا in some places). Allowlist does not cover 'Beta' for ar. |
| iqamah | `settings.launchAtLogin.approvalInfo` | Iqamah is asking to launch at login. Please approve in System Settings → General → Login Items. | يطلب Iqamah التشغيل عند تسجيل الدخول. يُرجى الموافقة من إعدادات النظام ← عام ← عناصر تسجيل الدخول. | System Settings path uses Apple's own Arabic names (إعدادات النظام / عام / عناصر تسجيل الدخول from macOS loctables). On macOS 15+ the pane is عناصر الدخول والملحقات (Login Items & Extensions). Arrows flipped to ←. |
| iqamah | `settings.launchAtLogin.error` | Couldn't enable start at login: %@. Try opening System Settings → General → Login Items to enable Iqamah. | تعذّر تفعيل التشغيل عند تسجيل الدخول: %@. جرّب فتح إعدادات النظام ← عام ← عناصر تسجيل الدخول لتفعيل Iqamah. | Same path and arrow choice as approvalInfo. |
| iqamah | `sunnah.duha.subtitle` | Morning Prayer | نافلة الصباح | 'Morning Prayer' under الضحى: نافلة الصباح avoids صلاة الصبح (which means Fajr). Unsure. |
| iqamah | `sunnah.tahajjud.subtitle` | Night Prayer | قيام الليل | 'Night Prayer' → قيام الليل (the established term) rather than the literal صلاة الليل. |
| iqamah | `until next` | until next | حتى التالية | حتى التالية (feminine, implied صلاة). |
