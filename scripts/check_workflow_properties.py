#!/usr/bin/env python3
"""Static checks for the nightly and PR workflows (US-0069, TC-0117..TC-0122; Task 17).

Stdlib only (no PyYAML on the runners or dev machines): a small parser for the YAML subset the
workflows use (block maps and lists, flow lists, `|` block scalars, comments, quoted scalars).

Properties checked
  nightly.yml
    TC-0117  `on.schedule` has cron '0 2 * * *'; no push / pull_request trigger.
    TC-0118  stage order through `needs`: every smoke-* -> snapshot-tests -> ui-tests-macos
             -> ui-tests-ios -> ui-tests-watchos (TC wording: smoke-test, snapshot-test,
             ui-test-macos, ui-test-ios, ui-test-watchos).
    TC-0119  `fail-fast: false` on every matrix; every downstream stage has `if: always()`, so
             one failing stage never cancels the next.
    TC-0120  the summary job runs `if: always()`, needs every other job, writes
             $GITHUB_STEP_SUMMARY and reads each job's result as `needs.<job>.result` (an
             expression cannot index `needs` with a shell variable).
    US-0069  every UI-test job runs the Arabic pilot test (`testArabicLaunchShowsArabicAndMirrors`).
  ci.yml
    TC-0121  the job set is the documented baseline plus `snapshot-tests` only; CI runs on
             pull_request; no UI-test target is named, and the schemes CI tests keep their UI
             testables skipped (that is what keeps UI tests off PRs).
             `catalog-gates` runs this checker.
  both
    - a step that pipes xcodebuild / swift test must fail when they fail: `set -o pipefail`
      BEFORE the step's first pipe, `shell: bash` (GitHub runs `bash -eo pipefail`), or
      `exit ${PIPESTATUS[0]}`.
    - each UI-test job sets env TEST_RUNNER_CI (forwarded to test runners as CI) so the Arabic
      pilot tests fail instead of skipping when the catalog cannot be read.
    - every `-only-testing:` / `-skip-testing:` Target/Class/method exists in the sources.
    - nightly: a test target skipped in its scheme is enabled (enable_scheme_testable.py) in the
      same job before it runs; otherwise xcodebuild exits 70 ("isn't a member of the scheme").
  TC-0122 (nightly wall-clock < 20 min) is a runtime property: it is reported, not enforced.
  The critical-path sum of `timeout-minutes` (longest smoke job + the four chained stages) is
  printed for information; it is far above 20 min, and the budget is an open owner decision
  (re-baseline or split; BUG-0072).

Usage: python3 scripts/check_workflow_properties.py [--repo PATH]   (exit 1 on any violation)
"""
from __future__ import annotations

import argparse
import pathlib
import re
import sys

# ── Minimal YAML subset parser ────────────────────────────────────────────────


def _strip_comment(line: str) -> str:
    out, quote = [], None
    for i, ch in enumerate(line):
        if quote:
            if ch == quote:
                quote = None
        elif ch in "'\"":
            quote = ch
        elif ch == "#" and (i == 0 or line[i - 1] in " \t"):
            break
        out.append(ch)
    return "".join(out).rstrip()


def _scalar(text: str):
    t = text.strip()
    if t == "":
        return None
    if len(t) >= 2 and t[0] == t[-1] and t[0] in "'\"":
        return t[1:-1]
    if t.startswith("[") and t.endswith("]"):
        inner = t[1:-1].strip()
        return [_scalar(p) for p in inner.split(",")] if inner else []
    if t in ("true", "True"):
        return True
    if t in ("false", "False"):
        return False
    if re.fullmatch(r"-?\d+", t):
        return int(t)
    return t


_KEY = re.compile(r"^([^\s'\"][^:]*?|'[^']*'|\"[^\"]*\"):(?:\s+(.*))?$")


class _Lines:
    def __init__(self, text: str):
        self.raw = text.splitlines()
        self.i = 0

    def peek(self):
        """(indent, content) of the next meaningful line, or None."""
        while self.i < len(self.raw):
            line = self.raw[self.i]
            content = _strip_comment(line)
            if content.strip():
                return len(content) - len(content.lstrip(" ")), content.strip()
            self.i += 1
        return None


def _block_scalar(lines: _Lines, parent_indent: int) -> str:
    collected, indent = [], None
    while lines.i < len(lines.raw):
        line = lines.raw[lines.i]
        if line.strip() == "":
            collected.append("")
            lines.i += 1
            continue
        cur = len(line) - len(line.lstrip(" "))
        if cur <= parent_indent:
            break
        if indent is None:
            indent = cur
        collected.append(line[indent:])
        lines.i += 1
    while collected and collected[-1] == "":
        collected.pop()
    return "\n".join(collected) + "\n" if collected else ""


def _value(lines: _Lines, rest: str | None, indent: int):
    if rest is None or rest == "":
        nxt = lines.peek()
        if nxt is None or nxt[0] < indent or (nxt[0] == indent and not nxt[1].startswith("- ")):
            return None
        return _node(lines, nxt[0])
    if rest in ("|", "|-", "|+", ">", ">-"):
        return _block_scalar(lines, indent)
    return _scalar(rest)


def _map_entries(lines: _Lines, indent: int, into: dict):
    while True:
        nxt = lines.peek()
        if nxt is None or nxt[0] != indent or nxt[1].startswith("- "):
            return into
        m = _KEY.match(nxt[1])
        if not m:
            raise ValueError(f"line {lines.i + 1}: unsupported YAML: {nxt[1]!r}")
        lines.i += 1
        key = _scalar(m.group(1))
        into[key] = _value(lines, m.group(2), indent)


def _node(lines: _Lines, indent: int):
    nxt = lines.peek()
    if nxt[1].startswith("- ") or nxt[1] == "-":
        items = []
        while True:
            nxt = lines.peek()
            if nxt is None or nxt[0] != indent or not (nxt[1].startswith("- ") or nxt[1] == "-"):
                return items
            body = nxt[1][2:].strip() if nxt[1] != "-" else ""
            lines.i += 1
            m = _KEY.match(body) if body else None
            if m and not body.startswith(("'", '"', "[")):
                item_indent = indent + 2
                item = {_scalar(m.group(1)): _value(lines, m.group(2), item_indent)}
                items.append(_map_entries(lines, item_indent, item))
            elif body:
                items.append(_scalar(body))
            else:
                items.append(_node(lines, lines.peek()[0]))
    return _map_entries(lines, indent, {})


def parse_yaml(text: str):
    lines = _Lines(text)
    first = lines.peek()
    return {} if first is None else _node(lines, first[0])


# ── Shared helpers ───────────────────────────────────────────────────────────

# Test target -> folders holding its sources (relative to the repository root).
TARGET_SOURCES = {
    "iqamahTests": ["Tests"],
    "iqamahUITests": ["iqamahUITests"],
    "iqamahiOSUITests": ["iqamahiOSUITests"],
    "IqamahvisionOSUITests": ["iqamahiOSUITests", "IqamahvisionOSUITests"],
    "IqamahWatchUITests": ["IqamahWatchUITests"],
    "IqamahWatchTests": ["IqamahWatchTests"],
    "iqamahIOSTests": ["iqamahIOSTests"],
}
UI_TARGETS = {"iqamahUITests", "iqamahiOSUITests", "IqamahvisionOSUITests", "IqamahWatchUITests"}
SCHEMES_DIR = "iqamah.xcodeproj/xcshareddata/xcschemes"
ARABIC_PILOT_TEST = "testArabicLaunchShowsArabicAndMirrors"

_TESTABLE = re.compile(r"<TestableReference\b(?P<attrs>[^>]*)>(?P<body>.*?)</TestableReference>", re.S)


def skipped_testables_in(scheme_text: str) -> set[str]:
    out = set()
    for m in _TESTABLE.finditer(scheme_text):
        name = re.search(r'BlueprintName\s*=\s*"([^"]+)"', m.group("body"))
        if name and re.search(r'skipped\s*=\s*"YES"', m.group("attrs")):
            out.add(name.group(1))
    return out


def enable_testable(scheme_text: str, target: str) -> str:
    """Return the scheme text with `target`'s TestableReference set to skipped = "NO"."""
    for m in _TESTABLE.finditer(scheme_text):
        if re.search(rf'BlueprintName\s*=\s*"{re.escape(target)}"', m.group("body")):
            attrs = re.sub(r'skipped\s*=\s*"YES"', 'skipped = "NO"', m.group("attrs"))
            return scheme_text[:m.start("attrs")] + attrs + scheme_text[m.end("attrs"):]
    raise ValueError(f"no TestableReference for {target!r} in the scheme")


def _scheme_skips(repo: pathlib.Path, scheme: str) -> set[str]:
    path = repo / SCHEMES_DIR / f"{scheme}.xcscheme"
    return skipped_testables_in(path.read_text(encoding="utf-8")) if path.exists() else set()


def _jobs(wf) -> dict:
    jobs = wf.get("jobs") or {}
    return {k: (v or {}) for k, v in jobs.items()}


def _as_list(v):
    if v is None:
        return []
    return v if isinstance(v, list) else [v]


def _steps(job):
    return [s for s in _as_list(job.get("steps")) if isinstance(s, dict)]


def _run(step) -> str:
    r = step.get("run")
    return r if isinstance(r, str) else ""


def _triggers(wf) -> dict:
    # A bare `on:` key may have been read as True by YAML 1.1 parsers; ours keeps it as "on".
    on = wf.get("on", wf.get(True))
    if isinstance(on, list):
        return {k: None for k in on}
    if isinstance(on, str):
        return {on: None}
    return on or {}


def _step_label(job_id, step):
    return f"{job_id} / {step.get('name') or (_run(step).strip().splitlines() or ['?'])[0]}"


def check_fail_fast(wf, label: str) -> list[str]:
    errs = []
    for job_id, job in _jobs(wf).items():
        strategy = job.get("strategy")
        if isinstance(strategy, dict) and "matrix" in strategy and strategy.get("fail-fast") is not False:
            errs.append(f"TC-0119 {label}: job {job_id} has a matrix without `fail-fast: false`")
    return errs


_PIPED_TOOL = re.compile(r"(xcodebuild|swift test)[^\n]*(\\\n[^\n]*)*\|", re.M)


def check_pipefail(wf, label: str) -> list[str]:
    errs = []
    default_shell = ((wf.get("defaults") or {}).get("run") or {}).get("shell")
    for job_id, job in _jobs(wf).items():
        job_shell = ((job.get("defaults") or {}).get("run") or {}).get("shell")
        for step in _steps(job):
            run = _run(step)
            if not _PIPED_TOOL.search(run):
                continue
            shell = step.get("shell") or job_shell or default_shell
            if shell == "bash" or (isinstance(shell, str) and "pipefail" in shell):
                continue
            if "PIPESTATUS" in run:
                continue
            first_pipe = re.search(r"(?<!\|)\|(?!\|)", run)
            setting = re.search(r"set -[a-z]*o pipefail", run)
            if setting and first_pipe and setting.start() < first_pipe.start():
                continue
            errs.append(f"{label}: step '{_step_label(job_id, step)}' pipes xcodebuild/swift test "
                        f"without pipefail (failures would be reported green)")
    return errs


_TESTING_ARG = re.compile(r"-(?:only|skip)-testing:([A-Za-z0-9_]+)(?:/([A-Za-z0-9_]+))?(?:/([A-Za-z0-9_]+))?")


def _sources(repo: pathlib.Path, target: str) -> list[str]:
    texts = []
    for folder in TARGET_SOURCES.get(target, []):
        base = repo / folder
        if base.is_dir():
            texts += [p.read_text(encoding="utf-8", errors="replace") for p in sorted(base.rglob("*.swift"))]
    return texts


def _class_body(text: str, cls: str) -> str | None:
    m = re.search(rf"\bclass\s+{re.escape(cls)}\b[^{{]*{{", text)
    if not m:
        return None
    depth, i = 1, m.end()
    while i < len(text) and depth:
        depth += {"{": 1, "}": -1}.get(text[i], 0)
        i += 1
    return text[m.end():i]


def check_test_selectors(wf, repo: pathlib.Path, label: str) -> list[str]:
    errs = []
    for job_id, job in _jobs(wf).items():
        for step in _steps(job):
            for target, cls, method in _TESTING_ARG.findall(_run(step)):
                where = f"{label}: step '{_step_label(job_id, step)}'"
                sel = "/".join(p for p in (target, cls, method) if p)
                if target not in TARGET_SOURCES:
                    errs.append(f"{where} names unknown test target {target!r} ({sel})")
                    continue
                if not cls:
                    continue
                bodies = [b for b in (_class_body(t, cls) for t in _sources(repo, target)) if b is not None]
                if not bodies:
                    errs.append(f"{where}: class {cls!r} not found in {target} ({sel})")
                elif method and not any(re.search(rf"\bfunc\s+{re.escape(method)}\s*\(", b) for b in bodies):
                    errs.append(f"{where}: test {cls}/{method} not found in {target} ({sel})")
    return errs


_SCHEME_ARG = re.compile(r"-scheme\s+['\"]?([A-Za-z0-9_-]+)")


def check_skipped_testables_enabled(wf, repo: pathlib.Path, label: str) -> list[str]:
    errs = []
    for job_id, job in _jobs(wf).items():
        enabled: set[tuple[str, str]] = set()
        for step in _steps(job):
            run = _run(step)
            for scheme, target in re.findall(r"enable_scheme_testable\.py\s+(\S+)\s+(\S+)", run):
                enabled.add((scheme, target))
            schemes = _SCHEME_ARG.findall(run)
            if not schemes or "xcodebuild" not in run:
                continue
            skipped = _scheme_skips(repo, schemes[0])
            for target, _cls, _method in _TESTING_ARG.findall(run):
                if target in skipped and (schemes[0], target) not in enabled:
                    errs.append(f"{label}: step '{_step_label(job_id, step)}' runs {target}, which is skipped "
                                f"in scheme {schemes[0]}; enable it first "
                                f"(python3 scripts/enable_scheme_testable.py {schemes[0]} {target})")
    return errs


# ── nightly.yml ──────────────────────────────────────────────────────────────

NIGHTLY_CHAIN = ["snapshot-tests", "ui-tests-macos", "ui-tests-ios", "ui-tests-watchos"]
SUMMARY_JOB = "summary"


def check_nightly(wf, repo: pathlib.Path) -> list[str]:
    errs = []
    label = "nightly.yml"
    triggers = _triggers(wf)
    crons = [s.get("cron") for s in _as_list(triggers.get("schedule")) if isinstance(s, dict)]
    if "0 2 * * *" not in crons:
        errs.append(f"TC-0117 {label}: no schedule cron '0 2 * * *' (found {crons})")
    for bad in ("push", "pull_request", "pull_request_target"):
        if bad in triggers:
            errs.append(f"TC-0117 {label}: nightly must not run on {bad}")

    jobs = _jobs(wf)
    smoke = sorted(j for j in jobs if j.startswith("smoke-"))
    if not smoke:
        errs.append(f"TC-0118 {label}: no smoke-* jobs")
    previous = smoke
    for job_id in NIGHTLY_CHAIN:
        if job_id not in jobs:
            errs.append(f"TC-0118 {label}: missing job {job_id}")
            previous = [job_id]
            continue
        needs = set(_as_list(jobs[job_id].get("needs")))
        for dep in previous:
            if dep not in needs:
                errs.append(f"TC-0118 {label}: {job_id} must need {dep} (needs {sorted(needs)})")
        if str(jobs[job_id].get("if", "")).replace(" ", "") != "always()":
            errs.append(f"TC-0119 {label}: {job_id} needs `if: always()` so an earlier failure "
                        f"does not cancel it")
        previous = [job_id]

    summary = jobs.get(SUMMARY_JOB)
    if summary is None:
        errs.append(f"TC-0120 {label}: no {SUMMARY_JOB} job")
    else:
        if str(summary.get("if", "")).replace(" ", "") != "always()":
            errs.append(f"TC-0120 {label}: {SUMMARY_JOB} must run `if: always()`")
        needs = set(_as_list(summary.get("needs")))
        text = "\n".join(_run(s) for s in _steps(summary))
        for job_id in jobs:
            if job_id == SUMMARY_JOB:
                continue
            if job_id not in needs:
                errs.append(f"TC-0120 {label}: {SUMMARY_JOB} must need {job_id}")
            if f"needs.{job_id}.result" not in text:
                errs.append(f"TC-0120 {label}: {SUMMARY_JOB} never reports needs.{job_id}.result")
        if "GITHUB_STEP_SUMMARY" not in text:
            errs.append(f"TC-0120 {label}: {SUMMARY_JOB} does not write $GITHUB_STEP_SUMMARY")
        for m in re.finditer(r"needs\[\s*[A-Za-z_]+\s*\]", text):
            errs.append(f"TC-0120 {label}: `{m.group(0)}` indexes `needs` with a name, not a job id; "
                        f"expressions are expanded before the shell runs, so the result is empty")

    for job_id in ("ui-tests-macos", "ui-tests-ios", "ui-tests-watchos"):
        if job_id in jobs and str((jobs[job_id].get("env") or {}).get("TEST_RUNNER_CI", "")) not in ("true", "1"):
            errs.append(f"US-0069 {label}: {job_id} must set env TEST_RUNNER_CI so the Arabic pilot tests "
                        f"fail (not skip) on CI when the catalog cannot be read")
        if job_id in jobs and ARABIC_PILOT_TEST not in "\n".join(_run(s) for s in _steps(jobs[job_id])):
            errs.append(f"US-0069 {label}: {job_id} does not run the Arabic pilot ({ARABIC_PILOT_TEST})")

    errs += check_fail_fast(wf, label)
    errs += check_pipefail(wf, label)
    errs += check_test_selectors(wf, repo, label)
    errs += check_skipped_testables_enabled(wf, repo, label)
    return errs


def nightly_critical_path_minutes(wf) -> int:
    jobs = _jobs(wf)
    smoke = max((int(j.get("timeout-minutes", 360)) for k, j in jobs.items() if k.startswith("smoke-")), default=0)
    chain = sum(int(jobs[k].get("timeout-minutes", 360)) for k in NIGHTLY_CHAIN if k in jobs)
    return smoke + chain


# ── ci.yml ───────────────────────────────────────────────────────────────────

# Jobs CI had before US-0069 (the documented baseline); US-0069 adds snapshot-tests only.
CI_BASELINE_JOBS = {"code-quality", "build", "test", "catalog-gates", "pr-title"}
CI_ADDED_JOBS = {"snapshot-tests"}
# Schemes that ci.yml tests with a plain `test` action: their UI testables must stay skipped.
CI_TESTED_SCHEMES = {"iqamah": "iqamahUITests", "IqamahWatch": "IqamahWatchUITests"}


def check_ci(wf, repo: pathlib.Path) -> list[str]:
    errs = []
    label = "ci.yml"
    if "pull_request" not in _triggers(wf):
        errs.append(f"TC-0121 {label}: CI must run on pull_request")
    jobs = _jobs(wf)
    expected = CI_BASELINE_JOBS | CI_ADDED_JOBS
    for extra in sorted(set(jobs) - expected):
        errs.append(f"TC-0121 {label}: unexpected job {extra!r}: the PR workflow gains snapshot-tests only")
    for missing in sorted(expected - set(jobs)):
        errs.append(f"TC-0121 {label}: missing job {missing!r}")
    for job_id, job in jobs.items():
        for step in _steps(job):
            for target, _c, _m in _TESTING_ARG.findall(_run(step)):
                if target in UI_TARGETS:
                    errs.append(f"TC-0121 {label}: step '{_step_label(job_id, step)}' runs UI-test target "
                                f"{target} on PRs (UI tests are nightly only)")
    for scheme, ui_target in CI_TESTED_SCHEMES.items():
        path = repo / SCHEMES_DIR / f"{scheme}.xcscheme"
        if path.exists() and ui_target not in _scheme_skips(repo, scheme):
            errs.append(f"TC-0121 {label}: {ui_target} is not skipped in {scheme}.xcscheme, so "
                        f"`xcodebuild -scheme {scheme} test` on PRs would run UI tests")
    gates = jobs.get("catalog-gates")
    if gates is not None and "check_workflow_properties.py" not in "\n".join(_run(s) for s in _steps(gates)):
        errs.append(f"{label}: catalog-gates must run scripts/check_workflow_properties.py")
    errs += check_fail_fast(wf, label)
    errs += check_pipefail(wf, label)
    errs += check_test_selectors(wf, repo, label)
    return errs


# ── Entry point ──────────────────────────────────────────────────────────────


def _load(repo: pathlib.Path, name: str):
    return parse_yaml((repo / ".github/workflows" / name).read_text(encoding="utf-8"))


def check_repo(repo: pathlib.Path) -> list[str]:
    return check_nightly(_load(repo, "nightly.yml"), repo) + check_ci(_load(repo, "ci.yml"), repo)


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--repo", default=str(pathlib.Path(__file__).resolve().parents[1]))
    args = parser.parse_args(argv)
    repo = pathlib.Path(args.repo)
    errors = check_repo(repo)
    for e in errors:
        print(f"::error::{e}" if "GITHUB_ACTIONS" in __import__("os").environ else f"ERROR: {e}")
    minutes = nightly_critical_path_minutes(_load(repo, "nightly.yml"))
    print(f"info: TC-0122 nightly critical-path timeout budget = {minutes} min; the < 20 min "
          f"wall-clock target is OPEN (needs a real run and an owner decision, BUG-0072), not enforced here")
    print("workflow properties: OK" if not errors else f"workflow properties: {len(errors)} violation(s)")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
