# Translation waves W1–W4: results (ENH-0019, Task 16)

Run on 2026-11-29. 29 languages were translated by one AI translator each (Claude Sonnet), reviewed independently by a
different model (Claude Opus, which saw only the English source and the translation), merged, and gated with
`scripts/check_catalogs.py --lang <code> --require-glossary`. **No native speaker has reviewed any language.** Every
translation ships `needs_review` and is labelled Beta (picker mark, System-row note, one-time preview notice).

Each language: 431 translatable entries (+33 mirrored copies written by the apply tool), 51 glossary terms.

| Wave | Languages |
|---|---|
| Pilot | ar |
| W1 | ur id tr fr bn fa ms |
| W2 | hi ru de es pt-BR zh-Hans sw ha |
| W3 | uz ps so az kk ta it nl |
| W4 | ja ko zh-Hant sq bs ml |

## Independent review: what it found (must-fix / should-improve / could-not-judge)

| Code | Must | Should | CNJ | Code | Must | Should | CNJ |
|---|---|---|---|---|---|---|---|
| ur | 2 | 18 | 14 | hi | 6 issues (21 entries) | 17 | 10 |
| id | 0 | 14 | 9 | ru | 3 | 23 | 11 |
| tr | 3 | 23 | 13 | de | 5 | 34 | 11 |
| fr | 2 | 7 | 10 | es | 2 | 27 | 9 |
| bn | 2 | 17 | 12 | pt-BR | 0 | 11 | 9 |
| fa | 2 | 26 | 14 | zh-Hans | 3 | 23 | 14 |
| ms | 1 | 19 | 12 | sw | 1 | 26 | 14 |
| ha | 5 | 42 | 22 | uz | 2 | 25 | 14 |
| ps | 4 | 9 | 16 | so | 9 | 22 | 20 |
| az | 1 | 13 | 17 | kk | 5 | 19 | 16 |
| ta | 11 | 39 | 14 | it | 1 | 12 | 7 |
| nl | 2 | 12 | 8 | ja | 3 | 6 | 7 |
| ko | 2 | 13 rows (100 keys) | 12 | zh-Hant | 4 | 41 | 15 |
| sq | 4 | 29 | 13 | bs | 4 | 11 | 10 |
| ml | 2 | 8 | 17 | | | | |

All must-fix and should-improve fixes were applied. Each language's `docs/i18n/waves/<code>/` holds `translations.json`,
`glossary.json`, `review.md` (full tables), `NOTES.md` (translator's doubts) and, for most, `fixes.json`.

## Recurring defects the reviewers caught (add to future checks)

- "Mute/Unmute this prayer" translated as muting the prayer itself (12+ languages) -> now names the adhan.
- The Duha ("morning") prayer subtitle read as Fajr in the language (ar-pilot, fr, hi, ru, sw, kk, ha, ml, es, bn, ...).
- Wrong sense: Hindu devotional word for Hilal Watch (hi), "jackal" for a bell tone (so), "statistics" for countdown (so),
  "theoretical" for optical aid (ps), "civilian" for the civil calendar (ha), "remembrance" for reminder (bn).
- Sunnah word that also means circumcision (sq `synet`, ms `Sunat`).
- Countdown "2h14" reading as a clock time or seconds (zh-Hans, zh-Hant, uz).
- Waning crescent forced into a self-contradiction by the glossary gate (pt-BR, es): fixed with glossary alternates.
- Korean register: the translator used polite 해요체; Apple's own Korean strings use 합니다체 (62,400 vs 1,260 endings on this Mac).
- Masculine-default address (ha, hi, it watch string): changed to neutral forms.
- Apple system-pane names written from memory where Apple has no UI for the language: kept in English.

## Open questions for a native reviewer or the owner (highest impact first)

- **Fajr label vs local timetables:** sq ("Sabahu" vs "Imsaku"), bs ("Sabah" vs "Zora"), ps (Dhuhr غرمه vs ماسپښین), tr (İmsak per Diyanet).
- **27 Rajab (Mab'ath an-Nabi):** several communities mark it as Isra/Mi'raj (uz, so, tr, ms). Owner decision whether to show a Mab'ath label at all.
- **Fiqh wording** for "discouraged" (makruh) and "forbidden" fasting days in every language; Tasu'a / Shia captions need a Shia reader (fa, ur, az, bs).
- **Ayyam al-Beed, Laylat al-Bara'ah, Tashriq, Duha, Tahajjud:** no settled form in many languages (see each NOTES.md).
- **Isha in Somali:** Cishe vs Cishaa. **Hausa:** masculine vs neutral address (25 strings reverted together if wanted).
- **Brand:** the Arabic name إقامة is shown beside "Iqamah" in standalone titles for all languages (owner decision 2026-11-29).

## Cost and time (measured from the run)

- Agent tokens: translators about 190-225K each (29 runs, about 5.9M); reviewers about 150-200K each (29 runs, about 5.1M);
  tooling and notice/brand/BUG-0086 about 0.6M. Total about 11.6M agent tokens, plus controller work.
- Wall clock: a translator takes 4-8 minutes, a reviewer 3-10 minutes; with up to 8-15 agents in parallel the 29 languages
  took about 2.5 hours end to end. A single language costs about 0.4M tokens and about 15 minutes.
