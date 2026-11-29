#!/usr/bin/env python3
"""Merge a reviewer's fixes into a language's translations (ENH-0019 wave procedure).

Usage: python3 scripts/i18n/merge_review_fixes.py <code> [--dry-run]

Reads docs/i18n/waves/<code>/fixes.json ({catalog: {key: node}}) and, if present,
glossary-fixes.json ({termId: {term, alt, note}}), merges them into translations.json /
glossary.json of the same folder. A fix whose key is absent from its catalog in
translations.json (a mirror copy: the primary catalog owns it) is merged into the catalog
that holds the key. Unknown keys abort. Run apply_translations.py afterwards.
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def merge(code, dry=False):
    d = ROOT / "docs" / "i18n" / "waves" / code
    tr_path = d / "translations.json"
    tr = json.loads(tr_path.read_text(encoding="utf-8"))
    fixes = json.loads((d / "fixes.json").read_text(encoding="utf-8")) if (d / "fixes.json").exists() else {}
    changed, errors = 0, []
    for cat, entries in fixes.items():
        for key, node in entries.items():
            home = cat if key in tr.get(cat, {}) else next((c for c in tr if key in tr[c]), None)
            if home is None:
                errors.append(f"{cat} :: {key}: not in translations.json")
                continue
            if tr[home][key] != node:
                tr[home][key] = node
                changed += 1
    gl_changed = 0
    gf = d / "glossary-fixes.json"
    if gf.exists():
        g = json.loads((d / "glossary.json").read_text(encoding="utf-8"))
        for term_id, entry in json.loads(gf.read_text(encoding="utf-8")).items():
            if term_id not in g:
                errors.append(f"glossary :: {term_id}: unknown term id")
            elif g[term_id] != entry:
                g[term_id] = entry
                gl_changed += 1
        if not errors and not dry:
            (d / "glossary.json").write_text(json.dumps(g, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    if errors:
        print("\n".join(errors), file=sys.stderr)
        return 2
    if not dry:
        tr_path.write_text(json.dumps(tr, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{code}: {changed} translation(s), {gl_changed} glossary term(s) {'would change' if dry else 'merged'}")
    return 0


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    sys.exit(merge(args[0], "--dry-run" in sys.argv))
