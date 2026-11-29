# Korean (ko): independent review

Reviewer: a different model from the translator, working as the native-level linguist. This is not a native-speaker review. I formed my verdicts before reading NOTES.md.

## Verdict: needs fixes

The translation is accurate and the terminology is consistent. Placeholders are intact and the particles after the Latin brand are correct (Iqamah는/를/가). Korean needs only the plural form `other`, and that is what is used.

Two entries change meaning or tone and must be fixed. The main systemic problem is register:
- The translator wrote 해요체 throughout and called it "Apple Korean style".
- Apple's Korean UI actually uses 합니다체 / 하십시오체.
- I scanned macOS PrivateFrameworks and CoreServices `.loctable` (`ko`) for sentence endings: about 62,400 end in 합니다/습니다/십시오 and about 1,260 in 해요. Most of the 해요 hits are assistant-persona strings.
- The iOS 27.2 simulator Settings bundles show the same pattern: 2,325 against 322.
- The brief asks for "Apple Korean UI style", so every full sentence was converted.

| | count |
|---|---|
| Entries reviewed | 431 (33 mirror keys excluded; they are copied automatically) |
| MUST-FIX | 2 |
| SHOULD-IMPROVE | 13 rows. Row 1 is the register conversion, covering 85 keys. The other 12 rows are content fixes covering 13 keys |
| COULD-NOT-JUDGE | 12 |
| Entries in fixes.json | 100 |

Every changed leaf keeps the same format specifiers as before; this was checked by script. After the fixes are overlaid, no 해요체 ending remains in the merged catalog.

## MUST-FIX

| key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|
| `Annual: 6 days of Shawwal` | iqamah | Annual: 6 days of Shawwal | 매년: 샤왈 6일 | 샤왈 6일 reads as the date "6 Shawwal". Compare 샤아반 15일 = 15 Sha'ban in the next toggle. The meaning changes. | 매년: 샤왈 중 6일 |
| `Shia tradition: commemoration day` | iqamah | Shia tradition: commemoration day | 시아파 전통: 기념일 | 기념일 means a celebratory anniversary (wedding, founding day). Tasu'a is a day of mourning, so this is disrespectful in context. | 시아파 전통: 추모의 날 |

## SHOULD-IMPROVE

| # | key | catalog | English | current | problem | replacement |
|---|---|---|---|---|---|---|
| 1 | *(85 keys, listed below)* | all | full sentences, messages, hints | 해요체 (…해요, …세요, …할까요?) | Not Apple's Korean UI register (see the verdict above). | 합니다체 / 하십시오체: …합니다, …하십시오, …하시겠습니까?, …해 주십시오. Status phrases become noun forms (…할 수 없음). |
| 2 | `Civil` | iqamah | Civil | 민간력 | Apple's own Korean name for islamic-civil is 히즈라 상용력 (Foundation, `ko`). | 상용력 |
| 3 | `Keep current` | iqamah | Keep current | 현재 유지 | Unclear what is being kept. The button keeps the current city. | 현재 도시 유지 |
| 4 | `Times` | iqamah | Times | 시간 | As a bare tab title, 시간 reads as "time/hours". | 예배 시간 |
| 5 | `TIME FOR PRAYER` | iqamah | TIME FOR PRAYER | 예배 시간입니다 | An eyebrow title should be a noun phrase. | 예배 시간 |
| 6 | `calc.recommendedFor` | Core | Recommended for %@ | %@ 권장 | "캐나다 권장" is telegraphic. | %@에서 권장 |
| 7 | `notification.fasting.iftar.title` | Core | %@ Iftar approaches | %@ 이프타르가 곧 시작돼요 | Iftar is the meal or moment of breaking the fast. "Iftar starts" reads oddly; "Iftar time approaches" is what is meant. | %@ 이프타르 시간이 다가옵니다 |
| 8 | `Prayer haptics` | Watch | Prayer haptics | 예배 햅틱 | Literal. The haptic fires at prayer time. | 예배 시간 햅틱 |
| 9 | `watch.qibla.turnLeft` / `turnRight` | Watch | Turn %.0f° left/right | 왼쪽으로 %.0f° 돌리세요 | 돌리다 needs an object (rotate something). The user turns their own body or wrist. | 왼쪽/오른쪽으로 %.0f° 회전하십시오 |
| 10 | `Location needed\nfor Qibla` | Watch | Location needed for Qibla | 키블라를 위해\n위치가 필요해요 | 키블라를 위해 ("for the sake of the Qibla") is machine-literal. | 키블라 방향을 보려면\n위치가 필요합니다 |
| 11 | `Configure triggers + reminders on iPhone or Mac` | Watch | (same) | 알림 조건과 미리 알림은 … 설정하세요 | 미리 알림 is the name of Apple's Reminders app. "Triggers" here means the fasting-day rules (Ramadan auto-enable, weekly days). | 단식 일정과 알림은 iPhone 또는 Mac에서 설정하십시오 |
| 12 | `watch.locationSetup.enableInSettings` | Watch | Enable location in Watch Settings | Watch 설정에서 위치를 켜세요 | Apple's name is 위치 서비스. "Watch 설정" is not a Korean Apple name; on the watch the app is 설정. | 설정에서 위치 서비스를 켜십시오 |
| 13 | `Iqamah is free and open source. …` | iqamah | … donating to a worthy cause in your community — your local mosque, a food bank, or any charity you trust. | …가까운 모스크, 푸드 뱅크 등 믿을 수 있는 단체 가운데 뜻깊은 곳에 기부해 보세요. | "In your community" is dropped, and the list is folded into one awkward clause. | Iqamah는 무료 오픈 소스 앱입니다. 도움이 되었다면 지역 사회의 뜻깊은 곳에 기부해 주십시오. 가까운 모스크, 푸드 뱅크 또는 믿을 수 있는 자선 단체 어디든 좋습니다. |

**Keys covered by row 1 (register conversion), apart from rows 5–13 above:**
- **iqamah:**
  - A valid location is required…
  - Adhaan for %@: %@. Tap to change.
  - Adhaan: %@. Tap to change.
  - Alert for Sunrise: %@…
  - Alert: %@…
  - Audio unavailable
  - Clear all ± minute adjustments…
  - Crescent visibility follows… (the translation also gains the word 특징적인, for "characteristic")
  - Different organisations…
  - Face North…
  - Fasting is forbidden today
  - Friday alone… / Saturday alone…
  - Have you moved?
  - Her Majesty's Nautical Almanac Office…
  - Iqamah v1.6…
  - It looks like you're in %@… (바꿀까요 → 변경하시겠습니까, the same verb as the Switch button)
  - Location accuracy improved
  - Map cells…
  - No adhaan set… (×2) / No alert… (×2)
  - On launch… (×2)
  - Receive a notification…
  - Select a location first
  - Select the calculation method…
  - Shows prayer countdown…
  - Start Iqamah automatically…
  - Sunnah Times, collapsed/expanded…
  - Tap to set adhaan for %@
  - The Hanafi school…
  - Uses arc of light… / Uses crescent width…
  - We'll use your location…
  - betaNotice.message
  - hilal.share.encodeFailed / snapshotFailed
  - qibla.visionOS.worldTrackingUnsupported
  - settings.language.fallbackNotice / nextLaunchNote.iOS / restartAlert.message / restartNote.macOS
  - settings.launchAtLogin.approvalInfo / error
  - settings.location.unavailable
- **Core:**
  - every `error.*` sentence (26 keys, including the mid-string 범위여야 해요 → 범위여야 함)
  - notification.fasting.ramadanTomorrow.title/body
  - notification.fasting.tomorrow.title/body
  - notification.hilal.body
  - notification.prayerTime.body
- **Watch:**
  - You appear to be in…
  - watch.locationSetup.timedOut / unavailable
  - watch.qibla.facing
- **Widgets:**
  - both gallery descriptions (보여 줘요 → 표시합니다; 내 위치 → 현재 위치)

Labels that already end in a noun (위치 감지됨, 알림 없음, 보이지 않음, …) already match Apple's style and are unchanged.

## COULD-NOT-JUDGE (for a future native reviewer)

1. **Dynamic Island.**
   - The translator used 다이내믹 아일랜드.
   - I could not find Apple's Korean string in the macOS or iOS 27.2 simulator resources.
   - From memory, Apple Korea may keep the Latin "Dynamic Island". I did not change it.
   - Affected keys: `Live Activity (Dynamic Island)` and `Shows prayer countdown in Dynamic Island…`.
2. **`Tabular` → 산술력.** Apple has no Korean name (Foundation falls back to English). 표 형식 is the alternative.
3. **Prayer-name spellings:** 두흐르 vs 주흐르, 마그립 vs 마그리브, 수후르 vs 사후르. These need confirming against current KMF / Seoul Central Mosque timetables.
4. **단식 vs 금식** for sawm. Both are in use, and 금식 is more common in general media. I kept 단식.
5. **`qiblah.panel.makkah` 메카 알무카라마** mixes the exonym 메카 with the Arabic honorific. Alternatives are 마카 알무카르라마 and 성지 메카.
6. **Moon phases:** 차오르는/기우는 볼록달 and 신월 (vs 삭). Not verified against Apple Weather's Korean.
7. **`%@, %@. Window: %@ to %@` → 시간대.** The same word means "time zone" elsewhere in the app (error.invalidTimezone). It is readable in context, but 시간 or 허용 시간 might be clearer.
8. **`qiblah.panel.from` / `to` → 출발지 / 도착지.** These have a travel connotation. 현재 위치 / 목적지 is a possible alternative.
9. **Transliterations without a settled Korean form:** 타하주드, 두하, 타슈리크, 타수아, 라일라툴 바라아, 마브아스 안나비, 둘힛자, 아이얌 알비드. They are plausible, but a native Muslim reviewer should check them.
10. **Odeh → 오데.** 오데 vs 오다; the Arabic is عودة.
11. **Fiqh framing**, the same open items as the Arabic pilot: makruh rendered as 권장되지 않습니다; the Tasu'a framing; the 15 Sha'ban fast.
12. **`Location needed\nfor Qibla` (fix applied in row 10):** the new string is about 10 Hangul per line. Check that it fits on a 41 mm watch.

## Glossary choices

I agree with the translator on every term except the following (see `glossary-fixes.json`):
- **isha:** remove the alt 이사. It is an everyday word ("moving house", "director"). glossary.md forbids ambiguous alts.
- **hanbali:** remove the alt 한발. It means "drought" or "one step", so it has the same problem.
- **hijri:** the note said Apple's Korean calendar name is 이슬람력. It is actually 히즈라력 (Foundation `ko`), which confirms the term choice. Only the note was corrected.
- **live-activity:** 실시간 현황 is confirmed in Apple's ko loctables. I updated the note.

## On the translator's NOTES.md (read last)

- **Register:** I disagree that 해요체 is Apple's style (see the verdict above). The translator's other self-flagged doubts match my could-not-judge list.
- **Apple terms the translator checked from memory:** I confirmed 시스템 설정, 개인정보 보호 및 보안, 로그인 항목, 잠금 화면 and 실시간 현황 on this Mac. Dynamic Island is unresolved.
- **`Shia tradition: commemoration day`:** the translator called this "neutral". I disagree: 기념일 is celebratory, not neutral.
- **`Annual: 6 days of Shawwal`:** the translator did not flag it.
