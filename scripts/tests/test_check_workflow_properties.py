"""Tests for scripts/check_workflow_properties.py (Task 17, US-0069 TC-0117..0122).

Run: python3 -m unittest discover scripts/tests
"""
import importlib.util
import pathlib
import tempfile
import textwrap
import unittest

SCRIPTS = pathlib.Path(__file__).resolve().parents[1]
REPO = SCRIPTS.parent
spec = importlib.util.spec_from_file_location("check_workflow_properties", SCRIPTS / "check_workflow_properties.py")
cwp = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cwp)


def y(text):
    return cwp.parse_yaml(textwrap.dedent(text))


GOOD_NIGHTLY = """
name: Nightly
on:
  schedule:
    - cron: '0 2 * * *'
  workflow_dispatch:
jobs:
  smoke-macos:
    runs-on: macos-15
    strategy:
      fail-fast: false
      matrix:
        toolchain: [stable, latest]
    steps:
      - run: bash scripts/smoke-test.sh macos
  smoke-ios:
    runs-on: macos-15
    steps:
      - run: bash scripts/smoke-test.sh ios
  snapshot-tests:
    needs: [smoke-macos, smoke-ios]
    if: always()
    steps:
      - name: Run snapshot tests
        run: |
          set -o pipefail
          xcodebuild test -only-testing:iqamahTests/SnapA 2>&1 | tee /tmp/x.log | tail -5
  ui-tests-macos:
    needs: [snapshot-tests]
    if: always()
    env:
      TEST_RUNNER_CI: "true"
    steps:
      - name: Enable
        run: python3 scripts/enable_scheme_testable.py iqamah iqamahUITests
      - name: Run macOS XCUITests
        shell: bash
        run: |
          xcodebuild test -scheme iqamah -only-testing:iqamahUITests 2>&1 | tail -5
      - name: Run macOS XCUITests (ar)
        shell: bash
        run: |
          xcodebuild test -scheme iqamah -only-testing:iqamahUITests/MacUI/testArabicLaunchShowsArabicAndMirrors | tail
  ui-tests-ios:
    needs: [ui-tests-macos]
    if: always()
    env:
      TEST_RUNNER_CI: "true"
    steps:
      - name: Run iPhone XCUITests
        run: |
          set -o pipefail
          xcodebuild test -scheme iqamah-iOS -only-testing:iqamahiOSUITests -skip-testing:iqamahiOSUITests/PhoneUI/testArabicLaunchShowsArabicAndMirrors | tail
      - name: Run iPhone XCUITests (ar)
        run: |
          set -o pipefail
          xcodebuild test -scheme iqamah-iOS -only-testing:iqamahiOSUITests/PhoneUI/testArabicLaunchShowsArabicAndMirrors | tail
  ui-tests-watchos:
    needs: [ui-tests-ios]
    if: always()
    env:
      TEST_RUNNER_CI: "true"
    steps:
      - name: Enable
        run: python3 scripts/enable_scheme_testable.py IqamahWatch IqamahWatchUITests
      - name: Run watchOS XCUITests
        run: |
          set -o pipefail
          xcodebuild test -scheme IqamahWatch -only-testing:IqamahWatchUITests -only-testing:IqamahWatchUITests/WatchUI/testArabicLaunchShowsArabicAndMirrors | tail
  summary:
    runs-on: ubuntu-latest
    needs: [smoke-macos, smoke-ios, snapshot-tests, ui-tests-macos, ui-tests-ios, ui-tests-watchos]
    if: always()
    steps:
      - name: Write summary
        run: |
          echo "${{ needs.smoke-macos.result }} ${{ needs.smoke-ios.result }}" >> $GITHUB_STEP_SUMMARY
          echo "${{ needs.snapshot-tests.result }} ${{ needs.ui-tests-macos.result }}" >> $GITHUB_STEP_SUMMARY
          echo "${{ needs.ui-tests-ios.result }} ${{ needs.ui-tests-watchos.result }}" >> $GITHUB_STEP_SUMMARY
"""

GOOD_CI = """
name: CI
on:
  push:
    branches: [main]
  pull_request:
    branches: [main]
jobs:
  code-quality:
    strategy:
      fail-fast: false
      matrix:
        tool: [SwiftLint, SwiftFormat]
    steps:
      - run: swiftlint
  build:
    steps:
      - run: |
          xcodebuild build | xcpretty && exit ${PIPESTATUS[0]}
  test:
    needs: build
    steps:
      - run: |
          xcodebuild -scheme iqamah test | xcpretty && exit ${PIPESTATUS[0]}
  snapshot-tests:
    needs: build
    steps:
      - name: Run snapshot tests
        run: |
          xcodebuild test -only-testing:iqamahTests/SnapA | xcpretty && exit ${PIPESTATUS[0]}
  catalog-gates:
    runs-on: ubuntu-latest
    steps:
      - run: python3 -m unittest discover scripts/tests
      - run: python3 scripts/check_workflow_properties.py
  pr-title:
    if: github.event_name == 'pull_request'
    steps:
      - uses: amannn/action-semantic-pull-request@v5
"""

SCHEME = """<?xml version="1.0" encoding="UTF-8"?>
<Scheme>
   <TestAction>
      <Testables>
         <TestableReference
            skipped = "NO">
            <BuildableReference
               BlueprintName = "{unit}"
               ReferencedContainer = "container:iqamah.xcodeproj">
            </BuildableReference>
         </TestableReference>
         <TestableReference
            skipped = "YES">
            <BuildableReference
               BlueprintName = "{ui}"
               ReferencedContainer = "container:iqamah.xcodeproj">
            </BuildableReference>
         </TestableReference>
      </Testables>
   </TestAction>
</Scheme>
"""


class FakeRepo:
    """A temporary repository with the test folders and schemes the fixtures name."""

    def __init__(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = pathlib.Path(self.tmp.name)
        self.write("Tests/Snap.swift", "final class SnapA: XCTestCase { func testA() {} }\n")
        self.write("iqamahUITests/Mac.swift",
                   "final class MacUI: XCTestCase {\n    func testArabicLaunchShowsArabicAndMirrors() throws {}\n}\n")
        self.write("iqamahiOSUITests/Phone.swift",
                   "final class PhoneUI: XCTestCase {\n    func testArabicLaunchShowsArabicAndMirrors() throws {}\n}\n")
        self.write("IqamahWatchUITests/Watch.swift",
                   "final class WatchUI: XCTestCase {\n    func testArabicLaunchShowsArabicAndMirrors() throws {}\n}\n")
        schemes = "iqamah.xcodeproj/xcshareddata/xcschemes/"
        self.write(schemes + "iqamah.xcscheme", SCHEME.format(unit="iqamahTests", ui="iqamahUITests"))
        self.write(schemes + "IqamahWatch.xcscheme", SCHEME.format(unit="IqamahWatchTests", ui="IqamahWatchUITests"))
        self.write(schemes + "iqamah-iOS.xcscheme",
                   SCHEME.format(unit="iqamahiOSUITests", ui="Unused").replace('"YES"', '"NO"'))

    def write(self, rel, text):
        path = self.root / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")

    def cleanup(self):
        self.tmp.cleanup()


class ParserTests(unittest.TestCase):
    def test_parses_the_workflow_subset(self):
        wf = y("""
            name: X  # trailing comment
            on:
              schedule:
                - cron: '0 2 * * *'
            jobs:
              a:
                needs: [b, c]
                strategy:
                  fail-fast: false
                steps:
                  - name: One
                    run: |
                      echo hi
                      echo there
                  - uses: actions/checkout@v4
            """)
        self.assertEqual(wf["name"], "X")
        self.assertEqual(wf["on"]["schedule"][0]["cron"], "0 2 * * *")
        job = wf["jobs"]["a"]
        self.assertEqual(job["needs"], ["b", "c"])
        self.assertIs(job["strategy"]["fail-fast"], False)
        self.assertEqual(job["steps"][0]["run"], "echo hi\necho there\n")
        self.assertEqual(job["steps"][1]["uses"], "actions/checkout@v4")

    def test_parses_the_real_workflows(self):
        for name in ("nightly.yml", "ci.yml"):
            wf = cwp.parse_yaml((REPO / ".github/workflows" / name).read_text(encoding="utf-8"))
            self.assertIn("jobs", wf, name)
            self.assertTrue(all(isinstance(j, dict) for j in wf["jobs"].values()), name)


class NightlyChecksTests(unittest.TestCase):
    def setUp(self):
        self.repo = FakeRepo()
        self.addCleanup(self.repo.cleanup)

    def errors(self, nightly=GOOD_NIGHTLY):
        return cwp.check_nightly(y(nightly), self.repo.root)

    def test_good_nightly_passes(self):
        self.assertEqual(self.errors(), [])

    def test_tc0117_wrong_cron_fails(self):
        errs = self.errors(GOOD_NIGHTLY.replace("'0 2 * * *'", "'0 3 * * *'"))
        self.assertTrue(any("TC-0117" in e for e in errs), errs)

    def test_tc0117_pr_trigger_fails(self):
        errs = self.errors(GOOD_NIGHTLY.replace("  workflow_dispatch:\n", "  pull_request:\n"))
        self.assertTrue(any("TC-0117" in e and "pull_request" in e for e in errs), errs)

    def test_tc0118_broken_order_fails(self):
        errs = self.errors(GOOD_NIGHTLY.replace("    needs: [ui-tests-macos]\n", "    needs: [snapshot-tests]\n"))
        self.assertTrue(any("TC-0118" in e and "ui-tests-ios" in e for e in errs), errs)

    def test_tc0118_snapshot_must_wait_for_every_smoke_job(self):
        errs = self.errors(GOOD_NIGHTLY.replace("    needs: [smoke-macos, smoke-ios]\n", "    needs: [smoke-macos]\n"))
        self.assertTrue(any("TC-0118" in e and "smoke-ios" in e for e in errs), errs)

    def test_tc0119_fail_fast_true_fails(self):
        errs = self.errors(GOOD_NIGHTLY.replace("fail-fast: false", "fail-fast: true"))
        self.assertTrue(any("TC-0119" in e for e in errs), errs)

    def test_tc0119_downstream_stage_without_always_fails(self):
        errs = self.errors(GOOD_NIGHTLY.replace("    needs: [ui-tests-ios]\n    if: always()\n",
                                                "    needs: [ui-tests-ios]\n"))
        self.assertTrue(any("TC-0119" in e and "ui-tests-watchos" in e for e in errs), errs)

    def test_tc0120_summary_with_shell_variable_needs_index_fails(self):
        bad = GOOD_NIGHTLY.replace('echo "${{ needs.smoke-macos.result }} ${{ needs.smoke-ios.result }}"',
                                   'result="${{ needs[job].result }}"')
        errs = self.errors(bad)
        self.assertTrue(any("TC-0120" in e and "needs[" in e for e in errs), errs)
        self.assertTrue(any("TC-0120" in e and "smoke-ios" in e for e in errs), errs)

    def test_tc0120_summary_must_run_always_and_need_every_job(self):
        bad = GOOD_NIGHTLY.replace(
            "    needs: [smoke-macos, smoke-ios, snapshot-tests, ui-tests-macos, ui-tests-ios, ui-tests-watchos]\n    if: always()\n",
            "    needs: [smoke-macos, smoke-ios, snapshot-tests, ui-tests-macos, ui-tests-ios]\n")
        errs = self.errors(bad)
        self.assertTrue(any("TC-0120" in e and "always()" in e for e in errs), errs)
        self.assertTrue(any("TC-0120" in e and "ui-tests-watchos" in e for e in errs), errs)

    def test_piped_xcodebuild_without_pipefail_fails(self):
        bad = GOOD_NIGHTLY.replace("          set -o pipefail\n          xcodebuild test -only-testing:iqamahTests/SnapA",
                                   "          xcodebuild test -only-testing:iqamahTests/SnapA")
        errs = self.errors(bad)
        self.assertTrue(any("pipefail" in e and "snapshot-tests" in e for e in errs), errs)

    def test_pipefail_set_after_the_first_pipe_fails(self):
        bad = GOOD_NIGHTLY.replace(
            "          set -o pipefail\n          xcodebuild test -only-testing:iqamahTests/SnapA 2>&1 | tee /tmp/x.log | tail -5\n",
            "          xcodebuild test -only-testing:iqamahTests/SnapA 2>&1 | tee /tmp/x.log | tail -5\n          set -o pipefail\n")
        self.assertNotEqual(bad, GOOD_NIGHTLY)
        errs = self.errors(bad)
        self.assertTrue(any("pipefail" in e and "snapshot-tests" in e for e in errs), errs)

    def test_ui_job_without_test_runner_ci_fails(self):
        bad = GOOD_NIGHTLY.replace("    needs: [snapshot-tests]\n    if: always()\n    env:\n      TEST_RUNNER_CI: \"true\"\n",
                                   "    needs: [snapshot-tests]\n    if: always()\n")
        self.assertNotEqual(bad, GOOD_NIGHTLY)
        errs = self.errors(bad)
        self.assertTrue(any("TEST_RUNNER_CI" in e and "ui-tests-macos" in e for e in errs), errs)

    def test_tc0122_critical_path_sums_longest_smoke_and_the_chain(self):
        wf = y("""
            jobs:
              smoke-a:
                timeout-minutes: 8
              smoke-b:
                timeout-minutes: 12
              snapshot-tests:
                timeout-minutes: 10
              ui-tests-macos:
                timeout-minutes: 15
              ui-tests-ios:
                timeout-minutes: 40
              ui-tests-watchos:
                timeout-minutes: 15
            """)
        self.assertEqual(cwp.nightly_critical_path_minutes(wf), 92)

    def test_tc0122_is_reported_not_enforced(self):
        self.assertGreater(cwp.nightly_critical_path_minutes(y(GOOD_NIGHTLY)), 20)
        self.assertEqual(self.errors(), [])

    def test_only_testing_unknown_class_fails(self):
        bad = GOOD_NIGHTLY.replace("iqamahiOSUITests/PhoneUI/testArabicLaunchShowsArabicAndMirrors | tail\n  ui-tests-watchos",
                                   "iqamahiOSUITests/IqamahiOSUITests/testIPadLandscapeTwoColumns | tail\n  ui-tests-watchos")
        errs = self.errors(bad)
        self.assertTrue(any("IqamahiOSUITests/testIPadLandscapeTwoColumns" in e for e in errs), errs)

    def test_only_testing_unknown_method_fails(self):
        bad = GOOD_NIGHTLY.replace("-only-testing:iqamahTests/SnapA", "-only-testing:iqamahTests/SnapA/testNope")
        errs = self.errors(bad)
        self.assertTrue(any("testNope" in e for e in errs), errs)

    def test_skipped_testable_must_be_enabled_before_running(self):
        bad = GOOD_NIGHTLY.replace(
            "      - name: Enable\n        run: python3 scripts/enable_scheme_testable.py iqamah iqamahUITests\n", "")
        errs = self.errors(bad)
        self.assertTrue(any("iqamahUITests" in e and "skipped" in e for e in errs), errs)

    def test_us0069_each_ui_job_runs_the_arabic_pilot(self):
        bad = GOOD_NIGHTLY.replace(
            " -only-testing:IqamahWatchUITests/WatchUI/testArabicLaunchShowsArabicAndMirrors", "")
        errs = self.errors(bad)
        self.assertTrue(any("US-0069" in e and "ui-tests-watchos" in e for e in errs), errs)


class CIChecksTests(unittest.TestCase):
    def setUp(self):
        self.repo = FakeRepo()
        self.addCleanup(self.repo.cleanup)

    def errors(self, ci=GOOD_CI):
        return cwp.check_ci(y(ci), self.repo.root)

    def test_good_ci_passes(self):
        self.assertEqual(self.errors(), [])

    def test_tc0121_extra_job_fails(self):
        bad = GOOD_CI.replace("  pr-title:\n", "  ui-tests:\n    steps:\n      - run: echo\n  pr-title:\n")
        errs = self.errors(bad)
        self.assertTrue(any("TC-0121" in e and "ui-tests" in e for e in errs), errs)

    def test_tc0121_missing_snapshot_job_fails(self):
        bad = GOOD_CI.replace("  snapshot-tests:\n", "  snapshots:\n")
        errs = self.errors(bad)
        self.assertTrue(any("TC-0121" in e and "snapshot-tests" in e for e in errs), errs)

    def test_tc0121_no_pull_request_trigger_fails(self):
        bad = GOOD_CI.replace("  pull_request:\n    branches: [main]\n", "")
        errs = self.errors(bad)
        self.assertTrue(any("TC-0121" in e and "pull_request" in e for e in errs), errs)

    def test_tc0121_ui_target_on_pr_fails(self):
        bad = GOOD_CI.replace("-only-testing:iqamahTests/SnapA", "-only-testing:iqamahUITests")
        errs = self.errors(bad)
        self.assertTrue(any("TC-0121" in e and "iqamahUITests" in e for e in errs), errs)

    def test_tc0121_unskipped_ui_testable_in_pr_scheme_fails(self):
        self.repo.write("iqamah.xcodeproj/xcshareddata/xcschemes/iqamah.xcscheme",
                        SCHEME.format(unit="iqamahTests", ui="iqamahUITests").replace('"YES"', '"NO"'))
        errs = self.errors()
        self.assertTrue(any("TC-0121" in e and "iqamah.xcscheme" in e for e in errs), errs)

    def test_ci_matrix_fail_fast_true_fails(self):
        errs = self.errors(GOOD_CI.replace("fail-fast: false", "fail-fast: true"))
        self.assertTrue(any("fail-fast" in e for e in errs), errs)

    def test_ci_piped_swift_test_without_pipefail_fails(self):
        bad = GOOD_CI.replace("      - run: swiftlint\n", "      - run: |\n          swift test 2>&1 | tail -5\n")
        errs = self.errors(bad)
        self.assertTrue(any("pipefail" in e and "code-quality" in e for e in errs), errs)

    def test_catalog_gates_must_run_this_checker(self):
        bad = GOOD_CI.replace("      - run: python3 scripts/check_workflow_properties.py\n", "")
        errs = self.errors(bad)
        self.assertTrue(any("catalog-gates" in e and "check_workflow_properties" in e for e in errs), errs)


class EnableSchemeTestableTests(unittest.TestCase):
    def test_enables_only_the_named_testable(self):
        text = SCHEME.format(unit="iqamahTests", ui="iqamahUITests")
        out = cwp.enable_testable(text, "iqamahUITests")
        self.assertEqual(cwp.skipped_testables_in(out), set())
        self.assertEqual(cwp.skipped_testables_in(text), {"iqamahUITests"})
        self.assertEqual(out.count('skipped = "NO"'), 2)

    def test_unknown_testable_raises(self):
        with self.assertRaises(ValueError):
            cwp.enable_testable(SCHEME.format(unit="a", ui="b"), "nope")


class RealRepositoryTests(unittest.TestCase):
    """The checked-in workflows satisfy every property (the CI gate itself)."""

    def test_real_workflows_pass(self):
        self.assertEqual(cwp.check_repo(REPO), [])


if __name__ == "__main__":
    unittest.main()
