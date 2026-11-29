#!/usr/bin/env python3
"""Mechanical String Catalog gates for ENH-0019 translations (spec §6.4, Task 14).

Usage:
  python3 scripts/check_catalogs.py [--lang <code>...] [--require-glossary] [--catalog <path>...] [--root <repo>]

With no --catalog, the six production catalogs (CATALOGS) are checked; the test fixture
catalog under Packages/IqamahCore/Tests is never a default. Each failure prints one line

  <catalog> :: <key> :: <gate> :: <detail>

and the exit status is 1 if any gate failed, 2 on a usage/data error, else 0.

Source gates (always run, on the `en` source):
  source-comment      entry has no translator comment
  source-empty        translatable entry has no / an empty `en` value
  source-placeholder  `en` value mixes positional and sequential specifiers, has gaps in its
                      positions (%1$ %3$), or has 2+ specifiers that are not positional
                      (translators could not reorder them)
  plural-categories   an `en` plural variation lacks a CLDR category for `en`
  plural-exempt-stale a docs/i18n/plural-exempt.json entry names a key that is gone, is
                      already plural, or has no integer specifier
  mirror-drift        a key present in several catalogs has a different `en` value (or a
                      different value for any language present in more than one copy, or a
                      different shouldTranslate flag)

Language gates (per --lang L; entries with shouldTranslate:false are skipped):
  missing-key          no localization for L
  empty-value          a localized leaf (stringUnit / variant) is empty or whitespace
  state                a localized leaf's state is not `translated` or `needs_review`
                       (`en` entries in state `new` are accepted: Xcode keeps that state on
                       extracted multi-placeholder keys whose en value was made positional)
  placeholder-mismatch specifiers differ from the matching `en` leaf. Specifiers (%@, %lld,
                       %.0f, %1$@, %#@name@, %arg, …) are normalised to {position: spec}
                       (sequential ones get positions 1..n) so a reordered positional
                       translation passes; mixing positional and sequential specifiers in
                       one value always fails; the %% count must match. In plural forms
                       other than `other` the translation may omit specifiers (Arabic
                       zero/one/two) but may not add or retype one.
  plural-categories    a plural variation lacks a category required for L by
                       docs/i18n/cldr-plurals.json (`zero` is always allowed as an extra),
                       or the `en` value has plural variations and L has none, unless L is
                       in `plain_ok` of cldr-plurals.json (nouns do not inflect after a
                       numeral) or only needs `other`
  plural-needed        L needs more than two plural categories (ar ru bs fr es it pt …) and
                       the `en` value has an integer specifier (%d %i %u %lld %1$lld …) but
                       neither `en` nor L has plural variations, and the key is not listed
                       as "<catalog>::<key>": "<reason>" in docs/i18n/plural-exempt.json
  untranslated-english value equals the English value and is not allowlisted
  wrong-script         L uses a non-Latin script (SCRIPTS_BY_LANGUAGE) and the value has
                       letters but none in that script, and is not allowlisted
  glossary-term        rule in docs/i18n/glossary.md §3
  glossary-missing     L has glossary entries for some but not all required terms (a language with
                       no glossary entries at all skips the glossary-term gate; with
                       --require-glossary that is itself a failure, the wave-merge setting)
  mirror-drift         see above

Per-language data (all optional, one file per language so parallel translators never collide):
  docs/i18n/glossary.json           translations[L] of every required term (docs/i18n/glossary.md §2)
  docs/i18n/cognates/L.json         Latin words that may equal English in L (docs/i18n/WAVE_PROCEDURE.md);
                                    consulted by untranslated-english and wrong-script like the
                                    shared allowlist; schema errors are cognates-schema failures

Parse note: like Foundation, the parser reads `% s` (percent, space, letter) as a
specifier with the space flag, so "50% sure" counts as a placeholder; write `%%` for a
literal percent sign in catalog values.

A value with no letters after removing specifiers (e.g. "%@", "%lld%%") never fails the
untranslated-english / wrong-script gates. Allowlist (docs/i18n/untranslatable.json): a key
entry exempts that key; otherwise the value passes if every Latin word in it is an
allowlisted value whose scope covers L ('all', 'latin' = Latin-script languages, or a list).
"""
import argparse
import json
import pathlib
import re
import sys
import unicodedata

DEFAULT_ROOT = pathlib.Path(__file__).resolve().parents[1]

CATALOGS = [
    "iqamah/Localizable.xcstrings",
    "Packages/IqamahCore/Sources/IqamahCore/Resources/Localizable.xcstrings",
    "IqamahWatch/Localizable.xcstrings",
    "IqamahLiveActivity/Localizable.xcstrings",
    "IqamahWatchWidget/Localizable.xcstrings",
    "IqamahWidget/Localizable.xcstrings",
]
GLOSSARY = "docs/i18n/glossary.json"
PLURALS = "docs/i18n/cldr-plurals.json"
ALLOWLIST = "docs/i18n/untranslatable.json"
PLURAL_EXEMPT = "docs/i18n/plural-exempt.json"

COGNATES_DIR = "docs/i18n/cognates"

LATIN = ("LATIN",)
ARABIC = ("ARABIC",)
# Base language → Unicode script name prefixes (first word of unicodedata.name) that its
# letters must use. LATIN means "no script check" (Latin-script languages).
SCRIPTS_BY_LANGUAGE = {
    "en": LATIN, "id": LATIN, "tr": LATIN, "fr": LATIN, "ms": LATIN, "de": LATIN, "es": LATIN,
    "pt": LATIN, "pt-BR": LATIN, "sw": LATIN, "ha": LATIN, "uz": LATIN, "az": LATIN, "so": LATIN, "it": LATIN,
    "nl": LATIN, "sq": LATIN, "bs": LATIN,
    "ar": ARABIC, "ur": ARABIC, "fa": ARABIC, "ps": ARABIC,
    "hi": ("DEVANAGARI",), "bn": ("BENGALI",), "ta": ("TAMIL",), "ml": ("MALAYALAM",),
    "ru": ("CYRILLIC",), "kk": ("CYRILLIC",),
    "zh": ("CJK",), "zh-Hans": ("CJK",), "zh-Hant": ("CJK",), "ja": ("CJK", "HIRAGANA", "KATAKANA"), "ko": ("HANGUL", "CJK"),
}
PLURAL_CATEGORIES = ("zero", "one", "two", "few", "many", "other")
ALLOWED_STATES = {"translated", "needs_review"}
GLOSSARY_KINDS = {"prayer", "islamic-term", "app-term"}
GLOSSARY_STATUSES = {"draft", "reviewed", "native-reviewed"}

# printf / String(format:) specifiers as used in String Catalogs, plus catalog substitution
# tokens (%#@name@, %1$#@name@) and the %arg placeholder inside substitution variants.
SPEC = re.compile(
    r"%(?:(?P<pos>\d+)\$)?"
    r"(?:(?P<sub>#@[A-Za-z0-9_]+@)"
    r"|(?P<arg>arg)"
    r"|(?P<body>[-+ #0']*(?:\d+|\*)?(?:\.(?:\d+|\*))?(?:hh|h|ll|l|q|z|t|j|L)?[@dDiuUxXoOfFeEgGcCsSpaA%]))"
)
WORD = re.compile(r"[^\W\d_]+(?:['’\-][^\W\d_]+)*")
TASHKEEL = re.compile("[ً-ْٰـ]")
# Matching-only folds: alef forms → ا, alif maqsura ى → ي, ta marbuta ة → ه, ئ/ؤ → ء.
# Extra folds for the Arabic-script languages other than ar (matching only): Persian/Urdu/Pashto
# yeh and keh forms → ي ك, heh forms → ه.
ARABIC_SCRIPT_EXTRA_FOLD = {**{ord(c): "ي" for c in "یېۍےۓ"}, ord("ک"): "ك", **{ord(c): "ه" for c in "ہھۀەۃ"}}
EXTRA_FOLD_LANGUAGES = {"ur", "fa", "ps"}
# Invisible format characters (ZWSP/ZWNJ/ZWJ/LRM/RLM, bidi embeddings and isolates) and NBSP are
# ignored when matching glossary terms; apostrophe variants fold to '.
INVISIBLES = dict.fromkeys([*range(0x200B, 0x2010), *range(0x202A, 0x202F), *range(0x2066, 0x206A)])
APOSTROPHES = {ord(c): "'" for c in "’ʼʻ‘`´"}
ARABIC_FOLD = {**{ord(c): "ا" for c in "أإآٱ"}, ord("ى"): "ي", ord("ة"): "ه", ord("ئ"): "ء", ord("ؤ"): "ء"}


# ── Parsing ─────────────────────────────────────────────────────────────────

class Parsed:
    def __init__(self, mapping, percents, style, errors):
        self.mapping, self.percents, self.style, self.errors = mapping, percents, style, errors


def parse(value: str) -> Parsed:
    """Specifiers of `value` → {position: spec-without-position}, %% count, style, errors."""
    mapping, errors, percents = {}, [], 0
    explicit = sequential = 0
    for m in SPEC.finditer(value):
        spec = m.group("sub") or m.group("arg") or m.group("body")
        if spec == "%":
            percents += 1
            continue
        if m.group("pos"):
            explicit += 1
            pos = int(m.group("pos"))
        else:
            sequential += 1
            pos = sequential
        if pos in mapping and mapping[pos] != spec:
            errors.append(f"position {pos} used as %{mapping[pos]} and %{spec}")
        mapping[pos] = spec
    style = "mixed" if explicit and sequential else "positional" if explicit else "sequential" if sequential else "none"
    if style == "mixed":
        errors.append("mixes positional and sequential specifiers")
    return Parsed(mapping, percents, style, errors)


def placeholders(value: str) -> dict:
    return parse(value).mapping


def has_integer_specifier(value: str) -> bool:
    """True for %d %i %u %ld %lld %1$lld … (not %#@sub@ / %arg, which are already plural)."""
    return any(not s.startswith("#") and s != "arg" and s[-1] in "diuDU" for s in parse(value).mapping.values())


def strip_specifiers(value: str) -> str:
    return SPEC.sub(" ", value)


def leaves(loc: dict, prefix: str = "") -> list:
    """(path, stringUnit) for every leaf of a localization: '' for the plain stringUnit,
    'plural.one', 'device.iphone.plural.other', 'sub.mins.plural.few', …"""
    out = []
    if isinstance(loc.get("stringUnit"), dict):
        out.append((prefix, loc["stringUnit"]))
    for kind, forms in sorted((loc.get("variations") or {}).items()):
        for name, sub in sorted(forms.items()):
            out += leaves(sub, f"{prefix}.{kind}.{name}".lstrip("."))
    for name, sub in sorted((loc.get("substitutions") or {}).items()):
        out += leaves(sub, f"{prefix}.sub.{name}".lstrip("."))
    return out


def plural_groups(loc: dict, prefix: str = "") -> list:
    """(path, set of categories) for every plural variation inside a localization."""
    out = []
    variations = loc.get("variations") or {}
    if "plural" in variations:
        out.append((prefix or "(root)", set(variations["plural"])))
    for kind, forms in sorted(variations.items()):
        for name, sub in sorted(forms.items()):
            out += plural_groups(sub, f"{prefix}.{kind}.{name}".lstrip("."))
    for name, sub in sorted((loc.get("substitutions") or {}).items()):
        out += plural_groups(sub, f"{prefix}.sub.{name}".lstrip("."))
    return out


def counterpart(en_leaves: dict, path: str):
    """The English leaf matching a translated leaf path: same path, else the same plural
    group's `other`, else the plain value."""
    if path in en_leaves:
        return en_leaves[path]
    if "plural." in path:
        other = path.rsplit("plural.", 1)[0] + "plural.other"
        if other in en_leaves:
            return en_leaves[other]
    if "" in en_leaves:
        return en_leaves[""]
    if "plural.other" in en_leaves:
        return en_leaves["plural.other"]
    return en_leaves[min(en_leaves)] if en_leaves else None


def base_language(code: str) -> str:
    return code.split("-")[0].split("_")[0]


def scripts_for(code: str):
    """Script tuple for a catalog language code (own entry first, then its base language)."""
    return SCRIPTS_BY_LANGUAGE.get(code) or SCRIPTS_BY_LANGUAGE.get(base_language(code))


def required_plurals(code: str, table: dict):
    return table.get(code) or table.get(base_language(code))


def script_of(ch: str) -> str:
    name = unicodedata.name(ch, "")
    return name.split(" ")[0] if name else ""


def is_latin_language(code: str) -> bool:
    return scripts_for(code) == LATIN


# ── Data files ──────────────────────────────────────────────────────────────

def validate_glossary(glossary: dict) -> list:
    """Schema problems as (term id, message) pairs; [] when valid."""
    problems, seen = [], set()
    terms = glossary.get("terms")
    if not isinstance(terms, list):
        return [("(root)", "'terms' must be a list")]
    for i, t in enumerate(terms):
        tid = t.get("id") if isinstance(t.get("id"), str) else f"#{i}"
        if not t.get("id") or tid in seen:
            problems.append((tid, "missing or duplicate id"))
        seen.add(tid)
        if not isinstance(t.get("en"), str) or not t["en"].strip():
            problems.append((tid, "missing 'en'"))
        if t.get("kind") not in GLOSSARY_KINDS:
            problems.append((tid, f"kind must be one of {sorted(GLOSSARY_KINDS)}"))
        if not isinstance(t.get("usage"), str):
            problems.append((tid, "missing 'usage'"))
        if "required" in t and not isinstance(t["required"], bool):
            problems.append((tid, "'required' must be true or false"))
        for field in ("en_alt", "scope_keys"):
            if field in t and not (isinstance(t[field], list) and all(isinstance(x, str) for x in t[field])):
                problems.append((tid, f"'{field}' must be a list of strings"))
        translations = t.get("translations")
        if not isinstance(translations, dict):
            problems.append((tid, "'translations' must be an object"))
            continue
        for lang, tr in translations.items():
            if not isinstance(tr, dict) or not isinstance(tr.get("term"), str) or not tr["term"].strip():
                problems.append((tid, f"{lang}: missing 'term'"))
                continue
            if not isinstance(tr.get("alt", []), list):
                problems.append((tid, f"{lang}: 'alt' must be a list"))
            if tr.get("status") not in GLOSSARY_STATUSES:
                problems.append((tid, f"{lang}: status must be one of {sorted(GLOSSARY_STATUSES)}"))
    return problems


def validate_cognates(data) -> list:
    """Schema problems of a docs/i18n/cognates/<code>.json as messages; [] when valid.
    {"values": [{"value": "<one Latin word>", "reason": "…"}], "keys": [{"key": "<catalog key>", "reason": "…"}]}"""
    if not isinstance(data, dict):
        return ["top level must be an object"]
    problems = []
    for field, name in (("values", "value"), ("keys", "key")):
        items = data.get(field, [])
        if not isinstance(items, list):
            problems.append(f"'{field}' must be a list")
            continue
        for i, item in enumerate(items):
            where = f"{field}[{i}]"
            if not isinstance(item, dict) or not isinstance(item.get(name), str) or not item[name].strip():
                problems.append(f"{where}: needs a non-empty '{name}'")
                continue
            if not isinstance(item.get("reason"), str) or not item["reason"].strip():
                problems.append(f"{where}: needs a 'reason'")
            if field == "values" and not WORD.fullmatch(item[name].replace("’", "'")):
                problems.append(f"{where}: {item[name]!r} must be a single word (letters, ' and - only)")
    return problems


class Allowlist:
    def __init__(self, data: dict):
        self.values = [(v["value"], v.get("scope", "all")) for v in data.get("values", [])]
        self.keys = [(k["key"], k.get("scope", "all")) for k in data.get("keys", [])]
        self.cognate_values = {}  # language code → casefolded words
        self.cognate_keys = {}  # language code → keys

    def add_cognates(self, lang: str, data: dict):
        self.cognate_values[lang] = {v["value"].replace("’", "'").casefold() for v in data.get("values", [])}
        self.cognate_keys[lang] = {k["key"] for k in data.get("keys", [])}

    @staticmethod
    def covers(scope, lang: str) -> bool:
        if scope == "all":
            return True
        if scope == "latin":
            return is_latin_language(lang)
        return isinstance(scope, list) and (lang in scope or base_language(lang) in scope)

    def key_allowed(self, key: str, lang: str) -> bool:
        return key in self.cognate_keys.get(lang, ()) or any(k == key and self.covers(s, lang) for k, s in self.keys)

    def words_allowed(self, text: str, lang: str) -> bool:
        """Every Latin word of `text` is an allowlisted value for `lang` (and there is one)."""
        allowed = {v for v, s in self.values if self.covers(s, lang)}
        cognates = self.cognate_values.get(lang, ())
        words = [w.replace("’", "'") for w in WORD.findall(text)]
        return bool(words) and all(w in allowed or w.casefold() in cognates for w in words)


# ── Glossary rule (docs/i18n/glossary.md §3) ────────────────────────────────

def norm_source(text: str) -> str:
    return unicodedata.normalize("NFC", strip_specifiers(text)).replace("’", "'")


def norm_target(text: str, lang: str = "ar") -> str:
    """Matching form of a translation or glossary candidate for language `lang`. `ar` keeps its original
    rule exactly: NFC, no tashkeel/tatweel, Arabic letter folds, casefold. Every other language also gets
    invisible format characters removed, NBSP read as a space and apostrophe variants folded to '; ur/fa/ps
    additionally fold Persian/Urdu yeh, keh and heh forms; Latin-script languages are also
    diacritic-insensitive (İkindi = Ikindi); other scripts keep their marks (Devanagari matras are
    combining marks)."""
    text = TASHKEEL.sub("", unicodedata.normalize("NFC", text)).translate(ARABIC_FOLD)
    if base_language(lang) == "ar":
        return text.casefold()
    text = text.replace("\u00a0", " ").translate(INVISIBLES).translate(APOSTROPHES)
    if base_language(lang) in EXTRA_FOLD_LANGUAGES:
        text = text.translate(ARABIC_SCRIPT_EXTRA_FOLD)
    text = text.casefold()
    if is_latin_language(lang):
        text = unicodedata.normalize("NFC", "".join(c for c in unicodedata.normalize("NFD", text)
                                                    if unicodedata.category(c) != "Mn"))
    return text


def glossary_failures(key: str, en_text: str, value: str, lang: str, terms: list) -> list:
    source = norm_source(en_text)
    target = norm_target(value, lang)
    failed = []
    for t in terms:
        tr = (t.get("translations") or {}).get(lang)
        if not tr:
            continue  # language not yet covered by the glossary: not required
        if "scope_keys" in t and key not in t["scope_keys"]:
            continue
        forms = [t["en"]] + list(t.get("en_alt", []))
        if not any(re.search(r"(?<!\w)" + re.escape(f.replace("’", "'")) + r"(?!\w)", source, re.IGNORECASE)
                   for f in forms):
            continue
        candidates = [tr["term"]] + list(tr.get("alt", []))
        if not any(norm_target(c, lang) in target for c in candidates if c):
            failed.append(f"term '{t['id']}': expected {' / '.join(candidates)}")
    return failed


def required_terms(terms: list) -> list:
    """Glossary terms every language must cover (all of them unless a term has "required": false)."""
    return [t for t in terms if t.get("required", True) is not False and isinstance(t.get("id"), str)]


def glossary_coverage(terms: list, lang: str):
    """(required term ids with an entry for lang, required term ids without one)."""
    required = required_terms(terms)
    have = [t["id"] for t in required if lang in (t.get("translations") or {})]
    missing = [t["id"] for t in required if lang not in (t.get("translations") or {})]
    return have, missing


# ── Gates ───────────────────────────────────────────────────────────────────

class Checker:
    def __init__(self, root: pathlib.Path, glossary: dict, plurals: dict, allow: Allowlist,
                 plain_ok=(), plural_exempt=None):
        self.root, self.terms, self.plurals, self.allow = root, glossary.get("terms", []), plurals, allow
        self.plain_ok = set(plain_ok)
        self.plural_exempt = {k: v for k, v in (plural_exempt or {}).items() if not k.startswith("_")}
        self.failures = []

    def is_plain_ok(self, lang: str) -> bool:
        return lang in self.plain_ok or base_language(lang) in self.plain_ok

    def fail(self, catalog, key, gate, detail=""):
        self.failures.append((catalog, key, gate, detail))

    @staticmethod
    def en_leaves(entry):
        en = (entry.get("localizations") or {}).get("en")
        return {path: unit.get("value") for path, unit in leaves(en)} if isinstance(en, dict) else {}

    def check_source(self, catalog, key, entry):
        if not (entry.get("comment") or "").strip():
            self.fail(catalog, key, "source-comment", "no translator comment")
        if entry.get("shouldTranslate") is False:
            return
        en = (entry.get("localizations") or {}).get("en")
        en_leaves = self.en_leaves(entry)
        if not en_leaves or any(not (v or "").strip() for v in en_leaves.values()):
            self.fail(catalog, key, "source-empty", "missing or empty en value")
            return
        for path, value in sorted(en_leaves.items()):
            p = parse(value)
            where = f"en{'[' + path + ']' if path else ''}"
            for err in p.errors:
                self.fail(catalog, key, "source-placeholder", f"{where}: {err}: {value!r}")
            if p.style == "positional" and sorted(p.mapping) != list(range(1, len(p.mapping) + 1)):
                self.fail(catalog, key, "source-placeholder", f"{where}: positions not 1..n: {value!r}")
            if p.style == "sequential" and len(p.mapping) >= 2:
                self.fail(catalog, key, "source-placeholder",
                          f"{where}: {len(p.mapping)} specifiers must be positional (%1$… %2$…): {value!r}")
        self.check_plurals(catalog, key, "en", en)

    def check_plurals(self, catalog, key, lang, loc, en_loc=None):
        required = required_plurals(lang, self.plurals) or []
        groups = plural_groups(loc)
        if (en_loc is not None and not groups and plural_groups(en_loc)
                and required != ["other"] and not self.is_plain_ok(lang)):
            self.fail(catalog, key, "plural-categories",
                      f"{lang}: en has plural variations but {lang} has none (needs {required})")
        for path, present in groups:
            missing = [c for c in required if c not in present]
            unknown = sorted(c for c in present if c not in PLURAL_CATEGORIES)
            if missing or unknown:
                detail = f"{lang}[{path}]: missing {missing}" + (f", unknown {unknown}" if unknown else "")
                self.fail(catalog, key, "plural-categories", detail)

    def check_language(self, catalog, key, entry, lang):
        if entry.get("shouldTranslate") is False:
            return
        loc = (entry.get("localizations") or {}).get(lang)
        if not isinstance(loc, dict):
            self.fail(catalog, key, "missing-key", f"{lang}: no localization")
            return
        en_leaves = self.en_leaves(entry)
        lang_leaves = leaves(loc)
        if not lang_leaves:
            self.fail(catalog, key, "empty-value", f"{lang}: localization has no value")
            return
        for path, unit in lang_leaves:
            where = f"{lang}{'[' + path + ']' if path else ''}"
            value = unit.get("value")
            if unit.get("state") not in ALLOWED_STATES:
                self.fail(catalog, key, "state", f"{where}: state {unit.get('state')!r}")
            if not isinstance(value, str) or not value.strip():
                self.fail(catalog, key, "empty-value", f"{where}: empty")
                continue
            en_text = counterpart(en_leaves, path)
            if en_text is None:
                continue
            self.check_placeholders(catalog, key, where, path, en_text, value)
            self.check_script(catalog, key, where, lang, en_text, value)
            for detail in glossary_failures(key, en_text, value, lang, self.terms):
                self.fail(catalog, key, "glossary-term", f"{where}: {detail}")
        en = (entry.get("localizations") or {}).get("en")
        en = en if isinstance(en, dict) else {}
        self.check_plurals(catalog, key, lang, loc, en)
        self.check_plural_needed(catalog, key, lang, loc, en, en_leaves)

    def check_plural_needed(self, catalog, key, lang, loc, en, en_leaves):
        required = required_plurals(lang, self.plurals) or []
        if len(required) <= 2 or plural_groups(en) or plural_groups(loc):
            return
        if f"{catalog}::{key}" in self.plural_exempt:
            return
        if any(has_integer_specifier(v or "") for v in en_leaves.values()):
            self.fail(catalog, key, "plural-needed",
                      f"{lang} needs {required} for a count; add plural variations to the en source "
                      f"(or list '{catalog}::{key}' in {PLURAL_EXEMPT} with a reason)")

    def check_glossary_coverage(self, lang: str, require: bool):
        have, missing = glossary_coverage(self.terms, lang)
        if not missing:
            return
        if not have:
            if require:
                self.fail(GLOSSARY, "(all)", "glossary-missing",
                          f"{lang}: no glossary entries; {len(missing)} required terms "
                          f"(export_for_translation.py {lang} lists them)")
            return
        for term_id in missing:
            self.fail(GLOSSARY, term_id, "glossary-missing", f"{lang}: required term has no translation")

    def check_exemptions(self, catalogs: dict):
        for item in sorted(self.plural_exempt):
            catalog, _, key = item.partition("::")
            if catalog not in catalogs:
                continue
            entry = catalogs[catalog].get(key)
            en = ((entry or {}).get("localizations") or {}).get("en")
            values = [u.get("value") or "" for _, u in leaves(en)] if isinstance(en, dict) else []
            if entry is None or plural_groups(en or {}) or not any(has_integer_specifier(v) for v in values):
                self.fail(catalog, key, "plural-exempt-stale",
                          f"{PLURAL_EXEMPT}: key missing, already plural, or no integer specifier")

    def check_placeholders(self, catalog, key, where, path, en_text, value):
        src, tr = parse(en_text), parse(value)
        problems = list(tr.errors)
        partial = ".plural." in f".{path}." and not path.endswith("plural.other")
        if partial:
            extra = {p: s for p, s in tr.mapping.items() if src.mapping.get(p) != s}
            if extra:
                problems.append(f"adds or retypes {extra}")
            if tr.percents > src.percents:
                problems.append("extra %%")
        else:
            if tr.mapping != src.mapping:
                problems.append(f"{fmt(tr.mapping)} ≠ en {fmt(src.mapping)}")
            if tr.percents != src.percents:
                problems.append(f"%% count {tr.percents} ≠ en {src.percents}")
        if problems:
            self.fail(catalog, key, "placeholder-mismatch", f"{where}: {'; '.join(problems)}: {value!r}")

    def check_script(self, catalog, key, where, lang, en_text, value):
        text = strip_specifiers(value)
        letters = [c for c in text if c.isalpha()]
        if not letters or self.allow.key_allowed(key, lang):
            return
        if " ".join(value.split()) == " ".join(en_text.split()) and not self.allow.words_allowed(text, lang):
            self.fail(catalog, key, "untranslated-english", f"{where}: equals English {value!r}")
        scripts = scripts_for(lang) or LATIN
        if scripts == LATIN:
            return
        if not any(script_of(c) in scripts for c in letters) and not self.allow.words_allowed(text, lang):
            self.fail(catalog, key, "wrong-script", f"{where}: no {'/'.join(scripts)} letters in {value!r}")

    def check_mirrors(self, catalogs: dict):
        copies = {}
        for catalog, strings in catalogs.items():
            for key, entry in strings.items():
                copies.setdefault(key, []).append((catalog, entry))
        for key, items in sorted(copies.items()):
            if len(items) < 2:
                continue
            problems = []
            flags = {c: e.get("shouldTranslate", True) for c, e in items}
            if len(set(flags.values())) > 1:
                problems.append(f"shouldTranslate differs: {flags}")
            langs = sorted({l for _, e in items for l in (e.get("localizations") or {})})
            for lang in langs:
                values = {}
                for catalog, entry in items:
                    loc = (entry.get("localizations") or {}).get(lang)
                    if isinstance(loc, dict):
                        values[catalog] = json.dumps({p: u.get("value") for p, u in leaves(loc)},
                                                     ensure_ascii=False, sort_keys=True)
                if len(values) >= 2 and len(set(values.values())) > 1:
                    problems.append(f"{lang} differs: " + "; ".join(f"{c}={v}" for c, v in values.items()))
            for catalog, _ in items:
                for problem in problems:
                    self.fail(catalog, key, "mirror-drift", problem)


def fmt(mapping: dict) -> str:
    return "{" + ", ".join(f"{p}:%{s}" for p, s in sorted(mapping.items())) + "}"


def load_json(path: pathlib.Path):
    return json.loads(path.read_text(encoding="utf-8"))


def display(path: pathlib.Path, root: pathlib.Path) -> str:
    try:
        return str(path.resolve().relative_to(root.resolve()))
    except ValueError:
        return str(path)


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--lang", nargs="+", default=[], metavar="CODE", help="languages to gate")
    parser.add_argument("--require-glossary", action="store_true",
                        help="a --lang with no glossary entries at all fails (default: its glossary-term gate is skipped)")
    parser.add_argument("--catalog", action="append", default=[], metavar="PATH",
                        help="catalog to check (repeatable; default: the six production catalogs)")
    parser.add_argument("--root", default=str(DEFAULT_ROOT), help="repo root (default: this repo)")
    args = parser.parse_args(argv)
    root = pathlib.Path(args.root)

    try:
        glossary = load_json(root / GLOSSARY)
        plural_data = load_json(root / PLURALS)
        plurals, plain_ok = plural_data["languages"], plural_data.get("plain_ok", [])
        allow = Allowlist(load_json(root / ALLOWLIST))
        exempt_path = root / PLURAL_EXEMPT
        plural_exempt = load_json(exempt_path) if exempt_path.exists() else {}
    except (OSError, ValueError, KeyError) as error:
        print(f"error: cannot load gate data under {root}/docs/i18n: {error}", file=sys.stderr)
        return 2
    for lang in args.lang:
        if lang == "en" or not required_plurals(lang, plurals) or not scripts_for(lang):
            print(f"error: unknown or source language {lang!r} (add it to {PLURALS} and SCRIPTS_BY_LANGUAGE)",
                  file=sys.stderr)
            return 2

    cognate_problems = []
    for lang in args.lang:
        cognate_path = root / COGNATES_DIR / f"{lang}.json"
        if not cognate_path.exists():
            continue
        try:
            data = load_json(cognate_path)
        except (OSError, ValueError) as error:
            print(f"error: cannot read {cognate_path}: {error}", file=sys.stderr)
            return 2
        problems = validate_cognates(data)
        cognate_problems += [(display(cognate_path, root), lang, problem) for problem in problems]
        if not problems:
            allow.add_cognates(lang, data)

    paths = [pathlib.Path(c) if pathlib.Path(c).is_absolute() else root / c for c in (args.catalog or CATALOGS)]
    catalogs = {}
    for path in paths:
        try:
            data = load_json(path)
        except (OSError, ValueError) as error:
            print(f"error: cannot read catalog {path}: {error}", file=sys.stderr)
            return 2
        if data.get("sourceLanguage") != "en":
            print(f"error: {path}: sourceLanguage must be 'en'", file=sys.stderr)
            return 2
        catalogs[display(path, root)] = data.get("strings", {})

    checker = Checker(root, glossary, plurals, allow, plain_ok, plural_exempt)
    for term_id, problem in validate_glossary(glossary):
        checker.fail(GLOSSARY, term_id, "glossary-schema", problem)
    for path, lang, problem in cognate_problems:
        checker.fail(path, lang, "cognates-schema", problem)
    for lang in args.lang:
        checker.check_glossary_coverage(lang, args.require_glossary)
    for catalog, strings in catalogs.items():
        for key, entry in sorted(strings.items()):
            checker.check_source(catalog, key, entry)
            for lang in args.lang:
                checker.check_language(catalog, key, entry, lang)
    checker.check_mirrors(catalogs)
    checker.check_exemptions(catalogs)

    order = {c: i for i, c in enumerate([GLOSSARY] + list(catalogs))}
    order.update({path: len(order) for path, _, _ in cognate_problems})
    seen = set()
    for failure in sorted(checker.failures, key=lambda f: (order.get(f[0], 99), f[1], f[2], f[3])):
        if failure in seen:
            continue
        seen.add(failure)
        catalog, key, gate, detail = failure
        printable = key.replace("\n", "\\n")
        print(f"{catalog} :: {printable} :: {gate}" + (f" :: {detail}" if detail else ""))
    return 1 if checker.failures else 0


if __name__ == "__main__":
    sys.exit(main())
