# zh-Hans independent review

Reviewer: Claude (Opus 5.5), a different model from the translator. This is not a native review. I formed every verdict below before reading the translator's NOTES.md.

## Verdict

**Needs fixes (minor).** The translation is good overall. It uses natural Mainland zh-Hans with Apple register (你, 好, 存储, 共享, App, no CJK/Latin spacing). It uses the modern Chinese-Muslim 礼 series of prayer names and the Chinese Islamic Association month names. Placeholders are intact in all 431 entries, and plural nodes correctly carry only `other`.

I found no doctrinal or offensive errors. One meaning error comes from colloquial Chinese: 礼拜 also means "week", so 下一个礼拜 reads as "next week". Two other strings would be misread: 2时14分 reads as a clock time, and 面向58°东北 has the wrong word order.

| | Count |
|---|---|
| Entries reviewed | 431 (mirrors are not counted) |
| MUST-FIX | 3 |
| SHOULD-IMPROVE (all applied in fixes.json) | 23 |
| COULD-NOT-JUDGE | 14 |
| Glossary changes | 1 (`shafii`) |

fixes.json holds 26 entries. A script checked that every fixed leaf keeps the English specifier multiset and the same positional indices. Fixes are placed only under the catalog where translations.json has the key; mirrors are left to the apply script.

## MUST-FIX

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `prayerRow.a11y.nextPrayer` | iqamah | next prayer | 下一个礼拜 | Colloquially 下一个礼拜 = "next week". VoiceOver would say "Fajr 5:12, next week". It is also inconsistent with 下次礼拜, which is used elsewhere. | 下次礼拜 |
| `complication.countdown.hoursMinutes` | IqamahWatchWidget | %1$lldh %2$lldm | %1$lld时%2$lld分 | 2时14分 reads as the clock time 2:14, not a duration. That is wrong on a countdown. | %1$lld小时%2$lld分 |
| `watch.qibla.face` | IqamahWatch | Face %1$.0f° %2$@ | 面向%1$.0f°%2$@ | This gives "面向58°东北". Chinese puts the direction before the degrees. | 面向%2$@%1$.0f° (reordered positional args) |

## SHOULD-IMPROVE (applied)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Calc'd` | iqamah | Calc'd | 计算 | A verb, and identical to the `Calculation` section header. The column holds a value. | 计算值 |
| `Calc'd → adj → Final` | iqamah | Calc'd → adj → Final | 计算 → 调整 → 最终 | Should match the column header. | 计算值 → 调整 → 最终 |
| `Qiblah` | iqamah | Qiblah | 朝向 | Bare 朝向 = generic "orientation" (glossary rule 7). Every other Qibla string uses 礼拜朝向. | 礼拜朝向 |
| `Qibla compass` | iqamah | Qibla compass | 朝向指南针 | Same ambiguity ("orientation compass"). | 礼拜朝向指南针 |
| `Times` | iqamah | Times | 时间 | The tab title is too generic; 时间 alone means just "time". | 礼拜时间 |
| `until next` | iqamah | until next | 距下一个 | Dangling ("until the next one"). | 距下次礼拜 |
| `%lld minute adjustment` | iqamah | %lld minute adjustment | %#@minutes@调整 | 2分钟调整 is noun-stacked and machine-literal. | 调整%#@minutes@ (plural `other` kept) |
| `qiblah.panel.from` | iqamah | From | 自 | A bare literary preposition as an uppercase panel label is cryptic. | 所在地 |
| `qiblah.panel.to` | iqamah | To | 至 | Same. | 目的地 |
| `Friday alone is discouraged…` | iqamah | Friday alone is discouraged. Consider adding Thursday or Saturday. | 不宜单独斋戒周五。可考虑再加上周四或周六。 | 斋戒周五 (verb + date as object) is unidiomatic. | 不宜仅在周五斋戒。可考虑加上周四或周六。 |
| `Saturday alone is discouraged…` | iqamah | Saturday alone is discouraged. Consider adding Friday. | 不宜单独斋戒周六。可考虑再加上周五。 | Same. | 不宜仅在周六斋戒。可考虑加上周五。 |
| `Mute all adhaan` | iqamah | Mute all adhaan | 全部宣礼静音 | Reads as a statement ("all adhaan muted"), not an action. | 将全部宣礼静音 |
| `Unmute all adhaan` | iqamah | Unmute all adhaan | 全部宣礼取消静音 | Awkward word order. | 取消全部宣礼静音 |
| `A Free App for the Community` | iqamah | A Free App for the Community | 为社区提供的免费应用 | Literal. It also says 应用, while the rest of the catalog uses App. | 一款服务社区的免费App |
| `Iqamah is free and open source…` | iqamah | …donating to a worthy cause in your community… | …向你所在社区中值得帮助的善举捐款… | 向…善举捐款 ("donate to a good deed") is unidiomatic. Also 应用 → App. | Iqamah是一款免费的开源App。如果它对你有所助益，请考虑为你所在社区中值得支持的公益事业捐款——例如当地的清真寺、食物银行，或任何你信任的慈善机构。 |
| `On launch, check … if you've moved.` | iqamah | …offer to switch cities if you've moved. | …如果你已移动，… | 你已移动 = "you have physically moved (just now)". It does not mean relocated. | 启动时检查你的当前位置，如果位置已发生变化，则建议切换城市。 |
| `sunnah.duha.subtitle` | iqamah | Morning Prayer | 上午礼拜 | It repeats the name 上午拜, so VoiceOver reads "上午拜，上午礼拜。时段…". 副功拜 (nafl prayer) is the established Hui term and says what the prayer is. | 上午副功拜 |
| `sunnah.tahajjud.subtitle` | iqamah | Night Prayer | 夜间礼拜 | Same duplication with 夜间拜. | 夜间副功拜 |
| `asr.method.standard` | IqamahCore | Standard (Shafi'i/Maliki/Hanbali) | 标准（沙菲仪/马立克/罕百里） | 沙斐仪 is the established form (see the glossary). | 标准（沙斐仪/马立克/罕百里） |
| `fasting.label.suhoor` | IqamahCore | Suhoor | 封斋饭 | This label replaces "Fajr" at the moment the fast begins. Chinese Muslim timetables pair 封斋 / 开斋 for these two times, whereas 封斋饭 names the meal, which is already over. 封斋 is a glossary alt and matches the banner's 封斋截止. | 封斋 |
| `notification.fasting.suhoor.body` | IqamahCore | Suhoor ends in %lld min | 封斋饭将在%lld分钟后结束 | Inconsistent with the banner (封斋截止). It also reads as "the meal will finish". | 距封斋截止还有%lld分钟 |
| `notification.fasting.suhoor.bodyWithTime` | IqamahCore | Suhoor ends in %1$lld min — Fajr at %2$@ | 封斋饭将在%1$lld分钟后结束——晨礼时间%2$@ | Same. | 距封斋截止还有%1$lld分钟——晨礼时间%2$@ |
| `notification.fasting.ramadanTomorrow.body` | IqamahCore | First Suhoor begins tonight | 今晚开始第一顿封斋饭 | Literal and slightly ungrammatical. | 今晚迎来斋月第一顿封斋饭 |

## COULD-NOT-JUDGE (for a native reviewer)

| key / term | current | question |
|---|---|---|
| ayyam-al-beed, `Monthly: Ayyam al-Beed (13–15)` | 白日斋 | 白日 in ordinary Chinese means "daytime", so the term may read as "daytime fast". The glossary alt 月中三日斋 is clearer. I'm not sure which one Chinese Muslims actually use; the (13–15日) in the string limits the risk. |
| duha / tahajjud | 上午拜 / 夜间拜 | Is there a settled Hui name (e.g. 前晌拜, 台哈居德拜)? |
| `qiblah.panel.makkah` | 尊贵的麦加 | Is it natural, or is it machine-literal? Alternatives: 圣城麦加, 荣耀的麦加. |
| `Civil` / `Tabular` (Hijri calendar) | 民用历 / 表格历 | Check against Apple's own zh-Hans calendar names (Language & Region). |
| calc-umm-al-qura, `Umm Al-Qura` | 乌姆古拉 | Apple's calendar list may use 乌姆库拉. Align with Apple if it differs. |
| calc-mwl | 世界穆斯林联盟 | I believe this is the name Chinese media use. 伊斯兰世界联盟 is also seen. Not verified. |
| 新月 overlap | Hilal and New Moon both = 新月 | Apple and astronomy use 新月 for the New Moon phase, so keep it. A native reviewer should check whether the menu bar popover ("新月" phase label next to a "新月观测" button) confuses users. |
| tashriq | 塔什里克日 | Transliteration varies (泰什里格). |
| mabath, `Annual: 27 Rajab — Mab'ath an-Nabi` | 穆圣受命日 | 穆圣 is a Hui (Sunni) honorific. The toggle is shown under Shia methods, where the neutral 先知受命日 may suit better. |
| `Shia tradition: commemoration day` (Tasu'a) | 什叶派传统：纪念日 | Is the tone right? 哀悼日 may be closer to how Shia observe it. |
| `Suhoor ends` | 封斋截止 | Is it natural? 封斋时间 is an alternative. I kept it and aligned the other suhoor strings to it. |
| `settings.launchAtLogin.*`, `Approve in Login Items` | 登录项 | macOS 15 renamed the pane to 登录项与扩展. The English source still says Login Items, so it was kept. |
| `a11y.listSeparator` | ， (no trailing space) | It differs from the comment, but this is correct Chinese typography. Check that VoiceOver pauses correctly. |
| `Dismiss` / `Close` / `CLOSE` | 关闭 (all three) | This is acceptable; Apple does the same. Listed only for awareness. |

## Glossary view (only where I disagree or want a flag)

- **shafii**: change the term to **沙斐仪** (the established form in Chinese Islamic literature) and keep 沙菲仪 as an alt. See glossary-fixes.json.
- **eid → 节日**: this is a generic "holiday", which conflicts with the spirit of rule 7. No string uses bare "Eid", so the entry only shims the gate, and the two festivals correctly use 开斋节 / 古尔邦节. If a bare-Eid string is ever added, use 尔德 or the specific festival name, never 节日. No change now.
- **qibla → 朝向**: I agree with 朝向 as the stem. In the UI, always use 礼拜朝向 (applied).
- **suhoor → 封斋饭**: I agree for the meal. For the time and deadline, 封斋 (already an alt) is the natural form (applied to the label).
- **ayyam-al-beed**: see could-not-judge. I'd consider promoting 月中三日斋, but I'm not confident enough to change it.
- I agree with the rest: the 礼 series, 宣礼, 开斋, 斋月, 伊斯兰历, the Chinese Islamic Association month names, 哈乃斐/马立克/罕百里, 克尔白, 什叶派/逊尼派 and 实时活动.

## Translator's flagged doubts (read after the verdicts)

- I agree with most flags. Where the translator was unsure and I applied a fix: NEXT/`until next` (the noun was omitted; I restored it for `until next` and `nextPrayer` because of the "week" reading), `watch.qibla.face`, and the compact complication forms.
- Kept: 存储/共享/好 (these are Apple's terms), 判据, 光弧/视弧, 开发者, 测试版, 渐亏/渐盈, and the tone names.
