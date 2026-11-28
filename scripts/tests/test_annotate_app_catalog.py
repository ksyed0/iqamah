"""Tests for scripts/i18n/annotate_app_catalog.py. Run: python3 -m unittest discover scripts/tests"""
import contextlib
import importlib.util
import io
import json
import pathlib
import tempfile
import unittest

SCRIPT = pathlib.Path(__file__).resolve().parents[1] / "i18n" / "annotate_app_catalog.py"
spec = importlib.util.spec_from_file_location("annotate_app_catalog", SCRIPT)
annotate_app_catalog = importlib.util.module_from_spec(spec)
spec.loader.exec_module(annotate_app_catalog)

SWIFT = '''
let a = L10n.string("menu.quit", language: lang, bundle: .main,
                    comment: "Menu: quits the app.")
let b = L10n.string("prayer.fajr", language: lang, bundle: L10n.coreBundle, comment: "Core key, ignored.")
'''


class AnnotateAppCatalogTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = pathlib.Path(self.tmp.name)
        (self.root / "iqamah").mkdir()
        (self.root / "iqamah" / "Menu.swift").write_text(SWIFT)
        self.catalog = self.root / "iqamah" / "Localizable.xcstrings"
        self.catalog.write_text(json.dumps({
            "sourceLanguage": "en",
            "version": "1.0",
            "strings": {
                "menu.quit": {
                    "extractionState": "manual",
                    "comment": "old comment",
                    "localizations": {
                        "en": {"stringUnit": {"state": "translated", "value": "Quit Iqamah"}},
                        "fr": {"stringUnit": {"state": "needs_review", "value": "Quitter Iqamah"}},
                    },
                },
                "Settings": {
                    "localizations": {
                        "fr": {"stringUnit": {"state": "translated", "value": "Réglages"}},
                    },
                },
            },
        }))

    def tearDown(self):
        self.tmp.cleanup()

    def run_main(self):
        with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
            return annotate_app_catalog.main([str(self.root)])

    def test_preserves_translations_and_is_idempotent(self):
        self.assertEqual(self.run_main(), 0)
        first = self.catalog.read_text()
        strings = json.loads(first)["strings"]

        quit_locs = strings["menu.quit"]["localizations"]
        self.assertEqual(quit_locs["fr"], {"stringUnit": {"state": "needs_review", "value": "Quitter Iqamah"}})
        self.assertEqual(quit_locs["en"]["stringUnit"]["value"], "Quit Iqamah")
        self.assertEqual(strings["menu.quit"]["comment"], "Menu: quits the app.")
        self.assertNotIn("prayer.fajr", strings)

        settings_locs = strings["Settings"]["localizations"]
        self.assertEqual(settings_locs["fr"]["stringUnit"]["value"], "Réglages")
        self.assertEqual(settings_locs["en"]["stringUnit"]["value"], "Settings")
        self.assertTrue(strings["Settings"]["comment"])

        self.assertEqual(self.run_main(), 0)
        self.assertEqual(self.catalog.read_text(), first, "second run must be byte-identical")


if __name__ == "__main__":
    unittest.main()
