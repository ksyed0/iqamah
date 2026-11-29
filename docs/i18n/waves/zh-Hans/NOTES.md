# zh-Hans translation notes (wave 2)

Translator: Claude. No native review. Input for the independent reviewer and a future native speaker.

## Region, script and style decisions

- **Simplified Chinese, Mainland** (zh-Hans). Full-width punctuation (，。：；（）！？——), curly quotes “ ” for quoted names, no spaces between Chinese and Latin or digits (Apple style): `Iqamah是…`, `25公里`, `GPS位置`. Exceptions kept with spaces: arrows (`计算 → 调整 → 最终`, `打开主窗口 →`, `新月观测 ›`), `3072 × 2304`, `V = ARCV − f(W)`, emoji prefixes.
- **Pronoun:** 你 (Apple's own register), used only where needed; most strings avoid a pronoun.
- **Prayer names:** the Chinese-Muslim (Hui) 礼 series: 晨礼 (Fajr), 晌礼 (Dhuhr), 晡礼 (Asr), 昏礼 (Maghrib), 宵礼 (Isha); Sunrise = 日出. I did not use the transliterated names (法吉尔 / 主河尔 / 底格尔 / 沙目 / 虎夫坦), which are the traditional Hui names, because the 礼 series is the modern common form and is what the owner proposed. They are kept as `alt` in glossary.json.
- **Optional prayers:** Tahajjud = 夜间拜, Duha = 上午拜 (descriptive); sub-titles in Sunnah Times are 夜间礼拜 / 上午礼拜. Not confident a settled form exists.
- **Qibla = 朝向** (bare, short labels and tab title) and **礼拜朝向** wherever the bare word could be read as generic "orientation" (titles, sentences). Alternative: 克尔白方向 / 麦加方向.
- **Adhan = 宣礼** (traditional Hui term 邦克 kept as alt). Iftar = 开斋, Suhoor = 封斋饭 (the meal) and 封斋 for the deadline (`封斋截止`). 斋戒 = fasting, 斋月 = Ramadan, 伊斯兰历 = Hijri (older 回历 not used).
- **Hilal / moon:** feature name Hilal Watch = 新月观测 (also Moon Sighting menu item). Moon phases use Apple/astronomical terms: 新月, 蛾眉月, 上弦月, 盈凸月, 满月, 亏凸月, 下弦月, 残月.
- **Hijri month names** follow the Chinese Islamic Association tradition: 穆哈兰姆月, 赖哲卜月, 舍尔邦月, 斋月, 闪瓦鲁月, 都尔黑哲月.
- **Brand** stays Latin `Iqamah`; no bidi issue in Chinese. No cognate allowlist entries were needed (MWL, ISNA, HMNAO are on the shared allowlist; every other value contains Han letters); `docs/i18n/cognates/zh-Hans.json` is unchanged.
- **Plurals:** zh only needs `other`; substitution nodes keep their structure with only `other`. `prayerRow.a11y.adjusted` is plain (`已调整%lld分钟`, signed, so a minus sign is kept).
- **Percent:** English `Display size %lld percent` is rendered `显示大小百分之%lld` (no `%%` in the source, so a `%` sign would break the placeholder gate).
- **Apple terms used:** 设置, 系统设置, 通用, 登录项, 隐私与安全性, 定位服务, 实时活动, 灵动岛, 锁定屏幕, 指南针, 存储 (Save), 共享 (Share), 重新启动. Not verified against Apple's `.lproj` files on this Mac (no lookup was done); please check 存储 vs 保存, 共享 vs 分享, and 登录项 (macOS 15 calls the pane 登录项与扩展).

## Uncertain items

| id / key | English | Choice | Alternatives / why unsure |
|---|---|---|---|
| tahajjud, `prayer.tahajjud` | Tahajjud | 夜间拜 | 后夜拜, 夜礼, transliteration 台哈直德. No settled form known. |
| duha, `prayer.duha` | Duha | 上午拜 | 前晌拜, 朵哈 / 杜哈. Unsure. |
| ayyam-al-beed | Ayyam al-Beed | 白日斋 ("white-day fast") | 月中三日斋. No settled Chinese name known. |
| tashriq | Tashriq | 塔什里克日 | 泰什里格. Transliteration varies. |
| tasua | Tasu'a | 塔苏阿日 | Transliteration only; no known established form. |
| laylat-al-baraah | Laylat al-Bara'ah | 拜拉特夜 | 白拉特夜, 拜拉提夜 (character form varies). |
| mabath | Mab'ath an-Nabi | 穆圣受命日 | 先知受命日 (neutral). 穆圣 is a Hui honorific; a reviewer may prefer the neutral form. |
| eid | Eid | 节日 (generic); 开斋节 / 古尔邦节 for the two festivals | 尔德. The generic entry is only a gate shim. |
| arafah | Arafah | 阿拉法特日 | 阿拉法日. |
| calc-umm-al-qura | Umm Al-Qura | 乌姆古拉 | No established Chinese name; 乌姆库拉. Used for both the method and the Hijri calendar variant. |
| calc-jafari | Ja'fari | 贾法里 | 加法里. |
| `calc.method.egypt.*` | Egyptian General Authority of Survey / Egyptian | 埃及测绘总局 / 埃及 | 埃及大地测量总局. |
| `asr.method.standard`, `Standard` | Standard | 标准（沙菲仪/马立克/罕百里） | Plain 标准 may not tell users which method this is; the phone label carries the three schools. |
| `hilal.criterion.odeh/yallop` | Odeh / Yallop | 奥德 / 亚洛普 | Names of astronomers, transliterated. |
| `hilal.sighting.arcl/arcv`, `Uses arc of light…` | Arc of Light / Arc of Vision | 光弧 / 视弧 (ARCL / ARCV kept as symbols in the descriptions) | Technical terms; astronomy reviewer should confirm (月日角距 = elongation is used in the S-curve text). |
| `Criterion` | Criterion | 判据 | 标准 was avoided because it is the label for Asr "Standard". |
| `Her Majesty's Nautical Almanac Office…` | HMNAO refinement | 英国皇家航海历书局对亚洛普判据的改进… | Office name rendered descriptively. |
| `Shia tradition: commemoration day` | Shia tradition | 什叶派传统：纪念日 | Literal; please check tone for Tasu'a. |
| `Friday/Saturday alone is discouraged` | discouraged (makruh) | 不宜单独斋戒周五 / 周六 | 不被提倡, 可憎 (makruh). 周五 vs 主麻日. |
| `Sunni Sunnah fast` | Sunni Sunnah fast | 逊尼派圣行斋戒 | |
| `qiblah.panel.makkah` | Makkah al-Mukarramah | 尊贵的麦加 | 光荣的麦加. |
| `prayerRow.a11y.atTime` | Fajr at 5:12 AM | 晨礼：上午5:12 style (`%1$@：%2$@`) | |
| `%@ at %@` (widgets) | Asr at 3:42 PM | `晡礼·下午3:42` | Chinese has no neat "at"; middle dot separator. `at %@ · %@` (Live Activity) became `%1$@·%2$@`. |
| `until %@ at %@` | until Asr at 3:42 | `距晡礼（下午3:42）` | |
| `watch.qibla.facing` | You're facing Qibla ✓ | 已对准礼拜朝向✓ | Calque-free but terse; 您已面向礼拜方向✓. |
| `watch.qibla.face` | Face 58° NE | 面向58°东北 | |
| `%@: %@%lldm`, complications | Fajr: +2m, 2h 14m, 32m | `晨礼：+2分钟`, `2时14分`, `32分` | Compact forms; Apple uses 小时/分钟 in full text. |
| `Prayer haptics` | Prayer haptics | 礼拜触感提示 | Apple's term is 触感; "提示" added for clarity. |
| `NEXT`, `until next` | NEXT, until next | 下一个, 距下一个 | Noun omitted (礼拜); fits the badge. |
| `popover.moon.waning/waxing` | Waning / Waxing | 渐亏 / 渐盈 | |
| `Implemented by` | Implemented by | 开发者 | Literal 实现者 would be odd. |
| `Save` | Save | 存储 | 保存 |
| `Share` | Share | 共享 | 分享 |
| `Dismiss`, `Close`, `CLOSE` | | all 关闭 | Different actions share one word. |
| `OK` | OK | 好 | Apple's zh-Hans uses 好. |
| `settings.language.beta` | Beta | 测试版 | 公测版. |
| `Hijri Calendar` > Civil / Tabular | | 民用历 / 表格历 | Apple's own names not checked. |
| `a11y.listSeparator` | `, ` | `，` (no trailing space) | The comment says keep the trailing space; Chinese does not use one. |
| `Alert tone` / `Alert` | | 提示音 | |
| `adhaan.name.tone_*` | Hero etc. | 英雄, 轻柔微风, 玻璃铃, 轻柔叮声, 轻快钟声 | Names of tones; descriptive. |
| `error.locationServicesDenied` | System Settings > Privacy & Security > Location Services | “系统设置”>“隐私与安全性”>“定位服务” | Menu path taken from memory of Apple's zh-Hans names. |
| `settings.launchAtLogin.*` | Login Items | “系统设置”→“通用”→“登录项” | On macOS 15+ the pane is 登录项与扩展. |
| `Live Activity (Dynamic Island)` | | 实时活动（灵动岛） | Apple names, from memory. |
