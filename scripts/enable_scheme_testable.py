#!/usr/bin/env python3
"""Un-skip one test target in a shared Xcode scheme, in place (CI checkouts only; Task 17).

The shared `iqamah` and `IqamahWatch` schemes keep their UI-test targets skipped so that
`xcodebuild -scheme <s> test` on PRs (ci.yml) and Cmd-U locally never run UI tests. With the
target skipped, `-only-testing:<target>` fails with exit 70 ("isn't a member of the specified
test plan or scheme"), so the nightly enables the target in its throwaway checkout first.

Usage: python3 scripts/enable_scheme_testable.py <scheme name or .xcscheme path> <target>
"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from check_workflow_properties import SCHEMES_DIR, enable_testable  # noqa: E402


def main(argv):
    if len(argv) != 2:
        print(__doc__.strip().splitlines()[-1], file=sys.stderr)
        return 2
    scheme, target = argv
    path = pathlib.Path(scheme)
    if path.suffix != ".xcscheme":
        path = pathlib.Path(__file__).resolve().parents[1] / SCHEMES_DIR / f"{scheme}.xcscheme"
    try:
        text = enable_testable(path.read_text(encoding="utf-8"), target)
    except (OSError, ValueError) as err:
        print(f"error: {path}: {err}", file=sys.stderr)
        return 1
    path.write_text(text, encoding="utf-8")
    print(f"enabled {target} in {path.name}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
