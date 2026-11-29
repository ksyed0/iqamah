#!/usr/bin/env python3
"""Merge ONE language's side files into the shared catalogs and glossary (controller step).

Usage:
  python3 scripts/i18n/apply_translations.py <code> [--check] [--require-complete] [--root <repo>]

Reads (under docs/i18n/waves/<code>/):
  translations.json   {"<catalog path>": {"<key>": <node>}}  where <node> is the exact JSON that goes
                      under localizations["<code>"]: stringUnit / variations / substitutions, the same
                      shape as the ar nodes (see work.json "ar_example"). Give each key once: in the
                      catalog work.json lists it under; copies of mirrored keys (also_in) are written
                      from it. If you give a mirrored key in several catalogs the nodes must be equal.
  glossary.json       (optional) {"<term id>": {"term": "…", "alt": ["…"], "note": "…"}}. When present it
                      must cover every required term (export_for_translation.py lists them).

Validation (nothing is written unless everything passes):
  * <code> is in docs/i18n/languages.json and is not the source language; catalogs are production ones;
  * every key exists in its catalog, is translatable (not shouldTranslate:false) and has an en value;
  * the node has the shape of the en node: stringUnit where en has one, the same substitutions (name,
    argNum, formatSpecifier) and device variations; a plural group may have any CLDR categories of <code>
    (at least those cldr-plurals.json requires; zero is always accepted); an en plural group may become a
    plain string only where <code> is plain_ok; a plain en string may become a plural group;
  * stringUnits carry only state and value and a non-empty value;
  * mirrored keys get identical nodes in every catalog.
Every stringUnit is forced to state "needs_review". Only localizations["<code>"] of the named keys (and
glossary translations["<code>"]) change; other languages and unrelated entries are byte-identical, the
catalogs keep Xcode's formatting, and re-running changes nothing (a glossary entry whose content is
unchanged keeps its review status).

--check validates and reports what would change without writing (exit 0 = valid, 1 = invalid).
--require-complete additionally fails when a translatable key (or a required glossary term) is still
missing for <code>, after the merge.
"""
import argparse
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import wavelib  # noqa: E402

cc = wavelib.check_catalogs
NODE_KEYS = {"stringUnit", "variations", "substitutions"}
STATUS = "needs_review"


class Invalid(Exception):
    pass


def required_categories(code: str, plurals: dict) -> list:
    return cc.required_plurals(code, plurals["languages"]) or ["other"]


def is_plain_ok(code: str, plurals: dict) -> bool:
    ok = plurals.get("plain_ok", [])
    return code in ok or cc.base_language(code) in ok or required_categories(code, plurals) == ["other"]


def check_unit(unit, where: str) -> list:
    if not isinstance(unit, dict) or set(unit) - {"state", "value"}:
        return [f"{where}: stringUnit must be an object with only state and value"]
    if not isinstance(unit.get("value"), str) or not unit["value"].strip():
        return [f"{where}: empty or missing value"]
    return []


def check_plural_group(group, where: str, code: str, plurals: dict) -> list:
    if not isinstance(group, dict) or not group:
        return [f"{where}: plural group must be a non-empty object"]
    errors, required = [], required_categories(code, plurals)
    unknown = sorted(set(group) - set(cc.PLURAL_CATEGORIES))
    missing = [c for c in required if c not in group]
    if unknown:
        errors.append(f"{where}: unknown plural categories {unknown}")
    if missing:
        errors.append(f"{where}: {code} needs plural categories {required}, missing {missing}")
    for name, form in sorted(group.items()):
        if not isinstance(form, dict) or set(form) != {"stringUnit"}:
            errors.append(f"{where}.{name}: a plural form is {{\"stringUnit\": {{…}}}} only")
        else:
            errors += check_unit(form["stringUnit"], f"{where}.{name}")
    return errors


def check_node(en: dict, tr, where: str, code: str, plurals: dict, body: bool = False) -> list:
    """Errors for translation node `tr` against English node `en` ([] = valid)."""
    if not isinstance(tr, dict):
        return [f"{where}: node must be an object"]
    errors = []
    allowed = NODE_KEYS | ({"argNum", "formatSpecifier"} if body else set())
    if set(tr) - allowed:
        errors.append(f"{where}: unexpected keys {sorted(set(tr) - allowed)}")
    en_var, tr_var = en.get("variations") or {}, tr.get("variations") or {}
    en_sub, tr_sub = en.get("substitutions") or {}, tr.get("substitutions") or {}
    for field in ("variations", "substitutions"):
        if field in tr and not tr[field]:
            errors.append(f"{where}: empty {field} (omit it)")
    if body:
        for field in ("argNum", "formatSpecifier"):
            if tr.get(field) != en.get(field):
                errors.append(f"{where}: {field} must be {en.get(field)!r}, got {tr.get(field)!r}")

    plain_to_plural = ("stringUnit" in en and not en_var and not body and "stringUnit" not in tr
                       and set(tr_var) == {"plural"})
    plural_to_plain = ("plural" in en_var and "stringUnit" in tr and not tr_var and is_plain_ok(code, plurals))
    if ("stringUnit" in en) != ("stringUnit" in tr) and not plain_to_plural and not plural_to_plain:
        errors.append(f"{where}: stringUnit {'missing' if 'stringUnit' in en else 'not allowed'} "
                      f"(en {'has' if 'stringUnit' in en else 'has no'} one)")
    if "stringUnit" in tr:
        errors += check_unit(tr["stringUnit"], where)

    if plain_to_plural:
        errors += check_plural_group(tr_var["plural"], f"{where}.variations.plural", code, plurals)
    elif not plural_to_plain:
        if set(en_var) != set(tr_var):
            errors.append(f"{where}: variations {sorted(tr_var)} must be {sorted(en_var)}")
        for kind in sorted(set(en_var) & set(tr_var)):
            if kind == "plural":
                errors += check_plural_group(tr_var["plural"], f"{where}.variations.plural", code, plurals)
            else:
                if set(en_var[kind]) != set(tr_var[kind]):
                    errors.append(f"{where}.variations.{kind}: names {sorted(tr_var[kind])} must be {sorted(en_var[kind])}")
                for name in sorted(set(en_var[kind]) & set(tr_var[kind])):
                    errors += check_node(en_var[kind][name], tr_var[kind][name], f"{where}.variations.{kind}.{name}",
                                         code, plurals)
    if set(en_sub) != set(tr_sub):
        errors.append(f"{where}: substitutions {sorted(tr_sub)} must be {sorted(en_sub)}")
    for name in sorted(set(en_sub) & set(tr_sub)):
        errors += check_node(en_sub[name], tr_sub[name], f"{where}.substitutions.{name}", code, plurals, body=True)
    return errors


def force_state(node):
    """Deep copy with every stringUnit in state needs_review and keys sorted like Xcode."""
    node = wavelib.canonical(node)

    def walk(n):
        if isinstance(n, dict):
            if "stringUnit" in n:
                n["stringUnit"]["state"] = STATUS
                n["stringUnit"] = {k: n["stringUnit"][k] for k in sorted(n["stringUnit"])}
            for v in n.values():
                walk(v)
    walk(node)
    return node


def merge_localization(entry: dict, code: str, node: dict) -> dict:
    """Entry copy with localizations[code] = node; other languages untouched (order kept, sorted
    only if it already was)."""
    locs = dict(entry.get("localizations") or {})
    was_sorted = list(locs) == sorted(locs)
    locs[code] = node
    if was_sorted:
        locs = {k: locs[k] for k in sorted(locs)}
    return {**entry, "localizations": locs}


def plan(code: str, root: pathlib.Path):
    """Validate and compute the new catalog texts / glossary text. Returns (changes, report, errors, data,
    glossary): changes maps a repo-relative path to (old text, new text); data/glossary are the loaded
    (unmerged) catalogs and glossary, None when the language itself is invalid."""
    languages = wavelib.load_languages(root)
    errors, report = [], []
    if code == "en" or code not in languages:
        return {}, report, [f"{code!r} is not a target language of {wavelib.LANGUAGES_FILE}"], None, None
    plurals = wavelib.load_json(root / "docs/i18n/cldr-plurals.json")
    side = root / wavelib.WAVES_DIR / code
    texts, data = {}, {}
    for path in wavelib.CATALOGS:
        texts[path] = (root / path).read_text(encoding="utf-8")
        data[path] = json.loads(texts[path])
    index = wavelib.mirror_index({p: d.get("strings", {}) for p, d in data.items()})

    translations = {}
    if (side / "translations.json").exists():
        try:
            translations = wavelib.load_json(side / "translations.json")
        except ValueError as error:
            errors.append(f"translations.json: invalid JSON: {error}")
    elif not (side / "glossary.json").exists():
        errors.append(f"nothing to apply: neither {side}/translations.json nor glossary.json exists")
    if not isinstance(translations, dict):
        errors.append("translations.json: top level must be {catalog: {key: node}}")
        translations = {}

    provided = {}  # key → {catalog: canonical node}
    for catalog, items in sorted(translations.items()):
        if catalog not in data:
            errors.append(f"translations.json: unknown catalog {catalog!r} (one of {wavelib.CATALOGS})")
            continue
        if not isinstance(items, dict):
            errors.append(f"{catalog}: must be {{key: node}}")
            continue
        strings = data[catalog]["strings"]
        for key, node in sorted(items.items()):
            where = f"{catalog} :: {key}"
            entry = strings.get(key)
            if entry is None:
                errors.append(f"{where}: key does not exist in this catalog")
                continue
            if entry.get("shouldTranslate") is False:
                errors.append(f"{where}: shouldTranslate is false; nothing may be translated")
                continue
            en = (entry.get("localizations") or {}).get("en")
            if not isinstance(en, dict):
                errors.append(f"{where}: no en value to translate")
                continue
            problems = check_node(en, node, code, code, plurals)
            errors += [f"{where}: {p}" for p in problems]
            if not problems:
                provided.setdefault(key, {})[catalog] = force_state(node)

    final = {}  # key → node
    for key, per_catalog in provided.items():
        nodes = {json.dumps(n, sort_keys=True, ensure_ascii=False) for n in per_catalog.values()}
        if len(nodes) > 1:
            errors.append(f"{key}: mirrored copies differ between {sorted(per_catalog)}; give identical nodes "
                          f"(or give the key once)")
        else:
            final[key] = next(iter(per_catalog.values()))

    new_texts = {}
    for path in wavelib.CATALOGS:
        strings = data[path]["strings"]
        touched = False
        for key, node in final.items():
            if key in strings:
                strings[key] = merge_localization(strings[key], code, node)
                touched = True
        if touched:
            new_texts[path] = wavelib.dump_catalog(data[path])

    changes = {p: (texts[p], t) for p, t in new_texts.items() if t != texts[p]}
    report.append(f"{len(final)} translated keys given; {len(changes)} catalog file(s) would change")

    # glossary side file
    glossary_text = (root / wavelib.GLOSSARY_FILE).read_text(encoding="utf-8")
    side_glossary = side / "glossary.json"
    glossary = json.loads(glossary_text)
    if side_glossary.exists():
        errors += plan_glossary(code, side_glossary, glossary, languages, changes, glossary_text)
    else:
        report.append(f"no {side_glossary.relative_to(root)}: the glossary-term gate stays skipped for {code}")
    return changes, report, errors, data, glossary


def plan_glossary(code, side_file, glossary, languages, changes, old_text) -> list:
    errors = []
    try:
        side = wavelib.load_json(side_file)
    except ValueError as error:
        return [f"glossary.json: invalid JSON: {error}"]
    if not isinstance(side, dict):
        return ["glossary.json: top level must be {term id: {term, alt, note}}"]
    terms = {t["id"]: t for t in glossary["terms"]}
    for term_id, item in sorted(side.items()):
        where = f"glossary.json :: {term_id}"
        if term_id not in terms:
            errors.append(f"{where}: unknown term id")
            continue
        if not isinstance(item, dict) or set(item) - {"term", "alt", "note", "status"}:
            errors.append(f"{where}: must be an object with term, alt, note")
            continue
        if not isinstance(item.get("term"), str) or not item["term"].strip():
            errors.append(f"{where}: missing 'term'")
        alt = item.get("alt", [])
        if not isinstance(alt, list) or not all(isinstance(a, str) and a.strip() for a in alt):
            errors.append(f"{where}: 'alt' must be a list of non-empty strings")
        if not isinstance(item.get("note", ""), str):
            errors.append(f"{where}: 'note' must be a string")
    required = [t["id"] for t in cc.required_terms(glossary["terms"])]
    missing = [i for i in required if i not in side]
    if missing:
        errors.append(f"glossary.json: missing required terms {missing}")
    if errors:
        return errors
    order = list(languages)
    for term_id, item in side.items():
        translations = dict(terms[term_id]["translations"])
        old = translations.get(code)
        new = {"term": item["term"], "alt": list(item.get("alt", [])), "note": item.get("note", "")}
        same = old is not None and all(old.get(k, [] if k == "alt" else "") == new[k] for k in new)
        new["status"] = old["status"] if same else "draft"
        translations[code] = new
        terms[term_id]["translations"] = {c: translations[c] for c in sorted(
            translations, key=lambda c: order.index(c) if c in order else len(order))}
    new_text = wavelib.dump_glossary(glossary)
    if new_text != old_text:
        changes[wavelib.GLOSSARY_FILE] = (old_text, new_text)
    return []


def completeness(code: str, data: dict, glossary: dict) -> list:
    """Translatable keys (and required glossary terms) still missing for `code` after the merge."""
    problems = []
    for path in wavelib.CATALOGS:
        for key, entry in sorted(data[path]["strings"].items()):
            if entry.get("shouldTranslate") is False or not isinstance(
                    (entry.get("localizations") or {}).get("en"), dict):
                continue
            if code not in (entry.get("localizations") or {}):
                problems.append(f"{path} :: {key}: no {code} localization")
    have, missing = cc.glossary_coverage(glossary["terms"], code)
    problems += [f"glossary :: {term_id}: no {code} entry" for term_id in missing]
    return problems


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("code")
    parser.add_argument("--check", action="store_true", help="validate only; write nothing")
    parser.add_argument("--require-complete", action="store_true",
                        help="fail while any translatable key or required glossary term is still missing")
    parser.add_argument("--root", default=str(wavelib.REPO))
    args = parser.parse_args(argv)
    root = pathlib.Path(args.root)

    changes, report, errors, data, glossary = plan(args.code, root)
    if not errors and args.require_complete and data is not None:
        # Merge into the in-memory view the same way the write would, via the planned texts.
        merged = {p: json.loads(changes[p][1]) if p in changes else d for p, d in data.items()}
        merged_glossary = json.loads(changes[wavelib.GLOSSARY_FILE][1]) if wavelib.GLOSSARY_FILE in changes else glossary
        errors += completeness(args.code, merged, merged_glossary)
    for line in report:
        print(line)
    if errors:
        for error in errors:
            print(f"error: {error}", file=sys.stderr)
        print(f"{len(errors)} problem(s); nothing written", file=sys.stderr)
        return 1
    for path in sorted(changes):
        print(f"{'would change' if args.check else 'wrote'} {path}")
    if not changes:
        print("no changes (already applied)")
    if not args.check:
        for path, (_, text) in changes.items():
            wavelib.write_text(root / path, text)
    return 0


if __name__ == "__main__":
    sys.exit(main())
