# Russian (ru): independent review

Reviewer: a different model from the translator, working as a careful near-native linguist with knowledge of Islamic terms. No native speaker took part.

## Verdict: needs fixes (small). The translation is good overall.

- Entries reviewed: 398 translated entries (431 exported, less 33 mirror copies, which follow their source keys). The glossary had 49 terms.
- **MUST-FIX: 3** · **SHOULD-IMPROVE: 23** (26 changed entries in `fixes.json`, plus 1 glossary alt in `glossary-fixes.json`) · **COULD-NOT-JUDGE: 11**
- Gate check: I applied `fixes.json` and `glossary-fixes.json` to a throwaway copy of the repo, outside git, and ran `apply_translations.py ru` and then `check_catalogs.py --lang ru --require-glossary`. Both exited 0.
- Placeholders: every changed entry keeps the same specifiers in the same number. No plural entry was changed. I checked all 5 plural groups (one/few/many/other: минута/минуты/минут/минуты, день/дня/дней/дня, and the accusative минуту for «на %arg минуту»). They are correct, and every form keeps the number, so the sign is never lost.
- Register: the formal «вы» is used throughout. Imperatives and infinitives follow Apple's Russian UI. «Намаз» (not «молитва») is used consistently. Religious terms are kept as terms («азан» is not «будильник», «ифтар» is not «ужин»). The fasting rulings read correctly («пост запрещён», «нежелательно»).

## MUST-FIX

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Mute this prayer` | iqamah | Mute this prayer | Отключить этот намаз | The meaning changes to "Turn off / disable this prayer". The control mutes the adhaan, and the current wording sounds as if it switches off a prayer. | Отключить азан для этого намаза |
| `Unmute this prayer` | iqamah | Unmute this prayer | Включить этот намаз | Same problem in reverse ("switch the prayer on"). | Включить азан для этого намаза |
| `sunnah.duha.subtitle` | iqamah | Morning Prayer | Утренний намаз | Russian-speaking Muslims say «утренний намаз» for **Fajr**, so this subtitle under Duha confuses Duha with an obligatory prayer. The translator's own glossary note calls Duha «предполуденный». | Предполуденный намаз |

## SHOULD-IMPROVE (all applied in fixes.json)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Asr Calculation` | iqamah | Asr Calculation | Расчёт Аср | Bare apposition reads as a calque. | Расчёт времени Аср |
| `Asr Method` | iqamah | Asr Method | Метод расчёта Аср | Same, and changed so it matches the line above. | Метод расчёта времени Аср |
| `Notify me on Hilal Watch evening` | iqamah | — | Уведомлять вечером наблюдения за хилалом | «вечером наблюдения» is ungrammatical (an instrumental adverb followed by a genitive). | Уведомлять в вечер наблюдения за хилалом |
| `Notify night before fasting day` | iqamah | — | Уведомлять накануне вечером перед днём поста | «накануне» and «перед» say the same thing twice. | Уведомлять вечером накануне дня поста |
| `Tahajjud and Duha prayer windows` | iqamah | — | Время намазов тахаджуд и духа | The prayer names are lower-case here but capitalised everywhere else («намазов Фаджр и Иша», «Тахаджуд»). | Время намазов Тахаджуд и Духа |
| `Decrease %@ by 1 minute` | iqamah | Decrease %@ by 1 minute | Уменьшить %@ на 1 минуту | «Уменьшить Фаджр» means "decrease Fajr", which reads oddly. The VoiceOver sibling already has «время». | Уменьшить время %@ на 1 минуту |
| `Increase %@ by 1 minute` | iqamah | Increase %@ by 1 minute | Увеличить %@ на 1 минуту | Same. | Увеличить время %@ на 1 минуту |
| `Reset display size to default` | iqamah | — | Сбросить размер интерфейса по умолчанию | Literal: «сбросить … по умолчанию» is not idiomatic. | Вернуть стандартный размер интерфейса |
| HMNAO description (`Her Majesty's Nautical Almanac Office refinement…`) | iqamah | Her Majesty's Nautical Almanac Office | «выполненное Морским альманахом Её Величества» | The almanac is a publication, not the office. HMNAO is «Управление морского альманаха». | Уточнение критерия Яллопа от Управления морского альманаха Её Величества (HMNAO). … (rest unchanged) |
| `hilal.share.text` | iqamah | … · %2$@ of globe easily visible · … | … · %2$@ земного шара: хорошо виден · … | Broken syntax ("12% of the globe: well visible"). | Наблюдение за хилалом · %1$@ · хорошо виден на %2$@ поверхности Земли · через Iqamah |
| `qiblah.panel.makkah` | iqamah | Makkah al-Mukarramah | Благородная Мекка | This literal gloss is not the usual form. Russian Muslim usage writes «Мекка аль-Мукаррама» (or «Священная Мекка»). | Мекка аль-Мукаррама |
| `popover.moon.firstQuarter` | iqamah | 1st Qtr | 1 чет. | Shown upper-cased, «1 ЧЕТ.» reads as «чётный» (even) or as a bare number. | 1-я четв. |
| `popover.moon.lastQuarter` | iqamah | 3rd Qtr | 3 чет. | Same. | 3-я четв. |
| `settings.language.restartAlert.title` | iqamah | Restart to apply | Перезапустите для применения | Officialese. Apple-style alert titles are noun phrases. | Требуется перезапуск |
| `settings.launchAtLogin.approvalInfo` | iqamah | …approve in System Settings → General → Login Items. | Подтвердите в Системные настройки → … | A case error: a nominative after «в». Fixed with «в разделе» plus quoted pane names (the Apple names are unchanged). | Iqamah запрашивает запуск при входе. Подтвердите в разделе «Системные настройки» → «Основные» → «Объекты входа». |
| `Sunni Sunnah fast` | iqamah | Sunni Sunnah fast | Пост по сунне у суннитов | Clumsy, and it does not match its Shia sibling caption «Шиитская традиция: день поминовения». | Суннитская традиция: пост-сунна |
| `fasting.prohibited.tashriq11/12/13` (3 entries) | IqamahCore | 11 Dhul-Hijjah (Tashriq) | 11 зуль-хиджа (ташрик) | A bare «(ташрик)» is not idiomatic. The usual phrase is «дни ташрика». | 11/12/13 зуль-хиджа (день ташрика) |
| `Prayer Times` | IqamahWatch | Prayer Times | Время намаза | This is a section header for all prayers, so it needs the plural, as elsewhere («времени намазов»). | Время намазов |
| `Prayer haptics` | IqamahWatch | Prayer haptics | Вибрация при намазе | This reads as "vibration *during* prayer", which is the opposite of what a worshipper wants. The toggle is a haptic alert at prayer time. | Вибросигнал о намазе |
| `Annual: 6 days of Shawwal` | iqamah | Annual: 6 days of Shawwal | Ежегодно: 6 дней месяца Шавваль | The month is capitalised and undeclined here, while every other date uses a lower-case genitive («15 шаабана», «9 мухаррама»). The fix needs the glossary alt «шаввал» (in glossary-fixes.json). | Ежегодно: 6 дней шавваля |
| `complication.countdown.hoursMinutes` | IqamahWatchWidget | %1$lldh %2$lldm | %1$lldч %2$lld мин | The spacing is inconsistent (2ч 14 мин). Russian puts a space before the unit. | %1$lld ч %2$lld мин |

## COULD-NOT-JUDGE (for a future native reviewer)

1. **Live Activity / Dynamic Island** (`Live Activity (Dynamic Island)`, the tooltip, glossary `live-activity`): kept in Latin. I could not confirm Apple's Russian iOS wording on this Mac, so it needs a check in Russian iOS Settings.
2. **Laylat al-Bara'ah** («Ляйлят аль-Бараа»): «Ночь Бараат» is probably better known to Tatar, Bashkir and Central Asian readers. I did not change it because no convention is firmly established. The glossary alt already allows «Ночь Бараат».
3. **`NEXT` → «Следующий»**: this is a small badge shown upper-cased, so «СЛЕДУЮЩИЙ» has 9 letters against 4 in English and may be cut off on narrow rows. It needs a device check. «След.» is a possible short form.
4. **`notification.prayerTime.body`** «Наступило время %@»: «Наступило время намаза %@» is more natural. I left it because I could not verify that Sunrise never fills %@.
5. **`watch.locationSetup.enableInSettings`** «в настройках Watch»: "Watch Settings" could mean the Settings app on the watch («в «Настройках» на часах») or the Watch app on iPhone. Someone needs to check which one the code means.
6. **«Сунна-намазы»** for Sunnah Times (Tahajjud and Duha are nafl): this is acceptable. «Дополнительные намазы» is an alternative.
7. **`Shia tradition: commemoration day`** «день поминовения»: Shia readers might expect «день траура». A Shia native speaker should check the tone.
8. **`Display size %lld percent`** «Размер интерфейса, в процентах: %lld»: this is correct but stilted for VoiceOver. A plural variation would allow «… %lld процентов».
9. **`It looks like you're in %@ …`** with the fallback «ваше текущее местоположение»: «Похоже, вы сейчас здесь: ваше текущее местоположение — …» reads awkwardly. Hard to fix without a separate key.
10. **`Civil` / `Tabular`** (Гражданский / Табличный calendar): Apple's Russian names were not checked.
11. **Odeh → «Одех»**: «Оде» is also seen.

## Glossary view

All 49 terms are kept as the translator chose them. The choices are sound: Фаджр, Зухр, Аср, Магриб, Иша, азан, ифтар, сухур, Кибла, Рамадан, the Ид names (with Ураза-/Курбан-байрам as alts), Всемирная исламская лига and Ханафи/ханафитский. Two notes:
- `shawwal` (in `glossary-fixes.json`): the term stays «Шавваль». The stem «шаввал» is added as an alt so that the genitive in dates («шавваля») passes the gate.
- `laylat-al-baraah`: unchanged. A native reviewer may want to promote «Ночь Бараат» to the term (see could-not-judge 2).
