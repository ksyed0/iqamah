# Translation glossary (ENH-0019)

Machine-readable source: [`glossary.json`](glossary.json). Related data:
[`cldr-plurals.json`](cldr-plurals.json) (required plural forms) and
[`untranslatable.json`](untranslatable.json) (allowlist). Gates:
`python3 scripts/check_catalogs.py --lang <code>…` (spec §6.4).

> **Status: v1 draft.** Claude wrote v1 (Task 14), including every Arabic entry.
> **No native speaker has reviewed it.** Every translation is `"status": "draft"`.
> The independent review pass (Task 15 step 2, run with a different model or
> configuration from the translator) must check the glossary before the Arabic
> catalog is translated against it. The owner is not a blocking approver.
>
> **Task 15a additions (draft, Arabic only):** `kaaba` (Ka'bah → الكعبة),
> `shia` (Shia → الشيعة), `sunni` (Sunni → أهل السنة; bare السنة is not an alt)
> and `live-activity` (Live Activity → النشاط المباشر, Apple's own Arabic name).
> They were needed by the Arabic pilot and were missing from v1.
>
> **Task 15c (after the independent 15b review):** Arabic brand fixed as Latin
> "Iqamah"; Laylat al-Bara'ah → ليلة النصف من شعبان (alt ليلة البراءة); plural
> school names (الشافعية، المالكية، الحنابلة، الحنفية) and ترائي/رصد الهلال,
> البعثة النبوية, أهل السنة والجماعة added as alts; digit policy in rule 8.

## 1. Normative rules

1. **Prayer names follow the locale's established convention** where one exists.
   Spec examples: Turkish İmsak / Öğle / İkindi / Akşam / Yatsı; Indonesian
   Subuh / Zuhur / Asar / Magrib / Isya. Where a locale has no established
   convention, use the standard Arabic transliteration (Fajr, Dhuhr, Asr,
   Maghrib, Isha). Entries for other languages are added per wave (Task 16).
   Do not invent a convention: if you are not sure one exists, transliterate and
   say so in the term's `note`.
2. **Arabic (`ar`):** prayer names are the Arabic words themselves:
   الفجر، الشروق، الظهر، العصر، المغرب، العشاء (and التهجد، الضحى).
3. **One spelling per locale.** The English UI uses two spellings for some
   terms (Qibla/Qiblah, Adhan/Adhaan). A translation uses one form consistently.
4. **Calculation methods are proper names.** MWL, ISNA, Egyptian, Umm Al-Qura,
   Karachi, Tehran and Ja'fari are names of organisations, cities or schools.
   Use the organisation's established name in the locale if it has one (e.g.
   Arabic رابطة العالم الإسلامي), otherwise transliterate per locale. Acronyms
   (MWL, ISNA, HMNAO) may stay as-is in any script.
5. **Asr jurisprudence:** "Standard" is the Shafi'i/Maliki/Hanbali method and
   "Hanafi" the Hanafi method. Translate the *meaning* of "Standard" (it is not a
   brand); keep "Hanafi" as the school's name.
6. **Brand:** "Iqamah" is the app's name. Keep it, or use the locale's
   established logotype. The religious meaning of iqamah is not used in the UI
   today. **Arabic decision (Task 15c):** keep the Latin "Iqamah" (إقامة also
   means "residence"); the owner may revisit.
7. **Religious terms are highest-risk.** Do not paraphrase them into generic
   words ("alarm" for Adhan, "breakfast" for Iftar, "moon" for Hilal).
8. **Hijri months and days** (Muharram, Rajab, Sha'ban, Ramadan, Shawwal,
   Dhul-Hijjah; Arafah, Ashura, Tasu'a, Tashriq, Ayyam al-Beed, Eid) use the
   locale's established names. In Arabic the grammatical case follows the
   sentence (e.g. 9 ذي الحجة).

   **Digit policy (one rule for every language):** digits written literally in
   the English source (24-Hour Time, 25 km, 29th, 15 Sha'ban, 13:30, 3072 × 2304)
   stay ASCII digits in the translation; numbers produced by a format specifier
   (`%lld`, `%@` from a formatter) follow the locale's numbering system. Never
   hard-code Arabic-Indic or other native digits in a translation.

## 2. Schema (`glossary.json`)

```json
{ "id": "fajr", "en": "Fajr", "en_alt": ["…"], "kind": "prayer | islamic-term | app-term",
  "usage": "…", "scope_keys": ["…"],
  "translations": { "ar": { "term": "الفجر", "alt": ["فجر"], "note": "…", "status": "draft" } } }
```

- `en_alt` (optional): other English surface forms that occur in the catalogs.
- `scope_keys` (optional): limit the gate to these catalog keys (for generic
  English words such as "Standard").
- `required` (optional, default `true`): set `false` to exempt a term from the
  per-language coverage rule below (for a term some languages genuinely lack).
- A language with **no** entries in `translations` is not yet covered: the
  `glossary-term` gate skips it (`check_catalogs.py --require-glossary` turns
  that into a `glossary-missing` failure, the wave-merge setting). A language
  with **some** entries must cover **every required term** (one `glossary-missing`
  failure per absent term). `export_for_translation.py <code>` lists the required
  term ids; a translator supplies them in `docs/i18n/waves/<code>/glossary.json`
  and `apply_translations.py <code>` merges them as `draft` (see
  [`WAVE_PROCEDURE.md`](WAVE_PROCEDURE.md)).
- Languages may add their own `alt` forms (stems, clitic or case forms, spelling
  variants); the matching normalisation per language is in §3 step 3.
- `status`: `draft` until the independent review; `reviewed` after it;
  `native-reviewed` only with a recorded native review.

## 3. `glossary-term` gate: exact matching rule

For each language L, each catalog entry with `shouldTranslate` ≠ false, each
English leaf value (the plain `stringUnit` or each plural/device variant) and
each glossary term T that has `translations[L]`:

1. **Normalise the English source:** remove format specifiers (`%@`, `%1$lld`,
   `%.0f`, `%#@name@`, …, and `%%`), apply Unicode NFC, replace ’ with '.
2. **Does T apply?** T applies if `scope_keys` is absent or contains the key,
   and any form in `[en] + en_alt` matches the source case-insensitively as a
   whole word: regex `(?<!\w)FORM(?!\w)` (Python `re`, Unicode `\w`). Hyphens,
   apostrophes, spaces and punctuation are boundaries, so "Hijjah" does not
   match inside "Dhul-Hijjah" unless it is itself a form.
3. **Normalise the translation and the candidates** (`term` + `alt`): NFC;
   remove Arabic tashkeel (U+064B–U+0652, U+0670) and tatweel (U+0640); fold
   أ إ آ ٱ to ا, ى to ي, ة to ه, ئ and ؤ to ء (for matching only); casefold.
   **Other languages** (`ar` keeps the rule above exactly): every other language also gets invisible format characters
   (ZWSP, ZWNJ, ZWJ, LRM, RLM, bidi embeddings and isolates) removed, NBSP read as
   a space, and apostrophe variants (’ ʼ ʻ ‘ ` ´) folded to '. Persian, Urdu and
   Pashto (`fa ur ps`) additionally fold ی ې ۍ ے ۓ to ي, ک to ك and ہ ھ ۀ ە ۃ to ه.
   Latin-script languages are diacritic-insensitive (İkindi = ikindi = Ikindi); other
   scripts keep their combining marks (Devanagari matras, Tamil, Malayalam, Hangul).
4. **Pass** if any normalised candidate is a **substring** of the normalised
   translation (substring, not word match, because of Arabic clitics such as
   للفجر and scripts without spaces). Otherwise the gate fails with
   `glossary-term` and names the term id.

Alternatives must not be ambiguous words: bare سنة/السنة ("year") is not an
alt of Sunnah, فطور ("breakfast") is not an alt of Iftar, bare رؤية ("seeing")
is not an alt of Moon Sighting, and قياسي is not an alt of the Asr "Standard"
method (الجمهور). Regression tests pin these.

Known limit: a short stem can match inside an unrelated word (e.g. ظهر inside
يظهر). The gate catches a missing term; it does not prove correct usage —
that is the review pass's job.

## 4. Other gates (summary)

| Gate | Fails when |
|---|---|
| `missing-key` | an entry (not `shouldTranslate: false`) has no localization for L |
| `empty-value` | a localized leaf value is empty or whitespace |
| `placeholder-mismatch` | specifiers differ from the English leaf (see script docstring) |
| `plural-categories` | a plural variation lacks a category required by `cldr-plurals.json`, or English is plural and L is a plain string, unless L is in `plain_ok` of `cldr-plurals.json` (nouns do not inflect after numerals: tr fa az uz kk bn id ms zh ja ko) |
| `plural-needed` | L has more than two CLDR categories (ar, ru, bs, fr, es, it, pt), the English value has an integer specifier, neither side has plural variations and the key is not in [`plural-exempt.json`](plural-exempt.json) |
| `plural-exempt-stale` | a `plural-exempt.json` entry no longer matches a non-plural integer key |
| `untranslated-english` | value equals English and is not allowlisted |
| `wrong-script` | non-Latin-script language and no letter of the expected script |
| `glossary-term` | rule in §3 |
| `glossary-missing` | L has glossary entries for some but not all required terms (or none, with `--require-glossary`) |
| `cognates-schema` | `docs/i18n/cognates/<L>.json` is malformed (see [`WAVE_PROCEDURE.md`](WAVE_PROCEDURE.md) §5); its words also pass `untranslated-english` / `wrong-script` for L |
| `mirror-drift` | a key in several catalogs has different English or L values |
| `state` | a localized leaf has state other than `translated` / `needs_review` |

English entries with state `new` (Xcode's state for extracted multi-placeholder
format keys whose `en` value was made positional) are accepted.
`docs/i18n/NEEDS_REVIEW.<code>.md` is generated by `scripts/gen_needs_review.py`
from `needs_review` states; never edit it by hand.
