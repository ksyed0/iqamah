# Kazakh (kk) independent review

Reviewer: a different model from the translator, working as a careful non-native linguist. Kazakh is low-resource for me. This review **is not a native review**. Everything below "could not judge" needs a native Kazakh speaker who is also familiar with ҚМДБ (Spiritual Administration of Muslims of Kazakhstan) usage. Terms were spot-checked on muftyat.kz / namaz.muftyat.kz / islam.kz where noted.

## Verdict: needs fixes

The translation is generally sound. It uses the established Kazakh-Muslim prayer names (Таң, Бесін, Екінті, Ақшам, Құптан), сәресі and ауызашар, Ораза айт and Құрбан айт, and Құбыла. Placeholders are correct and reordered properly. Plurals are right for kk, which needs no noun plural after a numeral, so one and other are identical with %arg kept. The register is polite and consistent. I found no mixed-script or homoglyph words in an automated scan. A few strings change the meaning or are ungrammatical, and some have better established ҚМДБ terms.

| | count (entries) |
|---|---|
| Reviewed | 431 translatable entries (398 unique + 33 mirrors) |
| MUST-FIX | 5 |
| SHOULD-IMPROVE (applied in fixes.json) | 19 |
| COULD-NOT-JUDGE | 16 |
| fixes.json entries | 24 |

## MUST-FIX (all applied in fixes.json)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| Mute this prayer | iqamah | Mute this prayer | Осы намазды өшіру | Means "turn off this prayer". That changes the meaning and is inappropriate for a prayer. The button mutes the sound. | Осы намаздың дыбысын өшіру |
| Unmute this prayer | iqamah | Unmute this prayer | Осы намазды қосу | Same problem ("switch on this prayer"). | Осы намаздың дыбысын қосу |
| Open Iqamah | IqamahLiveActivity | Open Iqamah | Iqamah ашу | A definite direct object needs the accusative. Elsewhere the file uses "Iqamah қолданбасын …". | Iqamah қолданбасын ашу |
| error.recovery.locationDenied | IqamahCore | Open System Settings, go to … | System Settings ашып, … | Missing accusative on the object ("System Settings ашып"). | System Settings қолданбасын ашып, Privacy & Security > Location Services бөліміне өтіп, Iqamah үшін орынды анықтауды қосыңыз. |
| error.serviceInitializationFailed | IqamahCore | Failed to initialize %@. … | %@ іске қосу мүмкін болмады. … | Missing accusative after a bare placeholder (the service name may be English). | %@ қызметін іске қосу мүмкін болмады. Қолданбаны қайта іске қосыңыз. |

## SHOULD-IMPROVE

Applied in fixes.json:

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| About | iqamah | About | Туралы | A bare postposition ("about…") as a button title reads as incomplete. | Қолданба туралы |
| Tap to set adhaan for %@ | iqamah | Tap to set adhaan for %@ | %@ үшін азанды орнату үшін түртіңіз | The double "үшін" is clumsy. | %@ азанын орнату үшін түртіңіз |
| Prayer mat facing Qiblah direction | iqamah | Prayer mat facing … | Құбыла бағытына қараған намазлық | жайнамаз is the usual word. A mat "is turned" towards the Qibla, so the passive is needed. | Құбыла бағытына қаратылған жайнамаз |
| watch.qibla.facing | IqamahWatch | You're facing Qibla ✓ | Құбылаға қараудасыз ✓ | The -уда-сыз form is bookish and odd. The natural present continuous is "қарап тұрсыз". | Құбылаға қарап тұрсыз ✓ |
| Prayer haptics | IqamahWatch | Prayer haptics | Намаз дірілі | Reads as "the prayer's vibration". | Намаз уақытында діріл |
| %lld minute adjustment | iqamah | %#@minutes@ adjustment | %arg минут түзету | An attributive count needs -тық ("5-minute adjustment"). Both plural forms are changed. | one/other: %arg минуттық |
| notification.hilal.body | IqamahCore | Look for the crescent moon ~30 minutes after sunset. | Күн батқаннан кейін шамамен 30 минуттан соң … | "кейін … соң" is redundant. | Күн батқаннан шамамен 30 минут өткен соң жаңа айды іздеңіз. |
| Iqamah is free and open source… | iqamah | … donating to a worthy cause … | … қайырымдылық ұйымына — қайырымдылық жасауды … | "қайырымдылық" is repeated. | … сенімді қайырымдылық ұйымына — көмек беруді ойластырыңыз. |
| Auto-detect if I move > 25 km | iqamah (mirror in IqamahWatch) | Auto-detect if I move > 25 km | 25 км-ден астам жылжысам, автоматты анықтау | жылжу means "shift/slide". The tooltip already uses алыстасаңыз. The object was missing. | 25 км-ден астам алыстасам, орынды автоматты анықтау |
| Approve in Login Items | iqamah | Approve in Login Items | Login Items ішінде растаңыз | Matches the "… бөлімінде" wording used for the other System Settings paths. | Login Items бөлімінде растаңыз |
| Launch at Login | iqamah | Launch at Login | Кіргенде іске қосу | "On entering" is ambiguous. The caption already says Жүйеге кіргенде. | Жүйеге кіргенде іске қосу |
| sunnah.duha.subtitle | iqamah | Morning Prayer | Таңертеңгі намаз | Collides with Fajr (Таң / таң намазы). ҚМДБ calls Duha "Сәске намазы" (namaz.muftyat.kz). | Сәске намазы |
| prayer.duha | IqamahCore | Duha | Духа | ҚМДБ spells it Дұха (Kazakh ұ). | Дұха |
| Tahajjud and Duha prayer windows | iqamah | Tahajjud and Duha prayer windows | … Духа … | Consistent with prayer.duha. | Тахаджуд және Дұха намаздарының уақыты |
| Annual: Day of Arafah (9 Dhul-Hijjah) | iqamah | Day of Arafah | Арафат күні | ҚМДБ consistently writes "Арапа күні". Арафат is the mountain/plain. | Жыл сайын: Арапа күні (9 Зұлхижжа) |
| Sunni Sunnah fast | iqamah | Sunni Sunnah fast | Сүнни: сүннет ораза | Telegraphic. The Kazakh adjective is сүнниттік. This now parallels the Shia caption "Шиіт дәстүрі: …". | Сүнниттік дәстүр: сүннет ораза |
| Shows prayer countdown in Dynamic Island … | iqamah | prayer countdown | Намазға дейінгі санауды … | "countdown" is кері санақ. The file mixes санау and санақ. | Намазға дейінгі кері санақты Dynamic Island-та және құлыптау экранында күні бойы көрсетеді |
| Next prayer countdown on your watch face. | IqamahWatchWidget | countdown | … санақ … | Same term. | Келесі намазға дейінгі кері санақ сағат циферблатында. |
| Next prayer countdown for your location. | IqamahWidget | countdown | … санақ. | Same term. | Орныңыз үшін келесі намазға дейінгі кері санақ. |

The mirrored key `Auto-detect if I move > 25 km` is fixed once, in the iqamah catalog, following the translator's mirror convention. The watch copy must take the same value, or the mirror-drift gate fails.

Self-checks run on every fixes.json node:
- placeholder multiset equal to English
- plural one and other present
- state needs_review
- every applicable glossary term (merged with glossary-fixes.json) still matches

All pass.

## COULD-NOT-JUDGE (for a native Kazakh reviewer)

| key / term | current | question |
|---|---|---|
| fajr | Таң | Таң (ҚМДБ timetable label) vs Бамдат (traditional prayer name). Таң is fine as a time label; confirm. |
| Friday / Saturday alone is discouraged | … ораза ұстау ұнамсыз | The fiqh term for makruh in ҚМДБ usage is likely мәкрүһ. Is ұнамсыз acceptable for lay users, or should it be "мәкрүһ"? |
| Fasting is forbidden today | Бүгін ораза ұстауға болмайды | This is accurate but soft. Should it say харам? Owner or scholar decision. |
| hilal / Hilal Watch | Һилалды бақылау | Is Һилал understood by lay users, or is "Жаңа айды бақылау" better? |
| crescent vs New Moon | жаңа ай (crescent prose) and Жаңа ай (moon.phase.newMoon) | The same phrase is used for the astronomical new moon and for the visible crescent. Consider "жаңа туған ай" for the crescent. |
| tahajjud | Тахаджуд | Spelling: Тахаджуд / Тәһажжуд / Тәһәжжүд. |
| mabath, tasua | Мабғас ан-Наби, Тасуа | Shia observances with no Kazakh convention. The terms are opaque but not wrong. |
| Sunnah Times | Сүннет уақыттары | Сүннет vs нәпіл намаздар for Tahajjud and Duha. |
| asr-standard | Стандартты (Шафиғи/Мәлики/Ханбали) | In a Hanafi-majority country, "Стандартты" may imply that Hanafi is non-standard. Alternatives: Шафиғи (Мәлики/Ханбали) or Жұмһур. On the watch the bare "Стандартты" has no gloss. |
| qiblah.panel.makkah | Мүкәррам Мекке | Is this word order natural, or is Мекке әл-Мүкаррама / Меккеи Мүкаррама the usual honorific? |
| calc-mwl | Бүкіләлемдік мұсылман лигасы | Sources vary (Ислам әлемі лигасы, Әлемдік ислам лигасы, Мұсылман әлемі лигасы). I could not confirm one standard press name. |
| shia | шиіт / Шиіт дәстүрі | Spelling шиіт vs шиит. |
| System Settings paths, Live Activity, Dynamic Island, Login Items | kept in English | Is that right for Kazakh users, who usually run an English or Russian system UI? |
| Civil (Hijri calendar) | Азаматтық | Is Азаматтық understood for the arithmetical calendar? |
| complication.countdown.* and %@: %@%lldm | %1$lldсағ %2$lldмин, …мин | Length on small watch faces ("2сағ 14мин" is 10 characters vs 6). Needs a device check. Is a space before сағ/мин preferred? |
| Hijri months | Мұхаррам, Режеп, Шағбан, Шәууәл, Зұлхижжа | ҚМДБ also writes Зұл-хижжа (hyphenated). Spelling convention to confirm. |

## Glossary view (only where I disagree; see glossary-fixes.json)

- **duha**: term Дұха (ҚМДБ spelling), alts Духа and Сәске. Сәске намазы is the established Kazakh name, used for the subtitle.
- **arafah**: term Арапа (ҚМДБ "Арапа күні"), alts Арафа and Арафат.
- **sunni**: term сүнниттік, alts Сүнни and сүннит. The standalone Сүнни is not idiomatic as an adjective.

I agree with all other term choices, or they are listed under could-not-judge above.
