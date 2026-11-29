# Korean (ko) translation notes

Translator: Claude. Hangul script, no region variants. Register: Apple Korean style, 해요체 for sentences and
messages, noun-form labels for buttons and headers, imperative 하세요 only for direct instructions. No honorific
second person is spelled out ("you" is dropped). Plural: Korean only needs `other`; plural English keys keep their
substitution structure with an `other` form only. The 12 plural-exempt keys use 분 / 시간 (already count-neutral).
Verified in a scratch copy of the repo: `check_catalogs.py --lang ko --require-glossary` exits 0.

## Decisions that apply everywhere

- Prayer names follow Korean Muslim usage (Korea Muslim Federation / Seoul Central Mosque): 파즈르, 두흐르, 아스르, 마그립, 이샤; sunrise = 일출. Generic "prayer" (salah) = 예배 (not 기도), "Prayer Times" = 예배 시간.
- Fasting = 단식 (siyam). Alternative 금식 is more common in non-Muslim Korean.
- Brand "Iqamah" stays Latin; particles chosen for the vowel-final reading 이카마 (Iqamah는, Iqamah를, Iqamah가).
- Qibla/Qiblah = 키블라, Ka'bah = 카바, Makkah = 메카, Adhan/Adhaan = 아잔 (never "알람").
- Hilal Watch = 힐랄 관측 (glossary asks to keep Hilal where the locale uses it); "Moon Sighting" = 초승달 관측; crescent = 초승달 (waning crescent phase 그믐달).
- Hijri = 히즈라력 (Apple's own calendar name is 이슬람력; kept as alt).
- Compass letters use Hangul: 북 남 동 서, 북동 북서 남동 남서.
- Digits stay ASCII; "29th" = 29일; units written without space (25km) except before the format token (%.0f km).
- Arrows and the › chevron kept as in English (LTR language).
- Apple terms from memory, not verified on this Mac (no ko .lproj looked up): 시스템 설정, 일반, 로그인 항목, 개인정보 보호 및 보안, 위치 서비스, 잠금 화면, 실시간 현황 (Live Activities), 다이내믹 아일랜드 (Dynamic Island), 화면 모드 (Appearance). Reviewer should check these first.

## Uncertain items

| id / key | English | Choice | Alternatives / why unsure |
|---|---|---|---|
| glossary tahajjud, duha | Tahajjud, Duha | 타하주드, 두하 | No settled Korean form; 타핫주드 / 두하아 possible. |
| glossary tashriq, tasua, laylat-al-baraah, mabath | Tashriq, Tasu'a, Laylat al-Bara'ah, Mab'ath an-Nabi | 타슈리크, 타수아, 라일라툴 바라아, 마브아스 안나비 | Pure transliterations; rarely written in Korean. Descriptive glosses (e.g. 바라아의 밤) not added. |
| glossary dhul-hijjah | Dhul-Hijjah | 둘힛자 | 두 알힛자 / 둘 히자. |
| glossary shaban, rajab | Sha'ban, Rajab | 샤아반, 라자브 | 샤반 / 라잡. |
| glossary eid-al-fitr / eid-al-adha | Eid al-Fitr / al-Adha | 이드 알피트르 / 이드 알아드하 | Korean media use 라마단 종료 축제 / 희생제 / 이둘 피트르. |
| glossary suhoor | Suhoor | 수후르 | 사후르 is also used (Seoul Central Mosque); kept as alt. |
| glossary calc-egypt, `calc.method.egypt.name` | Egyptian General Authority of Survey | 이집트 일반 측량국 | 이집트 측지청 / 이집트 국립측량청; no established Korean name. |
| `calc.method.tehran.name`, `karachi.name` | Institute of Geophysics, University of Tehran / University of Islamic Sciences, Karachi | 테헤란 대학교 지구물리학 연구소 / 카라치 이슬람 과학 대학교 | Descriptive translations. |
| `Her Majesty's Nautical Almanac Office ...` | HMNAO refinement of Yallop | 영국 HM 항해력 사무소(HMNAO) | Office name translated descriptively; "Her Majesty's" dropped. |
| `hilal.criterion.odeh` / `yallop` | Odeh, Yallop | 오데, 얄롭 | Transliteration guess. |
| `moon.phase.*` | Gibbous phases | 차오르는 볼록달 / 기우는 볼록달 | Apple Weather's Korean wording not verified; 상현달/하현달 for quarters, 신월 for new moon (alt 삭). |
| `popover.moon.waxing` / `waning` | Waxing / Waning | 차오르는 달 / 기우는 달 | Longer than the English; check it fits the popover. |
| `Civil`, `Tabular` | Hijri calendar variants | 민간력, 산술력 | No fixed Korean names for these calendar variants. |
| `asr.method.standard`, `Standard` | Standard (Shafi'i/Maliki/Hanbali) | 표준(샤피이/말리키/한발리) | OK for lay users; 표준 alone on the watch. |
| `Annual: Ashura (9+10 Muharram)` | | 아슈라(무하람 9일·10일) | "+" rendered as 9일·10일. |
| `29th` / `30th` | segmented labels | 29일 / 30일 | Means "the 29th evening"; the header above says 저녁. |
| `Fasting is forbidden today` | | 오늘은 단식이 금지된 날이에요 | Fiqh wording kept neutral, no softening. 금지 = prohibited. |
| `Friday alone is discouraged...` | | 금요일에만 단식하는 것은 권장되지 않아요 | "makruh" rendered as 권장되지 않아요 (not recommended), softer than 금지; alternative 바람직하지 않아요. |
| `Shia tradition: commemoration day` | | 시아파 전통: 기념일 | Neutral. |
| `prayerRow.a11y.atTime`, `%@ at %@`, `until %@ at %@` | "X at T", "until X at T" | `%1$@ %2$@`, `%1$@ %2$@까지` | Korean drops "at"; times from the system formatter already carry 오전/오후. |
| `Optical aid`, `Optical aid needed` | | 광학 기기, 광학 기기 필요 | Short form for the share card. |
| `Prayer mat facing Qiblah direction` | | 키블라 방향을 향한 예배 매트 | 예배용 깔개 also possible. |
| `Privacy` | link text | 개인정보 처리방침 | Could be 개인정보 보호; the link is the policy. |
| `Dismiss`, `CLOSE`, `Close` | | 닫기 | Same word for all three; Apple Korean does the same. |
| `Open main window →`, `menu.openMainWindow` | | 메인 윈도우 열기 | 윈도우 (Apple macOS Korean) vs 창. |
| `Reset` / `Reset adjustments` | | 재설정 / 조정 초기화 | Mixed 재설정 and 초기화; Apple uses both. |
| `settings.launchAtLogin.*`, `error.*LocationServices*` | System Settings paths | 시스템 설정 → 일반 → 로그인 항목; 개인정보 보호 및 보안 > 위치 서비스 | From memory, not checked against macOS ko resources. |
| `error.locationServicesRestricted` | parental controls | 자녀 보호 기능이나 기기 관리 설정 | Apple's own name (스크린 타임, 콘텐츠 및 개인정보 보호 제한) not used. |
| `error.serviceInitializationFailed` | Failed to initialize %@. | 초기화하지 못했어요: %@. | Word order changed to avoid a particle after an unknown noun. |
| `notification.fasting.tomorrow.body` | Suhoor preparations begin tonight | 오늘 밤부터 수후르를 준비하세요 | Imperative form added for natural reading. |
| `betaNotice.message` | | 이 번역은 미리 보기이며... | Short, polite; ok. |
| `watch.qibla.face` | Face %1$.0f° %2$@ | `%1$.0f° %2$@ 방향` | Dropped the verb to stay short ("direction 58° NE"); 쪽 could be used. |
| `hilal.share.text` | ... via Iqamah | ... · Iqamah | "via" dropped; sentence is a share caption. |
| `Hijri day offset: %@%lld` | | 히즈라력 날짜 조정: ... | 조정 for "offset" (not 오프셋). |

## Cognates

`docs/i18n/cognates/ko.json` stays empty: HMNAO, ISNA, MWL and GPS are covered by the shared allowlist, and all other values are Hangul.
