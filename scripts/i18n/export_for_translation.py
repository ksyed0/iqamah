#!/usr/bin/env python3
"""Export the work package one translator agent needs for ONE language.

Usage:
  python3 scripts/i18n/export_for_translation.py <code> [--root <repo>] [--out <file>]

Writes docs/i18n/waves/<code>/work.json (deterministic: same inputs, same bytes). Per production
catalog (check_catalogs.CATALOGS) and per translatable key (shouldTranslate is not false):

  key, comment        the catalog key and its translator comment
  en                  the English localization node exactly as stored (stringUnit / variations /
                      substitutions): the structure the translation must mirror
  placeholders        {leaf path: {position: specifier}} of every English leaf
  plural_categories   the CLDR categories <code> needs for a plural group (only when the entry has one)
  plural_required     true when <code> needs more than two plural forms, the English has an integer
                      specifier and no plural variations, and the key is not plural-exempt: the
                      translation must add variations.plural (see docs/i18n/WAVE_PROCEDURE.md)
  plural_exempt       the exemption reason when the key is listed in plural-exempt.json
  plain_allowed       true when English is plural but a plain string is legitimate for <code>
  ar_example          the Arabic translation node of the same key (worked example of structure), or null
  glossary_terms      ids of the glossary terms whose English form occurs in the source text
  mirror_of           (secondary copies only) the catalog whose entry is translated for you
  also_in             (primary copy) other catalogs holding the same key: apply_translations.py
                      writes your node identically to all of them

plus the glossary section: every REQUIRED term id (en, en_alt, kind, usage, the Arabic entry as an
example, and <code>'s existing entry if any) that <code> must fill in docs/i18n/waves/<code>/glossary.json.
"""
import argparse
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import wavelib  # noqa: E402

cc = wavelib.check_catalogs


def applicable_terms(key: str, en_texts: list, terms: list) -> list:
    """Glossary term ids whose English form occurs in any source text (rule: glossary.md §3)."""
    found = []
    for t in terms:
        if "scope_keys" in t and key not in t["scope_keys"]:
            continue
        forms = [t["en"]] + list(t.get("en_alt", []))
        for text in en_texts:
            source = cc.norm_source(text)
            if any(re.search(r"(?<!\w)" + re.escape(f.replace("’", "'")) + r"(?!\w)", source, re.IGNORECASE)
                   for f in forms):
                found.append(t["id"])
                break
    return found


def build(code: str, root: pathlib.Path) -> dict:
    languages = wavelib.load_languages(root)
    if code not in languages:
        raise SystemExit(f"error: {code!r} is not in {wavelib.LANGUAGES_FILE}")
    info = languages[code]
    glossary = wavelib.load_json(root / wavelib.GLOSSARY_FILE)
    terms = glossary["terms"]
    exempt_raw = root / "docs/i18n/plural-exempt.json"
    exempt = {k: v for k, v in (wavelib.load_json(exempt_raw) if exempt_raw.exists() else {}).items()
              if not k.startswith("_")}
    plurals = wavelib.load_json(root / "docs/i18n/cldr-plurals.json")
    categories = cc.required_plurals(code, plurals["languages"]) or info["plural_categories"]
    plain_ok = code in plurals.get("plain_ok", []) or cc.base_language(code) in plurals.get("plain_ok", [])

    catalogs = {path: wavelib.load_json(root / path).get("strings", {}) for path in wavelib.CATALOGS}
    primary = {}
    for path in wavelib.CATALOGS:
        for key in catalogs[path]:
            primary.setdefault(key, path)
    also = {}
    for path in wavelib.CATALOGS:
        for key in catalogs[path]:
            if primary[key] != path:
                also.setdefault(key, []).append(path)

    out_catalogs = {}
    total = 0
    for path in wavelib.CATALOGS:
        entries = []
        for key in sorted(catalogs[path]):
            entry = catalogs[path][key]
            if entry.get("shouldTranslate") is False:
                continue
            if primary[key] != path:
                entries.append({"key": key, "mirror_of": primary[key]})
                continue
            locs = entry.get("localizations") or {}
            en = locs.get("en")
            if not isinstance(en, dict):
                continue
            leaves = {p: u.get("value", "") for p, u in cc.leaves(en)}
            item = {
                "key": key,
                "comment": entry.get("comment", ""),
                "en": wavelib.canonical(en),
                "placeholders": {p: {str(pos): spec for pos, spec in sorted(cc.placeholders(v).items())}
                                 for p, v in sorted(leaves.items())},
            }
            has_plural = bool(cc.plural_groups(en))
            integer = any(cc.has_integer_specifier(v) for v in leaves.values())
            reason = exempt.get(f"{path}::{key}")
            required = len(categories) > 2 and not has_plural and integer and reason is None
            if has_plural or required:
                item["plural_categories"] = categories
            if required:
                item["plural_required"] = True
            if reason is not None:
                item["plural_exempt"] = reason
            if has_plural and (plain_ok or categories == ["other"]):
                item["plain_allowed"] = True
            item["ar_example"] = wavelib.canonical(locs["ar"]) if isinstance(locs.get("ar"), dict) else None
            item["glossary_terms"] = applicable_terms(key, list(leaves.values()), terms)
            if key in also:
                item["also_in"] = also[key]
            entries.append(item)
            total += 1
        out_catalogs[path] = entries

    required_terms = cc.required_terms(terms)
    glossary_section = {
        "side_file": f"{wavelib.WAVES_DIR}/{code}/glossary.json",
        "format": '{"<term id>": {"term": "<in the language>", "alt": ["<other accepted forms>"], "note": "<why / unsure>"}}',
        "required_term_ids": [t["id"] for t in required_terms],
        "terms": [
            {
                "id": t["id"], "en": t["en"], "en_alt": t.get("en_alt", []), "kind": t["kind"], "usage": t["usage"],
                **({"scope_keys": t["scope_keys"]} if "scope_keys" in t else {}),
                "ar_example": (t.get("translations") or {}).get("ar"),
                "existing": (t.get("translations") or {}).get(code),
            }
            for t in required_terms
        ],
    }
    return {
        "language": {"code": code, **{k: info[k] for k in ("english", "autonym", "script", "rtl", "wave", "hold",
                                                            "plural_categories", "plain_ok")}},
        "side_files": {
            "translations": f"{wavelib.WAVES_DIR}/{code}/translations.json",
            "glossary": glossary_section["side_file"],
            "cognates": f"docs/i18n/cognates/{code}.json",
        },
        "procedure": "docs/i18n/WAVE_PROCEDURE.md",
        "translatable_entries": total,
        "glossary": glossary_section,
        "catalogs": out_catalogs,
    }


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("code")
    parser.add_argument("--root", default=str(wavelib.REPO))
    parser.add_argument("--out", help="output file (default: docs/i18n/waves/<code>/work.json under --root)")
    args = parser.parse_args(argv)
    root = pathlib.Path(args.root)
    package = build(args.code, root)
    out = pathlib.Path(args.out) if args.out else root / wavelib.WAVES_DIR / args.code / "work.json"
    wavelib.write_text(out, wavelib.dump_json(package))
    print(f"wrote {out} ({package['translatable_entries']} entries, "
          f"{len(package['glossary']['required_term_ids'])} required glossary terms)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
