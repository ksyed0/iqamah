"""Tests for scripts/gen_needs_review.py (Task 14). Run: python3 -m unittest discover scripts/tests"""
import contextlib
import importlib.util
import io
import json
import pathlib
import tempfile
import unittest

SCRIPTS = pathlib.Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("gen_needs_review", SCRIPTS / "gen_needs_review.py")
gen_needs_review = importlib.util.module_from_spec(spec)
spec.loader.exec_module(gen_needs_review)


def unit(value, state):
    return {"stringUnit": {"state": state, "value": value}}


class GenNeedsReviewTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = pathlib.Path(self.tmp.name)
        self.write("App", {
            "z.last": {"comment": "Last.", "localizations": {"en": unit("Zed", "translated"),
                                                               "ar": unit("زد", "needs_review")}},
            "a.first": {"comment": "Pipe | and\nnewline.", "localizations": {
                "en": unit("Location needed\nfor Qibla", "translated"),
                "ar": unit("يلزم الموقع\nلتحديد القبلة", "needs_review")}},
            "done": {"comment": "Reviewed.", "localizations": {"en": unit("Done", "translated"),
                                                                "ar": unit("تم", "translated")}},
            "fr.only": {"comment": "Other language.", "localizations": {"en": unit("Hi", "translated"),
                                                                         "fr": unit("Salut", "needs_review")}},
            "mins": {"comment": "Minutes.", "localizations": {
                "en": {"variations": {"plural": {"one": unit("%lld minute", "translated"),
                                                 "other": unit("%lld minutes", "translated")}}},
                "ar": {"variations": {"plural": {"one": unit("دقيقة", "needs_review"),
                                                 "other": unit("%lld دقيقة", "translated")}}}}},
        })
        self.write("Ext", {"b.ext": {"comment": "Ext.", "localizations": {"en": unit("Bee", "translated"),
                                                                           "ar": unit("نحلة", "needs_review")}}})
        self.out = self.root / "docs" / "i18n" / "NEEDS_REVIEW.ar.md"

    def tearDown(self):
        self.tmp.cleanup()

    def write(self, name, strings):
        path = self.root / name / "Localizable.xcstrings"
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps({"sourceLanguage": "en", "version": "1.0", "strings": strings}, ensure_ascii=False))

    def run_gen(self, *extra):
        args = ["--root", str(self.root), "--lang", "ar",
                "--catalog", "Ext/Localizable.xcstrings", "--catalog", "App/Localizable.xcstrings", *extra]
        with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
            return gen_needs_review.main(args)

    def rows(self):
        return [l for l in self.out.read_text().splitlines() if l.startswith("| ") and "/Localizable" in l]

    def test_only_needs_review_entries_sorted(self):
        self.assertEqual(self.run_gen(), 0)
        rows = self.rows()
        keys = [r.split(" | ")[1] for r in rows]
        self.assertEqual(keys, ["`a.first`", "`mins` [plural.one]", "`z.last`", "`b.ext`"])
        text = self.out.read_text()
        self.assertNotIn("تم", text)
        self.assertNotIn("Salut", text)

    def test_header_marks_file_generated(self):
        self.run_gen()
        head = self.out.read_text().splitlines()[0]
        self.assertIn("GENERATED", head)
        self.assertIn("gen_needs_review.py", head)

    def test_cells_are_escaped(self):
        self.run_gen()
        row = self.rows()[0]
        self.assertIn("Location needed<br>for Qibla", row)
        self.assertIn("Pipe \\| and<br>newline.", row)
        self.assertEqual(row.count(" | "), 4, row)

    def test_deterministic(self):
        self.run_gen()
        first = self.out.read_bytes()
        self.run_gen()
        self.assertEqual(self.out.read_bytes(), first)

    def test_empty_writes_none_line(self):
        self.write("App", {})
        self.write("Ext", {})
        self.assertEqual(self.run_gen(), 0)
        text = self.out.read_text()
        self.assertIn("GENERATED", text)
        self.assertIn("No strings need review", text)


if __name__ == "__main__":
    unittest.main()
