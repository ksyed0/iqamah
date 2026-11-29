"""Shared helpers for the translation-wave tools (export_for_translation.py, apply_translations.py).

Everything here is pure and deterministic. The catalog writer reproduces Xcode's String Catalog
formatting exactly (2-space indent, `"key" : value`, raw UTF-8, trailing newline), so applying a
translation never produces diff noise in unrelated entries (tests round-trip the real catalogs).
"""
import importlib.util
import json
import pathlib

REPO = pathlib.Path(__file__).resolve().parents[2]
WAVES_DIR = "docs/i18n/waves"
LANGUAGES_FILE = "docs/i18n/languages.json"
GLOSSARY_FILE = "docs/i18n/glossary.json"

_spec = importlib.util.spec_from_file_location("check_catalogs", REPO / "scripts" / "check_catalogs.py")
check_catalogs = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(check_catalogs)

CATALOGS = check_catalogs.CATALOGS


def load_json(path):
    return json.loads(pathlib.Path(path).read_text(encoding="utf-8"))


def dump_catalog(data: dict) -> str:
    """Xcode String Catalog formatting."""
    return json.dumps(data, indent=2, separators=(",", " : "), ensure_ascii=False) + "\n"


def write_text(path, text: str):
    pathlib.Path(path).parent.mkdir(parents=True, exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as handle:
        handle.write(text)


def dump_json(data) -> str:
    """Deterministic JSON for the generated side files (work.json)."""
    return json.dumps(data, indent=2, ensure_ascii=False) + "\n"


def load_languages(root=REPO) -> dict:
    return load_json(pathlib.Path(root) / LANGUAGES_FILE)["languages"]


def canonical(node):
    """Recursively key-sorted copy (Xcode sorts every object's keys alphabetically)."""
    if isinstance(node, dict):
        return {k: canonical(node[k]) for k in sorted(node)}
    if isinstance(node, list):
        return [canonical(v) for v in node]
    return node


# ── glossary.json formatting ────────────────────────────────────────────────

def _inline(value) -> str:
    return json.dumps(value, ensure_ascii=False)


def dump_glossary(glossary: dict) -> str:
    """Byte-exact writer for docs/i18n/glossary.json (tests round-trip the checked-in file)."""
    out = ["{"]
    out.append(f'  "_about": {_inline(glossary["_about"])},')
    out.append(f'  "version": {_inline(glossary["version"])},')
    out.append('  "terms": [')
    blocks = []
    for term in glossary["terms"]:
        lines = ["    {"]
        fields = [f'      "{k}": {_inline(term[k])}' for k in ("id", "en", "en_alt", "kind", "usage", "scope_keys", "required")
                  if k in term]
        entries = []
        for code, tr in term["translations"].items():
            body = ", ".join(f'"{k}": {_inline(tr[k])}' for k in ("term", "alt", "note", "status") if k in tr)
            entries.append(f'        {_inline(code)}: {{ {body} }}')
        fields.append('      "translations": {\n' + ",\n".join(entries) + "\n      }")
        lines.append(",\n".join(fields))
        lines.append("    }")
        blocks.append("\n".join(lines))
    out.append(",\n".join(blocks))
    out.append("  ]")
    out.append("}")
    return "\n".join(out) + "\n"


# ── localization shapes ─────────────────────────────────────────────────────

def plural_group(node):
    return ((node.get("variations") or {}).get("plural")) if isinstance(node, dict) else None


def has_plural(node) -> bool:
    return any(path for path, _ in check_catalogs.plural_groups(node))


def mirror_index(catalogs: dict) -> dict:
    """key → [catalog paths that contain it], catalogs in CATALOGS order."""
    index = {}
    for path, strings in catalogs.items():
        for key in strings:
            index.setdefault(key, []).append(path)
    return index
