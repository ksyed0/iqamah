# zh-Hant independent review

Reviewer: Claude (Opus 5.5), a different model from the translator. This is not a native review. I reviewed every entry before reading the translator's NOTES.md. I wrote the fixes afterwards, and the `moveAlert.currentLocationFallback` fix came from the translator's own flag. I used the reviewed zh-Hans review only for the four known problem patterns that the brief named.

## Verdict

**Needs fixes (minor).** The translation is clean Traditional Chinese. Every Han character is in Big5, and I found no Simplified leftovers. I also checked the one-to-many conversions (後/后, 發/髮, 裡/里, 麵/面, 幹/乾/干): every 里 is 公里 and every 面 is 面向/畫面/錶面/地平線以下 and the like, so all are correct. The text has no Mainland vocabulary such as 信息, 默認, 設置, 保存, 軟件, 數據, 視頻, 屏幕, 窗口, 點擊, 登錄, 通過, 獲取 or 菜單. Taiwan/Apple zh-TW terms are used throughout: 儲存, 分享, 設定, 資料庫, 影像, 匯出, 偵測, 載入, 視窗, 登入項目, 隱私權與安全性, 定位服務, 即時動態, 動態島, 鎖定畫面, 錶面, 觸覺回饋, 已選取, 國家或地區, 好, 你. Placeholders are intact, and plural nodes correctly carry only `other`. I found nothing doctrinally wrong.

There is one systematic Mainland carry-over: **輕點** (Apple zh-CN 轻点). Apple zh-TW says **點一下**. In addition, three of the four zh-Hans must-fix problems came back, and so did the suhoor label.

| | Count |
|---|---|
| Entries reviewed | 431 (mirrors are not counted separately) |
| MUST-FIX | 4 |
| SHOULD-IMPROVE (all applied in fixes.json) | 41 entries (16 of them are the 輕點 → 點一下 change) |
| COULD-NOT-JUDGE | 15 |
| Glossary changes | none (no glossary-fixes.json) |

fixes.json holds 45 entries. A script checked that every fixed value keeps the original specifier multiset. Fixes are placed only under the catalog where translations.json has the key; mirrors are left to the apply script.

## MUST-FIX

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `prayerRow.a11y.nextPrayer` | iqamah | next prayer | 下一個禮拜 | In Taiwan, 下一個禮拜 / 下禮拜 is the everyday word for "next week". VoiceOver would say "晨禮，上午 5:12，下一個禮拜". This string is also inconsistent with 下次禮拜, which is used elsewhere. | 下次禮拜 |
| `complication.countdown.hoursMinutes` | IqamahWatchWidget | %1$lldh %2$lldm | %1$lld時%2$lld分 | 2時14分 reads as the clock time 2:14, not a duration. | %1$lld小時%2$lld分 |
| `watch.qibla.face` | IqamahWatch | Face %1$.0f° %2$@ | 面向 %1$.0f° %2$@ | This gives "面向 58° 東北". Chinese puts the direction before the degrees. | 面向%2$@ %1$.0f° (positional args reordered; gives 面向東北 58°) |
| `fasting.label.suhoor` | IqamahCore | Suhoor | 封齋飯 | This label replaces "Fajr" at the moment the fast begins. Its partner label is 開齋, a time and not 開齋飯. Chinese-Muslim timetables pair 封齋 / 開齋, and the banner already says 封齋截止. 封齋飯 names the meal, which is already over at that point. | 封齋 |

## SHOULD-IMPROVE (applied)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| 16 "Tap to…" strings: `Adhaan for %@: %@. Tap to change.`, `Adhaan muted — tap to unmute`, `Adhaan on — tap to mute`, `Adhaan: %@ — tap to change`, `Adhaan: %@. Tap to change.`, `Alert for Sunrise: %@. Tap to change.`, `Alert: %@. Tap to change.`, `Face North, then tap to set Qibla direction`, `No adhaan set for %@. Tap to set.`, `No adhaan set. Tap to set.`, `No alert for Sunrise. Tap to set.`, `No alert set. Tap to set.`, `Sunnah Times, collapsed/expanded…` (2), `Tap to set adhaan for %@`, `watch.locationSetup.unavailable` | iqamah / IqamahWatch | Tap to … | 輕點即可… | 輕點 is the Apple zh-CN verb (轻点), carried over from zh-Hans. Apple zh-TW user guides and VoiceOver say 點一下 / 點兩下. | 點一下即可… (rest unchanged) |
| `Qiblah` | iqamah | Qiblah | 朝向 | On its own as a toolbar title, 朝向 reads as generic "orientation" (glossary rule 7). All other Qibla strings use 禮拜朝向. | 禮拜朝向 |
| `Times` | iqamah | Times | 時間 | The tab title is too generic. | 禮拜時間 |
| `until next` | iqamah | until next | 距下一個 | It dangles ("until the next one"). | 距下次禮拜 |
| `Calc'd` | iqamah | Calc'd | 計算 | 計算 is a verb, and it is the same as the `Calculation` header. The column holds a value. | 計算值 |
| `Calc'd → adj → Final` | iqamah | Calc'd → adj → Final | 計算 → 調整 → 最終 | It should match the column header. | 計算值 → 調整 → 最終 |
| `Mute all adhaan` | iqamah | Mute all adhaan | 全部宣禮靜音 | It reads as a status ("all muted"), not an action. | 將全部宣禮靜音 |
| `Mute Adhaan` | iqamah | Mute Adhaan | 宣禮靜音 | Same problem. | 將宣禮靜音 |
| `Mute this prayer` | iqamah | Mute this prayer | 將此禮拜靜音 | 此禮拜 can be heard as "this week" (這禮拜). It also says the prayer is muted rather than its adhaan. | 將此禮拜的宣禮靜音 |
| `Unmute this prayer` | iqamah | Unmute this prayer | 取消此禮拜靜音 | Same problem. | 取消此禮拜的宣禮靜音 |
| `Time until %@: %@` | iqamah | Time until %1$@: %2$@ | 距離%1$@：%2$@ | 距離X：… is clipped, and 距離 alone suggests "distance to". | 距離%1$@還有 %2$@ |
| `On launch, check … if you've moved.` | iqamah | …offer to switch cities if you've moved. | 若你已移動 | 你已移動 means "you physically moved (just now)", not "relocated". | 啟動時檢查你目前的位置，若位置已改變，則建議切換城市。 |
| `Friday alone is discouraged…` | iqamah | | 不建議單獨齋戒星期五，… | 齋戒 + date as the object is unidiomatic. | 不建議只在星期五齋戒，可考慮加上星期四或星期六。 |
| `Saturday alone is discouraged…` | iqamah | | 不建議單獨齋戒星期六，… | Same problem. | 不建議只在星期六齋戒，可考慮加上星期五。 |
| `sunnah.duha.subtitle` | iqamah | Morning Prayer | 上午禮拜 | It repeats the name 上午拜, so VoiceOver reads "上午拜，上午禮拜". 副功拜 (nafl) says what the prayer is. This matches reviewed zh-Hans. | 上午副功拜 |
| `sunnah.tahajjud.subtitle` | iqamah | Night Prayer | 夜間禮拜 | Same duplication with 夜間拜. | 夜間副功拜 |
| `e.g. 1:30 PM` | iqamah | e.g. 1:30 PM | 例如 下午 1:30 | There is a stray space between Han words. The zh-TW system time format is 下午1:30. | 例如：下午1:30 |
| `moveAlert.currentLocationFallback` | iqamah | your current location | 目前所在位置 | It is inserted into "看來你目前在%1$@…", which gives "看來你目前在目前所在位置". The translator flagged this as well. | 新的地點 (gives 看來你目前在新的地點，距離台北約 42 公里) |
| `e.g. 13:30` | iqamah | e.g. 13:30 | 例如 13:30 | This caption toggles with the 1:30 PM caption, so it must match it. | 例如：13:30 |
| `qiblah.panel.from` | iqamah | From | 出發地 | 出發地 means a travel departure point. The panel label shows the user's own city. | 所在地 |
| `A Free App for the Community` | iqamah | A Free App for the Community | 為社群打造的免費 App | In Taiwan, 社群 suggests an online or social group, but the source means the local community (mosque, food bank). The body text already uses 社區. | 為社區打造的免費 App |
| `Iqamah is free and open source…` | iqamah | …donating to a worthy cause in your community… | 捐助…值得支持的善行 | "Donate to a good deed" is unidiomatic. This is the same pattern the zh-Hans review fixed. | Iqamah 免費且開放原始碼。如果它對你有幫助，請考慮捐款給你所在社區中值得支持的公益團體，例如當地的清真寺、食物銀行，或任何你信任的慈善機構。 |
| `notification.prayerTime.body` | IqamahCore | It is time for %@ | %@ 時間到了 | %@ is a Han prayer name, so the space is wrong (the rest of the catalog leaves no space). | %@時間到了 |
| `notification.prayerTime.watchTitle` | IqamahCore | Time for %@ | %@ 時間 | A bare "晨禮 時間" does not say the time has come. There is also a stray space. | %@時間到 |
| `error.invalidPrayerTime` | IqamahCore | Invalid time calculated for %1$@: %2$@ | %1$@ 的時間… | Stray space before 的. | %1$@的時間計算結果無效：%2$@ |
| `calc.recommendedFor` | IqamahCore | Recommended for %@ | 建議用於 %@ | %@ is a Han country name (建議用於 加拿大). | 建議用於%@ |

## COULD-NOT-JUDGE (for a native reviewer)

| key / term | current | question |
|---|---|---|
| `from %@` (Qiblah subtitle) | 自%@出發 | 出發 suggests a trip. Would 從%@ or 位於%@ be better? |
| `complication.countdown.minutes` | %lld分 | "32分" is probably clear on a countdown complication. Would 32分鐘 be better if it fits? |
| tahajjud / duha | 夜間拜 / 上午拜 | Is there a settled Taiwan Muslim name (e.g. 夜間副功拜, 前晌拜)? |
| ayyam-al-beed | 白日齋 | 白日 = "daytime" in ordinary Chinese. Is 月中三日齋 clearer, or is 白日齋 actually used? |
| laylat-al-baraah | 拜拉特夜 | Taiwan/Hui usage may be 白拉特夜 or 白拉提夜. |
| month names | 閃瓦魯月, 舍爾邦月, 賴哲卜月, 都爾黑哲月, 穆哈蘭姆月 | These are the Chinese Islamic Association forms. Does the Chinese Muslim Association in Taiwan use the same ones? |
| `qiblah.panel.makkah` | 尊貴的麥加 | Natural, or machine-literal? Alternatives: 聖城麥加, 光榮的麥加. |
| `Shia tradition: commemoration day` | 什葉派傳統：紀念日 | For Tasu'a, would 哀悼日 fit better? |
| `Civil` / `Tabular` / `Umm Al-Qura` (Hijri calendar) | 民用曆 / 表格曆 / 烏姆古拉 | Check against Apple's zh-TW calendar names (Language & Region). |
| `Hijri Calendar` | 伊斯蘭曆曆法 | The doubled 曆曆 is grammatical but clunky. Would 伊斯蘭曆類型 be better? |
| calc-mwl | 世界穆斯林聯盟 | Chinese media also use 伊斯蘭世界聯盟. |
| `Have you moved?` | 你是否換了所在地？ | It is understandable but stiff. A native speaker may prefer another phrasing. |
| `Suhoor ends` | 封齋截止 | I kept it and aligned the label to 封齋. Would 封齋時間 read better? |
| Apple paths `系統設定 → 一般 → 登入項目` | | macOS 15+ calls the pane 登入項目與延伸功能. The English source says Login Items, so I kept it. |
| half-width parentheses in `Hi-res (3072 × 2304)`, `(A–F)`, `北美伊斯蘭協會 (ISNA)` | | Elsewhere the catalog uses （）. This is acceptable around Latin text; a native reviewer can unify it. |

## Glossary view

- **suhoor → 封齋飯**: I agree for the meal. For the time label and the deadline, use 封齋 (already an alt). That has been applied to the label. No glossary change is needed, because the gate passes on the alt.
- **qibla → 朝向**: I agree as the stem, but the UI should always use 禮拜朝向 (applied to the toolbar `Qiblah`).
- **eid → 節日**: it only shims the gate, because no string uses bare "Eid". If one is ever added, never render it as plain 節日.
- **shafii → 沙斐儀**: already correct. The zh-Hans review had to change this one; here no change is needed.
- I agree with the rest: the 禮 series (晨禮 晌禮 晡禮 昏禮 宵禮), 宣禮, 開齋, 齋月, 伊斯蘭曆, 聖行, 克爾白, 哈乃斐/馬立克/罕百里, 什葉派/遜尼派, 先知受命日 (the neutral form suits the Shia-method toggle) and 即時動態.

## Translator's flagged doubts (read after the verdicts)

- The translator listed **輕點** as a Taiwan term. I disagree: it is Apple's zh-CN verb, and zh-TW uses 點一下. This is the main conversion artefact.
- I agree with these flags and fixed them: `moveAlert.currentLocationFallback`, the compact complication forms (the hours one was fixed; the minutes one is listed under could-not-judge), `NEXT`/`until next` (only `until next` was changed; the bare 下一個 badge is fine), and `Friday/Saturday alone`.
- I kept these: 測試版, 開發者, 判定準則, 光弧/視弧, 漸虧/漸盈, 好, all three 關閉, 國家或地區, 禮拜觸覺回饋, the 打開 wording, and the `%1$@，%2$@` "at" pattern.
