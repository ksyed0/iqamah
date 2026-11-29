# Russian (ru) translation notes

Script: Cyrillic; region-neutral standard Russian; polite "вы" form throughout. Short controls use the imperative/infinitive as Apple's Russian UI does. The cognates file is empty: every Latin word kept (Iqamah, MWL, ISNA, HMNAO, GPS, iPhone, Mac, Watch, Dynamic Island, Live Activity, PM, ARCL/ARCV) sits in a string that also has Cyrillic letters, or is on the shared allowlist.

Check run: translations were applied to a throwaway copy of the repo and `check_catalogs.py --lang ru --require-glossary` exited 0 there. `apply_translations.py ru --check --require-complete` passes on the real tree.

## Decisions that apply everywhere

- "Prayer" is "намаз" (usual among Russian-speaking Muslims), not "молитва"; the prayer mat is "молитвенный коврик".
- Prayer and place names are inserted in the nominative (`%@`), so sentences avoid case government on them ("Азан для %@", "Время %@", "Откуда: %@", "Похоже, вы сейчас здесь: %1$@ — ..."). Russian inflects city names; the app cannot.
- Brand "Iqamah" is never declined ("Об Iqamah", "Выйти из Iqamah", "Приложение Iqamah ...").
- Plurals: one/few/many/other for the 5 counted strings, number kept in every form (signed counts keep the sign). Checked with 1 минута, 2 минуты, 5 минут, 21 минута, 22 минуты, 25 минут; 1 день, 2 дня, 5 дней. `other` (fractions) uses the genitive singular. Plural-exempt keys use "мин" and "ч".
- Digits written in English stay ASCII (29-е, 25 км, 3072 × 2304).
- Uppercase-styled English (CLOSE, STOP, NEXT, TIME FOR PRAYER) became normal-case words.
- Compass: С Ю В З / СВ СЗ ЮВ ЮЗ.
- Apple terms read from this Mac's Russian resources: Системные настройки, Основные, Объекты входа, Конфиденциальность и безопасность. "Службы геолокации" and "экран блокировки" are from memory (not found on disk).

## Uncertain items

| id / key | English | Choice | Alternatives / why unsure |
|---|---|---|---|
| live-activity; `Live Activity (Dynamic Island)`; `Shows prayer countdown in Dynamic Island ...` | Live Activity, Dynamic Island | kept Latin: "Live Activity в Dynamic Island" | Apple's Russian names for these were not found on disk or in the simulator runtime; Apple may localize them. Native check needed. |
| sunnah; `Sunnah Times` | Sunnah Times (Tahajjud/Duha) | "Сунна-намазы", "Показывать сунна-намазы" | "Время сунны" is more literal but loses that these are optional prayers; "Дополнительные намазы" is another option. |
| laylat-al-baraah | Laylat al-Bara'ah | Ляйлят аль-Бараа | "Ночь Бараат" (Central Asian/Tatar usage), "Лейлят аль-Бараа". No firm Russian convention. |
| mabath | Mab'ath an-Nabi | Мабъас ан-Наби | rarely written in Russian; "Мабас" also seen. |
| tasua, ashura, arafah | Tasu'a, Ashura, Arafah | Тасуа, Ашура, Арафа | standard transliterations; "День Арафа" vs "День Арафата" (Arafat is the place name). |
| `Annual: ...` date strings | Hijri month names | genitive in dates: шаабана, раджаба, мухаррама; зуль-хиджа indeclinable; "месяца Шавваль" | spellings Шаабан/Шабан and Зуль-хиджа/Зуль-хиджжа vary. |
| dhuhr | Dhuhr | Зухр | Духр is also used. |
| qibla | Qibla | Кибла | Tatar/Bashkir communities write "кыбла". |
| sunrise | Sunrise | Восход | some Muslim apps use "Шурук"; Восход is plain Russian. |
| eid-al-fitr, eid-al-adha | Eid al-Fitr / al-Adha | Ид аль-Фитр / Ид аль-Адха | Ураза-байрам / Курбан-байрам are the everyday Russian names (kept as glossary alts); Arabic names chosen to match the English source. |
| hilal; `Hilal Watch`; moon-sighting | Hilal | хилал, "Наблюдение за хилалом" | "хилял" is also written; "Наблюдение за новолунием" is plainer. Menu item "Moon Sighting…" uses the same wording. |
| crescent | crescent | лунный серп / серп | "месяц" is used too but is ambiguous with "month". |
| moon.phase.waxingGibbous / waningGibbous | Waxing / Waning Gibbous | Растущая / Убывающая выпуклая Луна | Russian has no single common word for gibbous. |
| popover.moon.* | 1st Qtr, 3rd Qtr, Full, New, Waning, Waxing | 1 чет., 3 чет., Полная, Новая, Убывает, Растёт | very short, shown uppercased; reviewer to check legibility. |
| calc-mwl | Muslim World League | Всемирная исламская лига | "Мусульманская лига мира" is also used. Short label keeps MWL. |
| calc-egypt | Egyptian General Authority of Survey | Египетское общее управление геодезии | descriptive rendering of an organisation name; short form "Египетский". |
| calc-jafari, shia | Ja'fari (Shia outside Iran) | Джафари (шииты за пределами Ирана) | |
| asr-standard | Standard | Стандартный | `asr.method.standard` spells out the three schools; the watch label is only "Стандартный". |
| `Shia tradition: commemoration day` | | Шиитская традиция: день поминовения | check tone for Tasu'a. |
| `Friday alone is discouraged ...`, Saturday variant | | "Держать пост только в пятницу нежелательно" | "нежелательно" for makruh; the fiqh term "макрух" is not used. |
| hilal.criterion.odeh / yallop | Odeh, Yallop | Одех, Яллоп | transliterations of surnames; Odeh could be "Оде". |
| `Hijri day offset: %@%lld` | | Смещение даты хиджры | "Поправка" is an alternative. |
| `Adj`, `Calc'd`, `Final` | | Корр., Расч., Итог | very short table headers. |
| `Mute` / `Unmute` | captions | Отключить / Включить | ambiguous without an object; the tooltips name "азан". |
| `Civil`, `Tabular` | calendar variants | Гражданский, Табличный | Apple's Russian names for these calendar variants not checked. |
| `from %@` | Qiblah subtitle | "Откуда: %@" | avoids "из <city>" case problem. |
| `moveAlert.currentLocationFallback` | your current location | ваше текущее местоположение | fits "Похоже, вы сейчас здесь: ..." |
| `Prayer haptics` | | Вибрация при намазе | Apple's watch term for haptics not checked. |
| `Optical aid` / `Optical aid needed` | | Нужна оптика / Нужен оптический прибор | |
| `e.g. 1:30 PM` | | напр., 1:30 PM | Russian 12-hour clock shows PM/AM in Latin in the system format. |
| `error.invalidAdjustment` | | "... на %1$@ мин ..." | `%1$@` is a string, so no plural agreement is possible; "мин" is neutral. |
| `Display size %lld percent` | | "Размер интерфейса, в процентах: %lld" | avoids "процент/процента/процентов" agreement (plural-exempt key). |
