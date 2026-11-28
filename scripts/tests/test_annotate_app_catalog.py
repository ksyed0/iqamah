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


WATCH_SWIFT = '''
let n = L10n.string("watch.location.notSet", language: lang, bundle: .main,
                    comment: "Watch: no location.")
'''


class ExtensionCatalogTests(unittest.TestCase):
    """9d: each catalog only receives the `.main` keys of the sources its targets compile."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = pathlib.Path(self.tmp.name)
        for sub, src in (("iqamah", SWIFT), ("IqamahWatch", WATCH_SWIFT)):
            (self.root / sub).mkdir()
            (self.root / sub / "Code.swift").write_text(src)
            (self.root / sub / "Localizable.xcstrings").write_text(json.dumps(
                {"sourceLanguage": "en", "version": "1.0", "strings": {}}))
        # A catalog for an extension that has no sources here: must stay valid and empty.
        (self.root / "IqamahWidget").mkdir()
        (self.root / "IqamahWidget" / "Localizable.xcstrings").write_text(json.dumps(
            {"sourceLanguage": "en", "version": "1.0", "strings": {}}))

    def tearDown(self):
        self.tmp.cleanup()

    def run_main(self, *args):
        with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
            return annotate_app_catalog.main([str(self.root), *args])

    def strings(self, sub):
        return json.loads((self.root / sub / "Localizable.xcstrings").read_text())["strings"]

    def test_keys_go_to_their_own_catalog(self):
        self.assertEqual(self.run_main(), 0)
        self.assertEqual(set(self.strings("iqamah")), {"menu.quit"})
        watch = self.strings("IqamahWatch")
        self.assertEqual(set(watch), {"watch.location.notSet"})
        self.assertEqual(watch["watch.location.notSet"]["comment"], "Watch: no location.")
        self.assertEqual(watch["watch.location.notSet"]["localizations"]["en"]["stringUnit"]["value"], "Not set")
        self.assertEqual(self.strings("IqamahWidget"), {})

    def test_catalog_option_limits_the_run(self):
        self.assertEqual(self.run_main("--catalog", "IqamahWatch/Localizable.xcstrings"), 0)
        self.assertEqual(self.strings("iqamah"), {})
        self.assertIn("watch.location.notSet", self.strings("IqamahWatch"))
        self.assertEqual(self.run_main("--catalog", "nope/Localizable.xcstrings"), 2)

    def test_per_catalog_comment_override(self):
        cat = self.root / "IqamahWatch" / "Localizable.xcstrings"
        cat.write_text(json.dumps({"sourceLanguage": "en", "version": "1.0",
                                   "strings": {"Location": {}, "IQAMAH": {}}}))
        (self.root / "iqamah" / "Localizable.xcstrings").write_text(json.dumps(
            {"sourceLanguage": "en", "version": "1.0", "strings": {"Location": {}}}))
        self.run_main()
        watch = self.strings("IqamahWatch")
        self.assertTrue(watch["Location"]["comment"].startswith("Watch Settings tab"))
        self.assertIs(watch["IQAMAH"].get("shouldTranslate"), False)
        app_comment = self.strings("iqamah")["Location"]["comment"]
        self.assertEqual(app_comment, annotate_app_catalog.COMMENTS["Location"])
        first = cat.read_text()
        self.run_main()
        self.assertEqual(cat.read_text(), first, "second run must be byte-identical")


class ManualEnglishTests(unittest.TestCase):
    """Task 14 cleanup: translators can only reorder arguments if the source is positional."""

    SPEC = __import__("re").compile(r"%(?:(\d+)\$)?[-+ #0]*\d*(?:\.\d+)?(?:hh|h|ll|l|q|z|t|j|L)?[@dDiuUxXoOfFeEgGcCsSpaA%]")

    def test_multi_placeholder_values_are_positional(self):
        for key, value in annotate_app_catalog.MANUAL_EN.items():
            if isinstance(value, dict):  # full en localization (plural substitution)
                value = value["stringUnit"]["value"]
            specs = [m for m in self.SPEC.finditer(value) if not m.group(0).endswith("%")]
            if len(specs) < 2:
                continue
            with self.subTest(key=key):
                self.assertTrue(all(m.group(1) for m in specs), f"{key}: {value!r} must use %1$… %2$…")

    def test_cleaned_up_keys(self):
        self.assertEqual(annotate_app_catalog.MANUAL_EN["watch.qibla.face"], "Face %1$.0f° %2$@")
        self.assertEqual(annotate_app_catalog.MANUAL_EN["complication.countdown.hoursMinutes"], "%1$lldh %2$lldm")
        # Single placeholder: stays non-positional, matching its call-site comment.
        self.assertEqual(annotate_app_catalog.MANUAL_EN["watch.qibla.distance"], "Makkah · %.0f km")


class ManualPluralTests(unittest.TestCase):
    """Fix round 1: a MANUAL_EN value may be a full en localization (plural substitution)."""

    def test_dict_value_replaces_en_and_keeps_translations(self):
        loc = annotate_app_catalog.MANUAL_EN["moon.phase.a11y"]
        self.assertIsInstance(loc, dict)
        catalog = {"strings": {"moon.phase.a11y": {"localizations": {
            "en": {"stringUnit": {"state": "translated", "value": "%1$@, %2$lld days old"}},
            "ar": {"stringUnit": {"state": "needs_review", "value": "س"}}}}}}
        annotate_app_catalog.annotate(catalog, {"moon.phase.a11y": "Moon a11y."})
        locs = catalog["strings"]["moon.phase.a11y"]["localizations"]
        self.assertEqual(locs["en"], loc)
        self.assertEqual(locs["ar"]["stringUnit"]["value"], "س")
        first = annotate_app_catalog.dump(catalog)
        annotate_app_catalog.annotate(catalog, {"moon.phase.a11y": "Moon a11y."})
        self.assertEqual(annotate_app_catalog.dump(catalog), first)

    def test_moon_english_output_unchanged(self):
        loc = annotate_app_catalog.MANUAL_EN["moon.phase.a11y"]
        self.assertEqual(loc["stringUnit"]["value"], "%1$@, %2$#@days@")
        forms = loc["substitutions"]["days"]["variations"]["plural"]
        self.assertEqual({k: v["stringUnit"]["value"] for k, v in forms.items()},
                         {"one": "%arg days old", "other": "%arg days old"})


if __name__ == "__main__":
    unittest.main()
