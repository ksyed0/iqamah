#!/usr/bin/env python3
"""Compare docs/i18n/cldr-plurals.json with real CLDR cardinal plural rules.

Usage:
  python3 scripts/i18n/verify_cldr_plurals.py --cldr <plurals.json> [--root <repo>]
  python3 scripts/i18n/verify_cldr_plurals.py --fetch [--root <repo>]

`plurals.json` is unicode-org/cldr-json `cldr-json/cldr-core/supplemental/plurals.json`
(--fetch downloads the current one from raw.githubusercontent.com). Every code in
docs/i18n/languages.json and in cldr-plurals.json is looked up by its own id, then by its base
language, and its sorted category list must equal the file's. Exit 0 = no differences, 1 = differences,
2 = data error.
"""
import argparse
import json
import pathlib
import sys
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parents[2]
URL = "https://raw.githubusercontent.com/unicode-org/cldr-json/main/cldr-json/cldr-core/supplemental/plurals.json"
ORDER = ["zero", "one", "two", "few", "many", "other"]


def cldr_categories(cldr: dict, code: str):
    table = cldr["supplemental"]["plurals-type-cardinal"]
    for candidate in (code.replace("-", "_"), code, code.split("-")[0]):
        if candidate in table:
            names = {k.replace("pluralRule-count-", "") for k in table[candidate]}
            return [c for c in ORDER if c in names]
    return None


def compare(cldr: dict, plurals: dict, languages: dict) -> list:
    problems = []
    declared = plurals["languages"]
    for code in sorted(set(declared) | set(languages)):
        real = cldr_categories(cldr, code)
        mine = declared.get(code) or declared.get(code.split("-")[0])
        if real is None:
            problems.append(f"{code}: not in CLDR")
        elif mine != real:
            problems.append(f"{code}: file has {mine}, CLDR has {real}")
        listed = languages.get(code, {}).get("plural_categories")
        if code in languages and listed != real:
            problems.append(f"{code}: languages.json has {listed}, CLDR has {real}")
    return problems


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--cldr", help="path to cldr-core/supplemental/plurals.json")
    parser.add_argument("--fetch", action="store_true", help="download the current plurals.json")
    parser.add_argument("--root", default=str(ROOT))
    args = parser.parse_args(argv)
    root = pathlib.Path(args.root)
    try:
        if args.fetch:
            with urllib.request.urlopen(URL, timeout=60) as response:  # noqa: S310 (fixed https URL)
                cldr = json.loads(response.read())
        elif args.cldr:
            cldr = json.loads(pathlib.Path(args.cldr).read_text(encoding="utf-8"))
        else:
            parser.error("give --cldr <file> or --fetch")
        plurals = json.loads((root / "docs/i18n/cldr-plurals.json").read_text(encoding="utf-8"))
        languages = json.loads((root / "docs/i18n/languages.json").read_text(encoding="utf-8"))["languages"]
    except (OSError, ValueError, KeyError) as error:
        print(f"error: {error}", file=sys.stderr)
        return 2
    problems = compare(cldr, plurals, languages)
    for problem in problems:
        print(problem)
    version = cldr.get("supplemental", {}).get("version", {}).get("_cldrVersion", "?")
    print(f"CLDR {version}: {'DIFFERENCES' if problems else 'no differences'}", file=sys.stderr)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
