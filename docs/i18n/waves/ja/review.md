# Japanese (ja) independent review

**Verdict: needs fixes (small).** The translation is good overall: Apple Japanese UI register (です・ます sentences, noun-phrase labels), consistent katakana Islamic terms, correct school names (ハナフィー派 etc.), respectful religious wording, intact placeholders, and only the `other` plural form, which is what Japanese needs. Apple strings follow Apple's Japanese UI (Iqamahについて, Iqamahを終了, メインウインドウを開く, システム設定 > プライバシーとセキュリティ > 位置情報サービス).

Reviewed: 431 entries (mirror entries skipped because they copy their source catalog). Counts: **MUST-FIX 3, SHOULD-IMPROVE 6, COULD-NOT-JUDGE 7.** fixes.json holds 9 entries (3 must-fix + 6 should-improve). Glossary: 2 small fixes (glossary-fixes.json).

## MUST-FIX

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| It looks like you're in %@, about %@ from %@. Switch your prayer-times city? | iqamah | It looks like you're in %1$@, about %2$@ from %3$@. … | 現在地は%1$@で、%3$@から約%2$@離れているようです。… | When no place name is known, `moveAlert.currentLocationFallback` (現在地) goes into %1$@, and the sentence becomes 「現在地は現在地で…」, which makes no sense. | %3$@から約%2$@離れた%1$@にいるようです。礼拝時刻の都市を切り替えますか？ |
| You appear to be in %@, ~%@ from %@. Switch? | IqamahWatch | You appear to be in %1$@, ~%2$@ from %3$@. Switch? | 現在地は%1$@で、%3$@から約%2$@離れているようです。切り替えますか？ | Same problem: the watch app also passes the 現在地 fallback. | %3$@から約%2$@離れた%1$@にいるようです。切り替えますか？ |
| Configure triggers + reminders on iPhone or Mac | IqamahWatch | Configure triggers + reminders on iPhone or Mac | 通知のきっかけとリマインダーは、iPhoneまたはMacで設定できます | Wrong meaning. This is the Fasting Mode footnote: "triggers" are the rules that turn fasting days on (Ramadan auto-enable, weekly and annual fasts), not notification triggers. The translator also flagged this as unsure. | 断食日の設定とリマインダーは、iPhoneまたはMacで変更できます (avoids 断食の条件, which reads as the fiqh conditions of a valid fast) |

## SHOULD-IMPROVE (applied)

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| Civil | iqamah | Civil | 市民暦 | Literal calque, not an established term. The tag is `islamic-civil`. Verified on this Mac: Foundation `Locale(ja).localizedString(for: .islamicCivil)` = ヒジュラ歴（定周期、公民紀元）; the picker title already supplies ヒジュラ暦. | 定周期（公民紀元） |
| Tabular | iqamah | Tabular | 算術暦 | The tag is `islamic-tbla`. Both Civil and Tabular are arithmetical calendars, so 算術暦 does not tell them apart. Verified: Foundation gives ヒジュラ歴（定周期、天文紀元） for `.islamicTabular`. | 定周期（天文紀元） |
| Tap to set adhaan for %@ | iqamah | Tap to set adhaan for %@ | タップして%@のアザーンを設定 | This is a `.help` tooltip, the pair of "Adhaan: %@ — tap to change" (translated クリックして変更). The two should match. Tooltips appear on mouse hover, so クリック is right. | クリックして%@のアザーンを設定 |
| On launch, check … more than 25 kilometers from your saved city. | iqamah | more than 25 kilometers | 25キロメートル以上移動していた場合 | 以上 means "25 or more", but the source says "more than". The toggle label already says 25 kmを超えて. | 25キロメートルを超えて移動していた場合 |
| moon.phase.firstQuarter | iqamah | First Quarter | 上弦 | When the phase name is shown on its own, the standard is 上弦の月. The short popover label can stay 上弦. | 上弦の月 |
| moon.phase.lastQuarter | iqamah | Last Quarter | 下弦 | Same reason. | 下弦の月 |

## COULD-NOT-JUDGE (for a native reviewer)

| key | current | question |
|---|---|---|
| moon.phase.waningCrescent / waxingCrescent | 欠けていく三日月 / 満ちていく三日月 | Strictly, 三日月 is a waxing crescent, so 欠けていく三日月 reads a little oddly. Alternatives: 有明月, or descriptive forms such as 細い月. Also check whether Apple Weather's Japanese phase names should be matched. |
| popover.moon.waxing / waning | 満ち / 欠け | These read as fragments. 満ちる月 / 欠ける月 read better, but may not fit the narrow popover. Check on screen. |
| menu.moonSighting, glossary `moon-sighting` | 新月観測… | Astronomically, 新月 is the invisible conjunction, but Japanese Muslim usage often says 新月 for the hilal. 月の観測… or ヒラール観測… would match the feature name. Native or community call. |
| settings.launchAtLogin.* | システム設定 → 一般 → ログイン項目 | macOS 15 renamed the pane ログイン項目と機能拡張. The English source names "Login Items", so I kept it. |
| watch.locationSetup.enableInSettings | Watchの設定で位置情報をオンにしてください | It is not clear whether this means the watch's own 設定 app or the iPhone Watch app. Check the intent. |
| qiblah.panel.from / to | 出発地 / 目的地 | These are acceptable but sound like travel words. 現在地/基点 → マッカ could be considered. |
| calc.method.egypt.name | エジプト測量総局 | No official Japanese name is known (the translator flagged this too). |

## Glossary view (only where I disagree)

- `sunrise`: remove the alt ターリウ. It is not Japanese usage, and the Arabic term would be shurūq anyway.
- `asr`: remove the alt アッサル. It is not a recognised spelling.
- `sunni` (スンナ派): agree. It is the standard academic form; スンニ派 is a valid alt.
- `makkah` (マッカ), `ramadan` (ラマダーン), `qibla` (キブラ), `adhan` (アザーン), prayer names: agree.
- `moon-sighting`: see COULD-NOT-JUDGE. I did not change it.
- Note: the `qibla` and `adhan` alts just repeat the term. This is harmless.

After forming my own verdicts I read the translator's NOTES.md. I agree with their flagged doubts and add a confirmed fix for "triggers" and Civil/Tabular. Their fiqh wording 推奨されません for makruh weekday fasts is acceptable.
