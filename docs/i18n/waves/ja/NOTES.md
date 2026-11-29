# Japanese (ja) translation notes

Input for the independent reviewer and a future native speaker. All 431 entries are translated; every leaf is `needs_review`.

## Decisions that apply everywhere

- **Register:** Apple Japanese UI style. Sentences end in です・ます; labels and buttons are noun phrases or short verb phrases (例：「現在地を検出」). No second-person pronoun (あなた is avoided).
- **Prayer names:** katakana transliteration as used by Japanese Muslims: ファジュル, ズフル, アスル, マグリブ, イシャー; タハッジュド, ドゥハー. Sunrise is the plain word 日の出.
- **Plurals:** Japanese has only `other`. The four counted strings use a single `other` form (`%arg分`, `月齢%arg日`).
- **Latin terms:** no spaces between Japanese and Latin (Iqamahについて, Dynamic Islandとロック画面, 25 kmを超えて). A space is kept between a number and the unit `km` (25 km), as in the English source.
- **Digits:** literal digits stay ASCII (24時間表示, 29日, 13:30, 3072 × 2304).
- **Date words:** Hijri days are written month-first, e.g. シャアバーン月15日, ズル・ヒッジャ月9日.
- **Middle dot:** transliterated multi-word names use `・` for word breaks and fullwidth `＝` for Arabic "al-" hyphen (イード・アル＝フィトル).
- **Apple terms (not looked up on disk, used from memory of Apple's Japanese UI):** システム設定, 一般, ログイン項目, プライバシーとセキュリティ, 位置情報サービス, ライブアクティビティ, ロック画面, ペアレンタルコントロール. Dynamic Island stays Latin. The `LoginItems.appex` on this Mac only held search terms, so the exact Japanese Login Items name could not be confirmed.
- **Uppercase English** (CLOSE, STOP, NEXT, TIME FOR PRAYER): plain words 閉じる／停止／次／礼拝の時刻です.
- **Compass:** 北 東 南 西 北東 北西 南東 南西.

## Uncertain items

| id / key | English | Choice | Alternatives | Why unsure |
|---|---|---|---|---|
| glossary `makkah` | Makkah | マッカ | メッカ | Muslim usage is マッカ, general usage メッカ. Kept マッカ, メッカ accepted by the gate. |
| glossary `ramadan` | Ramadan | ラマダーン | ラマダン | Same, ラマダン accepted as alt but the UI uses ラマダーン. |
| glossary `laylat-al-baraah`, `mabath`, `tasua`, `ashura`, `tashriq`, `ayyam-al-beed` | Islamic observances | Phonetic katakana | Descriptive glosses (e.g. 白い日々) | No settled Japanese spelling found; native review needed. |
| glossary `dhul-hijjah` | Dhul-Hijjah | ズル・ヒッジャ | ズー・アル＝ヒッジャ, ズルヒッジャ | Spelling varies. |
| glossary `calc-egypt` / `calc.method.egypt.name` | Egyptian General Authority of Survey | エジプト測量総局 | エジプト測地局 | No official Japanese name confirmed. |
| `calc.method.isna.name` | Islamic Society of North America | 北米イスラム協会（ISNA） | 北アメリカ・イスラム協会 | Descriptive rendering. |
| `calc.method.tehran.name` | Institute of Geophysics, University of Tehran | テヘラン大学地球物理学研究所 | | Descriptive rendering. |
| `asr.method.standard`, `Standard` | Standard | 標準（シャーフィイー派／マーリク派／ハンバル派）, watch 標準 | ジュムフール | 標準 is the generic word; schools get 派. |
| `Civil` / `Tabular` | Hijri calendar variants | 市民暦 / 算術暦 | イスラム市民暦; 表形式暦 | Apple's Japanese wording for the calendar variants was not checked. |
| `moon.phase.*` | Waxing/Waning Crescent/Gibbous | 満ちていく三日月 / 欠けていく三日月 / 満ちていく凸月 / 欠けていく凸月 | Traditional names (有明月, 十三夜月 etc.) | Descriptive wording chosen; traditional Japanese names do not map one to one onto the phases. |
| `popover.moon.waxing` / `waning` | Waxing / Waning | 満ち / 欠け | 満ちる / 欠ける | Very short labels; check fit. |
| `popover.moon.firstQuarter` / `lastQuarter` | 1st Qtr / 3rd Qtr | 上弦 / 下弦 | | Standard Japanese terms, first quarter = 上弦, last = 下弦. |
| `Calibrated`, `Recalibrate` | | キャリブレーション済み / 再キャリブレーション | 調整済み (collides with 調整 = adjustment) | Chosen to avoid clash with Adjustments. |
| `Adj` / `Calc'd` / `Final` | Table column abbreviations | 調整 / 計算値 / 最終 | | `Adj` is the full word 調整 (already two characters). |
| `Her Majesty's Nautical Almanac Office…` | | 英国航海暦局（HMNAO） | | Office name rendered descriptively; the criterion name HMNAO is kept via the shared allowlist. |
| `hilal.criterion.odeh` / `yallop` | Odeh / Yallop | オデー / ヤロップ | オデ; ヤロップ | Transliteration of surnames. |
| `Hilal Watch`, `menu.moonSighting` | | ヒラール観測 / 新月観測… | 新月の観測 | Feature name translated by meaning; menu item uses the glossary term 新月観測. |
| `Hijri day offset` | | ヒジュラ暦の日数補正 | 日付のずれ | "offset" rendered as 補正. |
| `Iftar at` | | イフタール時刻 | | Label before a time; the English "at" has no direct label equivalent. |
| `Iftar lead time` / `Suhoor lead time` | | …の事前通知：%lld分前 | | Lead time rendered as "advance notice". |
| `Day-before time` | | 前夜の通知時刻 | | Interpreted from the comment (night-before reminder time). |
| `Friday alone is discouraged…`, `Saturday alone…` | | 金曜日だけの断食は推奨されません | 好ましくありません | Rendered neutrally. Fiqh wording: 推奨されません (not recommended) for makruh, owner to check. |
| `Fasting is forbidden today` | | 今日は断食が禁じられています | | Literal and neutral. |
| `Shia tradition: commemoration day` | | シーア派の伝統：追悼の日 | | Neutral, as in English. |
| `Sunnah Times` and related | | スンナの礼拝時間 | スンナ礼拝の時刻 | "Sunnah Times" are optional prayer windows; gloss kept short. |
| `prayerRow.a11y.atTime` | %1$@ at %2$@ | %1$@は%2$@ | | Reads "ファジュルは5:12"; as a VoiceOver fragment. Reorderable. |
| `until %@ at %@` | | %1$@（%2$@）まで | | Word order changes, placeholders positional. |
| `%@ at %@` (inline complication) | | %1$@ %2$@ | | No particle to keep it short. |
| `watch.qibla.face` | Face 58° NE | %1$.0f° %2$@を向く | | Verb phrase; compass point comes second. |
| `watch.qibla.turnLeft/Right` | | 左へ%.0f° / 右へ%.0f° | | Physical directions. |
| `Prayer haptics` | | 礼拝の触覚フィードバック | 礼拝のハプティクス | Apple Japanese uses 触覚（ハプティクス）. |
| `Configure triggers + reminders…` | | 通知のきっかけとリマインダー… | | "triggers" interpreted as notification triggers. |
| `prayerRow.a11y.adjusted` | adjusted %lld min | %lld分調整 | | The signed number keeps its sign. |
| `settings.language.beta` | Beta | ベータ | | |
| `OK` | | OK | | Kept Latin as Apple does (cognates/ja.json). |
| `adhaan.name.tone_*` | Alert tone names | やさしいそよ風, グラスベル, ヒーロー, ソフトピング, ライトチャイム | | Names are translated; they are display names only. |
| `Qibla`/`Qiblah` | | キブラ | | One spelling used throughout. |
| Region/script | | Japanese (Japan), Japanese script (kanji/kana) | | No region or script variant call needed. |

## Not translated

Nothing. All 431 translatable entries have a Japanese value.
