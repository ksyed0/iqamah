# Translation wave procedure (ENH-0019, spec §4 and §6.4)

How a language goes from "not started" to "shipped as Beta". The procedure is the same for every one of the 29
languages after the Arabic pilot (`ar`), so 29 translator agents can each work on ONE language in parallel and a
controller merges and gates them. Per-language facts live in [`languages.json`](languages.json); the
pilot's lessons are in [`ar-pilot/TRANSLATION_NOTES.md`](ar-pilot/TRANSLATION_NOTES.md) and
[`../LESSONS.md`](../LESSONS.md).

Languages (catalog / `.lproj` codes). W1 `ur id tr fr bn fa ms`; W2 `hi ru de es pt-BR zh-Hans sw ha`;
W3 `uz ps so az kk ta it nl`; W4 `ja ko zh-Hant sq bs ml`. Script and region calls: `uz`, `az`, `bs` Latin; `kk`
Cyrillic; `es` Latin-American neutral; `fa` Iran. RTL: `ar ur fa ps`. Held (low resource, do not gate a
release): `ps so ha uz kk az sq bs ml`.

## Roles and the one rule that makes parallel work safe

| Role | May write | Must not touch |
|---|---|---|
| Translator (one per language) | `docs/i18n/waves/<code>/translations.json`, `.../glossary.json`, `docs/i18n/cognates/<code>.json` (its own three files), optional `docs/i18n/waves/<code>/NOTES.md` | any `.xcstrings`, `glossary.json` (the shared one), other languages' files |
| Reviewer (a different model from the translator, sees only source and translation) | `docs/i18n/waves/<code>/review.md` | everything else |
| Controller | applies, gates, merges, commits | |

Translators never edit the shared catalogs. Only `apply_translations.py` does, one language at a time, so merges
never conflict.

## Steps

All commands run from the repository root.

### 1. Export the work package

```bash
python3 scripts/i18n/export_for_translation.py <code>        # writes docs/i18n/waves/<code>/work.json
```

`work.json` is deterministic. Per production catalog (the six in `check_catalogs.CATALOGS`) and per translatable
key it holds the English node, the translator comment, placeholders, the plural categories the language needs,
the Arabic translation as a worked example of structure (`ar_example`), the glossary terms that apply, and mirror
notes (`mirror_of` / `also_in`). Entries marked `shouldTranslate: false` are not exported. The `glossary` section
lists every required term id. Read the field list in the docstring of `scripts/i18n/export_for_translation.py`.

### 2. Glossary first

Fill `docs/i18n/waves/<code>/glossary.json` for EVERY required term id in `work.json` (`glossary.required_term_ids`):

```json
{
  "fajr":  { "term": "<the word in the language>", "alt": ["<other accepted forms / stems>"], "note": "<convention or doubt>" },
  "qibla": { "term": "…", "alt": [], "note": "" }
}
```

Rules are in [`glossary.md`](glossary.md): prayer names follow the locale's established convention (Turkish İmsak,
Öğle, İkindi, Akşam, Yatsı; Indonesian Subuh, Zuhur, Asar, Magrib, Isya), otherwise the standard transliteration;
say in `note` when you are unsure a convention exists. Religious terms are the highest risk: never paraphrase Adhan
into "alarm", Iftar into "breakfast", Hilal into "moon". `alt` must not contain ambiguous bare words (the glossary
gate matches by substring). Every entry is stored with status `draft`.

### 3. Translate

Write `docs/i18n/waves/<code>/translations.json`:

```json
{
  "<catalog path from work.json>": {
    "<key>": { "stringUnit": { "state": "translated", "value": "…" } },
    "<plural or substitution key>": { "…": "the exact JSON that goes under localizations[<code>], same shape as ar_example" }
  }
}
```

* Each node is exactly what goes under `localizations["<code>"]`: `stringUnit`, `variations` (plural / device)
  and/or `substitutions`, shaped like the English node and like `ar_example`. State is overwritten by the tool
  (always `needs_review`), so any value is accepted.
* Give a mirrored key once, under the catalog `work.json` lists it in (the key's `also_in` names the copies); the
  tool writes it identically to all catalogs. If you give the key in several catalogs the nodes must be equal.
* Do not provide anything for keys that are not in `work.json` (`shouldTranslate: false`: brand glyphs,
  punctuation, number formats).
* Plurals: use exactly the categories in the entry's `plural_categories` (CLDR; `zero` is always accepted). Where an
  entry has `plural_required: true` the English is a plain string with a count but the language needs more than two
  forms: supply `variations.plural` (see ar `prayerRow.a11y.adjusted`). Where `plain_allowed: true` a plain string
  is a legitimate translation of an English plural (nouns do not inflect after a numeral: id ms zh ja ko tr az uz
  kk fa bn); you may still give plural forms.
* Placeholders: same set and types as English; positional specifiers (`%1$@`) may be reordered.

### 4. Quality rules (from the Arabic pilot and its independent review)

1. **Digits.** Digits written literally in the English source (24-Hour Time, 25 km, 29th, 13:30) stay ASCII digits
   in the translation; numbers produced by a format specifier follow the locale's numbering system. Never
   hard-code native digits.
2. **Bidi (RTL languages, and any string that mixes scripts).** Do not start a sentence with the Latin brand or
   another Latin word (the first strong character sets the paragraph direction): word it so it starts in the
   language's script (Arabic example: "تطبيق Iqamah …"). A signed number (`+5`, `-3`) next to a specifier needs
   U+200E (LRM) before it so the sign stays on the correct side. Flip direction arrows (`→` becomes `←`); `›` is
   Bidi-mirrored and stays. Physical left/right instructions (Qibla "turn left") are not mirrored. Put a regular
   space between a number and a count-neutral unit abbreviation.
3. **Plurals.** Provide EVERY category the language needs; in signed counts (adjustments, offsets) keep the
   number in every form so a minus sign is never dropped. Check the grammar of each form with a real number
   (Russian 21 / 22 / 25, Arabic 2 / 3 / 11 / 100). Count-neutral abbreviations are used where a key is
   plural-exempt (`min`, `h`).
4. **Apple terms.** Use Apple's own wording for system UI the strings point to (System Settings, General, Login
   Items, Live Activities, Dynamic Island, lock screen). Look it up in Apple's resources on this Mac or the
   simulator (`.lproj` of System Settings or Settings in the target language); if it cannot be found, keep the
   English product name and write it in `NOTES.md`. iPhone, Mac, Apple Watch stay Latin.
5. **Brand.** "Iqamah" stays Latin; standalone titles are composed by the `Brand` type, not by translation.
6. **Compass letters** and other single-letter abbreviations are translated into the language's script (the
   allowlist exempts `compass.*` only for Latin-script languages).
7. **Uppercase-styled English** (CLOSE, NEXT, TIME FOR PRAYER): translate to natural words; scripts without case
   use plain words.
8. **Fiqh wording** (fasting rulings, Tasu'a, Tashriq, 15 Sha'ban): translate faithfully and neutrally; flag any
   doubt in `NOTES.md` for the owner. Do not soften or add rulings.
9. **Register.** Neutral modern standard language of the locale; no slang; imperative or polite form consistent
   across the app. Short strings (watch, widgets, compass) get the shortest natural form.
10. **Persisted names.** Display names that are persisted keep their stable ids; only the display text is
    translated (BUG-0086 lesson), nothing to do for the translator beyond translating the catalog value.
11. Record every doubt (register, term choice, ambiguity) in `docs/i18n/waves/<code>/NOTES.md` as a table like
    `ar-pilot/TRANSLATION_NOTES.md`; it is the reviewer's input.

### 5. Cognate allowlist

A Latin-script word that is legitimately identical to English in the language (a loanword, proper name or unit that
the locale does not change) fails `untranslated-english` unless it is allowed. Do not edit the shared
`untranslatable.json`; add it to your own `docs/i18n/cognates/<code>.json`:

```json
{
  "values": [ { "value": "Normal", "reason": "German loanword, same spelling" } ],
  "keys":   [ { "key": "compass.N", "reason": "N is the German abbreviation for Nord" } ]
}
```

* `values`: one word each (letters, `'` and `-`), compared case-insensitively; a string passes when every Latin
  word of it is allowlisted (shared allowlist plus this file). Also used by `wrong-script` for non-Latin
  languages (a Latin product word kept inside a Cyrillic string).
* `keys`: exempts a whole catalog key.
* Every entry needs a `reason` a reviewer can check. A file with `"values": []` and `"keys": []` is valid (the
  starting state). Schema errors are reported as `cognates-schema`.

### 6. Independent review (a different model)

The reviewer sees only the English source and the translation (`work.json` plus the three side files), never the
translator's reasoning, and reports a table like `.superpowers/sdd/2026-11-27-i18n-sdk-duo-xcuitest/task-15b-review.md`:
MUST-FIX (wrong meaning, ungrammatical plural form, doctrinal or respect problem, bidi bug), SHOULD-IMPROVE,
optional polish, glossary changes, and "could not judge". The translator (or controller) applies every must-fix and
should-improve to the side files, never to the catalogs, and records skips with a reason. The pilot's review found 5
must-fix errors the translator's own pass missed: this step is not optional (LESSONS: Independent translation
review).

### 7. Apply (controller)

```bash
python3 scripts/i18n/apply_translations.py <code> --check            # validate only, writes nothing
python3 scripts/i18n/apply_translations.py <code>                    # merge into the six catalogs + glossary.json
python3 scripts/i18n/apply_translations.py <code> --check --require-complete   # nothing missing?
```

Validation (nothing is written unless everything passes): the key exists in its catalog and is translatable; the
node has the shape of the English node (stringUnit, substitution names / `argNum` / `formatSpecifier`, plural
categories required by CLDR for the language; an English plural may become a plain string only for `plain_ok`
languages; a plain English string may become a plural group); no `shouldTranslate: false` key; mirrored copies are
equal. The tool forces every state to `needs_review`, writes mirror copies identically to all catalogs, changes only
`localizations["<code>"]` (other languages and unrelated entries are byte-identical, formatting is Xcode's), and is
idempotent. The glossary side file (when present) must cover every required term and is merged as `draft` (an
unchanged entry keeps its review status).

### 8. Gates

```bash
python3 scripts/check_catalogs.py                                   # source gates, six catalogs
python3 scripts/check_catalogs.py --lang <code> --require-glossary  # language gates (exit 0 required)
python3 scripts/check_catalogs.py --lang ar                         # the pilot must stay green
python3 -m unittest discover -s scripts/tests
cd Packages/IqamahCore && swift test
```

Gates: missing-key, empty-value, state, placeholder-mismatch, plural-categories, plural-needed,
untranslated-english, wrong-script, glossary-term, glossary-missing, cognates-schema, mirror-drift (docstring of
`scripts/check_catalogs.py` and [`glossary.md`](glossary.md) §4). Fix failures in the side files, re-apply, re-gate.
The CLDR table behind the plural gates is verified against real CLDR (`scripts/i18n/verify_cldr_plurals.py --fetch`,
source and date are recorded in `cldr-plurals.json`).

### 9. NEEDS_REVIEW list

```bash
python3 scripts/gen_needs_review.py --lang <code>        # writes docs/i18n/NEEDS_REVIEW.<code>.md (never edit by hand)
```

Every leaf of a new language is `needs_review`. The language is **Beta** in the picker (and shows the one-time
Beta notice) until its code is added to `Packages/IqamahCore/Sources/IqamahCore/Resources/native-reviewed.json`,
which requires a recorded native review; the independent model review does not qualify.

### 10. UI smoke (per language, after merge)

Registration is automatic: a language appears in the picker as soon as its catalogs carry entries for it, and a
language with no entries is not listed (`LanguageOptions`, tests in `LanguageRegistryTests`); all 29 codes are in
`knownRegions` and in `LanguageOptions.pickerOrder` / `autonyms`. RTL layout for `ar ur fa ps` comes from
`L10n.rightToLeftLanguages`.

Launch smoke (locale-independent: identifiers plus the catalog's own values): the language code comes from
`WAVE_LANGUAGE` (xcodebuild forwards `TEST_RUNNER_WAVE_LANGUAGE`; default `en`).

```bash
# iPhone: launches, tab bar present, tab titles and Fajr row title are the catalog values, RTL mirroring for ar ur fa ps
TEST_RUNNER_WAVE_LANGUAGE=<code> xcodebuild test -project iqamah.xcodeproj -scheme iqamah-iOS \
  -destination 'platform=iOS Simulator,id=57093A00-4A83-41B5-973C-0B6A7925BB6A' \
  -only-testing:iqamahiOSUITests/IqamahvisionOSUITests/testWaveSmokeLaunchTabsTitlesAndDirection CODE_SIGNING_ALLOWED=NO
# macOS: the shared `iqamah` scheme skips iqamahUITests, so enable it first (what nightly.yml does), run, then revert
python3 scripts/enable_scheme_testable.py iqamah iqamahUITests
TEST_RUNNER_WAVE_LANGUAGE=<code> xcodebuild test -project iqamah.xcodeproj -scheme iqamah -configuration Debug \
  -destination 'platform=macOS' -only-testing:iqamahUITests/IqamahUITests/testWaveSmokeLaunchTitlesAndDirection \
  CODE_SIGN_IDENTITY="-" CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO ENABLE_HARDENED_RUNTIME=NO
git checkout -- iqamah.xcodeproj/xcshareddata/xcschemes/iqamah.xcscheme   # revert; never stage the scheme
```

Without the `enable_scheme_testable.py` step the macOS command exits 70 ("iqamahUITests isn't a member of the
specified test plan or scheme"). **Known limitation:** on the development Mac the macOS XCUITest runner hangs ("The test runner hung before
establishing connection", observed 2026-11-29 after enabling the scheme as above; see also the note in
`iqamahUITests/IqamahUITests.swift`), so the macOS smoke is compile-checked here and runs in the nightly (`nightly.yml`, which also runs the whole `iqamahUITests` target
in `en`); the iPhone smoke above is the per-language gate that has been run for real.

The test fails (not skips) when the requested language is not shipped by the catalog.

Then commit the side files together with the catalog changes. Never edit `NEEDS_REVIEW.<code>.md`; regenerate it.

## Mapping to the spec

Wave tooling = spec §4 (codes) and §6.4 (pipeline). Artefacts: `languages.json` (this doc's single source of
per-language facts), `cldr-plurals.json`, `glossary.json`, `untranslatable.json` plus `cognates/<code>.json`,
`plural-exempt.json`, `scripts/check_catalogs.py`, `scripts/i18n/{export_for_translation,apply_translations,verify_cldr_plurals}.py`.
