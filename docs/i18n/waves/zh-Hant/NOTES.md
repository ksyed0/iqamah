# zh-Hant translation notes (wave 4)

Translator: Claude. No native review. Input for the independent reviewer and a future native speaker.

## Region, script and style decisions

- **Traditional Chinese, Taiwan** (zh-Hant, zh-TW vocabulary). Not mechanically converted from zh-Hans: Taiwan wording (App, 儲存, 分享, 重置, 返回, 打開, 輕點, 匯出, 登入項目, 隱私權與安全性, 定位服務, 即時動態, 動態島, 鎖定畫面, 指南針, 開放原始碼, 遜尼/什葉).
- **Spacing/punctuation:** full-width ，。：（）！？ and 「」 for quoted names; a space between Han and digits/Latin (Apple zh-TW style: `24 小時制`, `關於 Iqamah`). `%@` is spaced only where it sits next to Han text in a running sentence it is NOT spaced when the value is usually a Chinese prayer name (e.g. `將%@時間減少 1 分鐘`), a deliberate trade-off; a reviewer may prefer spaces everywhere. Arrows and `›` kept with spaces. The long dash of the English source is replaced by a comma or parentheses.
- **Pronoun:** 你 (Apple zh-TW register), used only where needed.
- **Prayer names (my choice):** Chinese-Muslim 禮 series: 晨禮 (Fajr), 晌禮 (Dhuhr), 晡禮 (Asr), 昏禮 (Maghrib), 宵禮 (Isha); Sunrise 日出. Taiwan Muslim transliterations (法吉爾 etc.) are kept as `alt`, not used.
- **Optional prayers:** Tahajjud 夜間拜, Duha 上午拜; subtitles 夜間禮拜 / 上午禮拜. No settled form known.
- **Qibla = 朝向** for short labels (toolbar, tab) and **禮拜朝向** for titles and sentences. Kaaba 克爾白. Adhan 宣禮 (older Hui 邦克 as alt).
- **Fasting:** 齋戒 (fasting), 齋戒模式, 開齋 (Iftar), 封齋飯 (Suhoor meal) and 封齋截止 (suhoor deadline), 齋月 (Ramadan), 伊斯蘭曆 (Hijri; 回曆 not used).
- **Hilal:** feature name 新月觀測 (also Moon Sighting menu). Phases: 新月, 眉月, 上弦月, 盈凸月, 滿月, 虧凸月, 下弦月, 殘月.
- **Months** (Chinese Islamic tradition): 穆哈蘭姆月, 賴哲卜月, 舍爾邦月, 閃瓦魯月, 都爾黑哲月.
- **Brand** `Iqamah` Latin. No cognate entries needed (`docs/i18n/cognates/zh-Hant.json` unchanged; HMNAO, ISNA, MWL, ICOP, GPS pass the shared allowlist).
- **Plurals:** zh needs only `other`; the four substitution nodes keep their structure with `other` only; `prayerRow.a11y.adjusted` is plain, signed number kept.
- **Percent:** `Display size %lld percent` = `顯示大小百分之 %lld` (no `%` sign, avoids placeholder gate).
- **Digits:** literal English digits stay ASCII (24 小時制, 29 日, 25 公里, 3072 × 2304).
- **List separator** `a11y.listSeparator` = `，` with no trailing space (Chinese does not space after a comma).
- Gates run on a scratch copy: `apply_translations.py zh-Hant --check --require-complete` passes in the repo; in a scratch copy of the repo `check_catalogs.py --lang zh-Hant --require-glossary` exits 0.

## Uncertain items

| id / key | English | Choice | Alternatives / why unsure |
|---|---|---|---|
| tahajjud / `prayer.tahajjud` | Tahajjud | 夜間拜 | 夜禮, 夜間禮拜, 塔哈直德. No settled form known. |
| duha / `prayer.duha` | Duha | 上午拜 | 前晌拜, 朵哈. |
| ayyam-al-beed | Ayyam al-Beed | 白日齋 | 月中三日齋. Descriptive. |
| tashriq | Tashriq | 塔什里克日 | 泰什里格. Transliteration varies. |
| tasua | Tasu'a | 塔蘇阿日 | Transliteration only. |
| laylat-al-baraah | Laylat al-Bara'ah | 拜拉特夜 | 白拉特夜. |
| mabath | Mab'ath an-Nabi | 先知受命日 | 穆聖受命日 (Hui honorific; neutral form chosen). |
| arafah | Arafah | 阿拉法特日 | 阿拉法日. |
| eid | Eid (generic) | 節日; 開齋節 / 古爾邦節 | 宰牲節, 爾德. |
| month names | Shawwal etc. | 閃瓦魯月 / 穆哈蘭姆月 / 舍爾邦月 / 賴哲卜月 / 都爾黑哲月 | Taiwan usage may differ (e.g. 紹瓦爾月, 祖勒希哲月). |
| calc-umm-al-qura | Umm Al-Qura | 烏姆古拉 | 烏姆庫拉. Used for the method and the Hijri calendar variant. |
| calc-egypt `calc.method.egypt.*` | Egyptian General Authority of Survey | 埃及測量總署 / 埃及 | 埃及大地測量總署. |
| calc-jafari | Ja'fari | 賈法里 | 加法里. |
| `calc.method.karachi/tehran.name` | University of Islamic Sciences, Karachi / Institute of Geophysics, University of Tehran | 卡拉奇伊斯蘭科學大學 / 德黑蘭大學地球物理研究所 | Official Chinese names not checked. |
| `asr.method.standard`, `Standard` | Standard | 標準（沙斐儀／馬立克／罕百里） / 標準 | Plain 標準 on the watch does not name the schools. |
| `hilal.criterion.odeh/yallop` | Odeh / Yallop | 奧德 / 亞洛普 | Transliterated names; no standard Taiwan form. |
| `hilal.sighting.arcl/arcv` | Arc of Light / Arc of Vision | 光弧 / 視弧 | Astronomy terms; reviewer should confirm (月日角距 used for elongation in the S-curve text). |
| `Criterion`, `hilal.picker.criterion` | Criterion | 判定準則 | 判準, 標準 (avoided: clashes with Asr 標準). |
| HMNAO sentence | Her Majesty's Nautical Almanac Office | 英國皇家航海曆書局 | Office name rendered descriptively. |
| `Uses arc of light…` | Indian Astronomical Ephemeris | 《印度天文曆表》 | Title rendered descriptively. |
| `Friday/Saturday alone is discouraged` | discouraged (makruh) | 不建議單獨齋戒星期五 / 星期六 | 不宜, 可憎. |
| `Shia tradition: commemoration day` | | 什葉派傳統：紀念日 | Literal; check tone for Tasu'a. |
| `qiblah.panel.makkah` | Makkah al-Mukarramah | 尊貴的麥加 | 光榮的麥加. |
| `Have you moved?` | | 你是否換了所在地？ | 你搬家了嗎？ (suggests changing home). |
| `moveAlert.currentLocationFallback` | your current location | 目前所在位置 | Reads as "看來你目前在目前所在位置" in the iOS alert; the Chinese sentence is awkward when the locality is unknown. |
| `watch.qibla.facing` | You're facing Qibla ✓ | 你正面向禮拜朝向 ✓ | 你已對準禮拜朝向. |
| `watch.locationSetup.enableInSettings` | Enable location in Watch Settings | 請在手錶的設定中啟用定位 | Apple's exact wording for the Watch settings path not checked. |
| `%@: %@%lldm`, complications | Fajr: +2m, 2h 14m, 32m | `%1$@：%2$@%3$lld 分`, `2時14分`, `32分` | Compact forms; Apple uses 小時/分鐘 in full text. |
| `prayerRow.a11y.atTime`, `%@ at %@`, `at %@ · %@`, `until %@ at %@` | Fajr at 5:12 AM | `晨禮，上午 5:12` style (`%1$@，%2$@`), widgets `%1$@ %2$@`, `距離%1$@（%2$@）` | Chinese has no neat "at". |
| `Prayer haptics` | | 禮拜觸覺回饋 | Apple zh-TW says 觸覺回饋. |
| `NEXT`, `until next` | | 下一個, 距下一個 | Noun omitted; fits badge. |
| `popover.moon.*` | Waning/Waxing/1st Qtr/3rd Qtr | 漸虧/漸盈/上弦/下弦 | |
| `Implemented by` | | 開發者 | |
| `Beta` | Beta | 測試版 | Keep "Beta"? zh-TW apps often use the English word. |
| `Hijri Calendar` options | Civil / Tabular | 民用曆 / 表格曆 | Apple's own names not checked. |
| `OK` | | 好 | Apple zh-TW uses 好. |
| `Dismiss`, `Close`, `CLOSE` | | all 關閉 | Different actions share one word. |
| `Country` | | 國家或地區 | Apple zh-TW wording. |
| Apple terms | | 系統設定 → 一般 → 登入項目, 隱私權與安全性 > 定位服務 | Not verified against `.lproj` on this Mac; macOS 15+ names the pane 登入項目與延伸功能. |
| `Iqamah is free and open source…` | | Slightly adapted ("善行" for worthy cause, 清真寺 for mosque) | Neutral, not softened. |
