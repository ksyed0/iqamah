"""Tests for scripts/check_catalogs.py (Task 14, spec §6.4 gates).

Run: python3 -m unittest discover scripts/tests
Each test builds small fixture catalogs and data files in a temp dir; the real catalogs are
gated by CatalogGateTests.swift and the CI step.
"""
import contextlib
import importlib.util
import io
import json
import pathlib
import re
import tempfile
import unittest

SCRIPTS = pathlib.Path(__file__).resolve().parents[1]
REPO = SCRIPTS.parent
spec = importlib.util.spec_from_file_location("check_catalogs", SCRIPTS / "check_catalogs.py")
check_catalogs = importlib.util.module_from_spec(spec)
spec.loader.exec_module(check_catalogs)

GLOSSARY = {
    "version": 1,
    "terms": [
        {"id": "fajr", "en": "Fajr", "kind": "prayer", "usage": "",
         "translations": {"ar": {"term": "الفجر", "alt": ["فجر"], "note": "", "status": "draft"}}},
        {"id": "qibla", "en": "Qibla", "en_alt": ["Qiblah"], "kind": "islamic-term", "usage": "",
         "translations": {"ar": {"term": "القبلة", "alt": ["قبلة"], "note": "", "status": "draft"}}},
        {"id": "asr-standard", "en": "Standard", "kind": "app-term", "usage": "",
         "scope_keys": ["asr.standard"],
         "translations": {"ar": {"term": "الجمهور", "alt": [], "note": "", "status": "draft"}}},
        # No French entry: the gate must not require anything for fr yet.
    ],
}
PLURALS = {"languages": {"en": ["one", "other"], "ar": ["zero", "one", "two", "few", "many", "other"],
                         "fr": ["one", "many", "other"], "zh": ["other"], "ru": ["one", "few", "many", "other"],
                         "tr": ["one", "other"], "de": ["one", "other"]},
           "plain_ok": ["tr", "zh"]}
EXEMPT = {"App/Localizable.xcstrings::percent": "percentage, count-neutral",
          "App/Localizable.xcstrings::step": "position (Step 1 of 3)"}
ALLOW = {
    "values": [{"value": "ISNA", "scope": "all", "reason": "acronym"},
               {"value": "Hanafi", "scope": "latin", "reason": "school"}],
    "keys": [{"key": "compass.N", "scope": "latin", "reason": "abbr"}],
}
AR_PLURAL = {"zero": "لا دقائق", "one": "دقيقة واحدة", "two": "دقيقتان",
             "few": "%lld دقائق", "many": "%lld دقيقة", "other": "%lld دقيقة"}


def unit(value, state="translated"):
    return {"stringUnit": {"state": state, "value": value}}


def plural(forms, state="translated"):
    return {"variations": {"plural": {k: unit(v, state) for k, v in forms.items()}}}


def entry(en, comment="Context.", **langs):
    locs = {"en": en if isinstance(en, dict) else unit(en)}
    for lang, loc in langs.items():
        locs[lang.replace("_", "-")] = loc if isinstance(loc, dict) else unit(loc)
    return {"comment": comment, "localizations": locs}


class CatalogFixture(unittest.TestCase):
    EXEMPT = {}  # docs/i18n/plural-exempt.json for this fixture

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = pathlib.Path(self.tmp.name)
        docs = self.root / "docs" / "i18n"
        docs.mkdir(parents=True)
        (docs / "glossary.json").write_text(json.dumps(GLOSSARY, ensure_ascii=False))
        (docs / "cldr-plurals.json").write_text(json.dumps(PLURALS))
        (docs / "untranslatable.json").write_text(json.dumps(ALLOW))
        (docs / "plural-exempt.json").write_text(json.dumps(self.EXEMPT))

    def tearDown(self):
        self.tmp.cleanup()

    def exempt(self, *keys):
        (self.root / "docs" / "i18n" / "plural-exempt.json").write_text(
            json.dumps({k: EXEMPT[k] for k in keys}))

    def catalog(self, name, strings):
        path = self.root / name / "Localizable.xcstrings"
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps({"sourceLanguage": "en", "version": "1.0", "strings": strings},
                                   ensure_ascii=False))
        return f"{name}/Localizable.xcstrings"

    def run_check(self, catalogs, langs=()):
        args = ["--root", str(self.root)]
        for c in catalogs:
            args += ["--catalog", c]
        if langs:
            args += ["--lang", *langs]
        out, err = io.StringIO(), io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            code = check_catalogs.main(args)
        lines = [l for l in out.getvalue().splitlines() if l.strip()]
        failures = set()
        for line in lines:
            parts = line.split(" :: ")
            self.assertGreaterEqual(len(parts), 3, f"bad output line: {line!r}")
            failures.add(tuple(parts[:3]))
        return code, failures, lines

    def assertGate(self, catalogs, langs, key, gate):
        code, failures, lines = self.run_check(catalogs, langs)
        self.assertNotEqual(code, 0, "expected a failing exit code")
        self.assertIn((catalogs[0], key, gate), failures, "\n".join(lines))
        return failures


class ValidFixtureTests(CatalogFixture):
    def valid_strings(self):
        return {
            "settings.title": entry("Settings", ar="الإعدادات"),
            "prayer.fajr": entry("Fajr", ar="الفجر"),
            "fajr.at": entry("%1$@ at %2$@", ar="%2$@ في %1$@"),
            "fajr.clitic": entry("Time for Fajr", ar=unit("حان وقت صلاة الفجر", "needs_review")),
            "qibla.title": entry("Qiblah direction", ar="اتجاه القِبلة"),
            "minutes": entry(plural({"one": "%lld minute", "other": "%lld minutes"}), ar=plural(AR_PLURAL)),
            "method.isna": entry("ISNA", ar="ISNA"),
            "only.placeholder": entry("%@", ar="%@"),
            "percent": entry("%lld%% done", ar="تم %lld%%"),
            "brand": {"comment": "Brand.", "shouldTranslate": False, "localizations": {"en": unit("Iqamah")}},
            "Standard": entry("Standard", ar="قياسي"),  # outside asr-standard scope_keys
            "asr.standard": entry("Standard", ar="الجمهور"),
        }

    def test_valid_catalog_passes_with_exit_0(self):
        cat = self.catalog("App", self.valid_strings())
        self.exempt("App/Localizable.xcstrings::percent")
        code, failures, lines = self.run_check([cat], ["ar"])
        self.assertEqual((code, lines), (0, []))

    def test_valid_catalog_passes_source_only_mode(self):
        cat = self.catalog("App", self.valid_strings())
        self.exempt("App/Localizable.xcstrings::percent")
        code, _, lines = self.run_check([cat])
        self.assertEqual((code, lines), (0, []))

    def test_language_without_glossary_entry_is_not_required(self):
        # fr has no glossary translations yet, so "Fajr" is not required in the fr value.
        cat = self.catalog("App", {"prayer.fajr": entry("Time for Fajr", fr="Prière de l'aube")})
        code, _, lines = self.run_check([cat], ["fr"])
        self.assertEqual((code, lines), (0, []))

    def test_should_translate_false_entries_are_skipped(self):
        cat = self.catalog("App", {
            "brand": {"comment": "Brand.", "shouldTranslate": False, "localizations": {"en": unit("Iqamah")}},
            "dash": {"comment": "Glyph.", "shouldTranslate": False,
                     "localizations": {"en": unit("—"), "ar": unit("", "new")}},
        })
        code, _, lines = self.run_check([cat], ["ar"])
        self.assertEqual((code, lines), (0, []))

    def test_allowlisted_english_passes(self):
        cat = self.catalog("App", {
            "method.isna": entry("ISNA", ar="ISNA", fr="ISNA"),
            "asr.hanafi": entry("Hanafi", ar="الحنفي", fr="Hanafi"),
            "compass.N": entry("N", ar="ش", fr="N"),
        })
        code, _, lines = self.run_check([cat], ["ar", "fr"])
        self.assertEqual((code, lines), (0, []))

    def test_latin_scope_does_not_cover_arabic(self):
        cat = self.catalog("App", {"asr.hanafi": entry("Hanafi", ar="Hanafi")})
        failures = self.assertGate([cat], ["ar"], "asr.hanafi", "wrong-script")
        self.assertIn((cat, "asr.hanafi", "untranslated-english"), failures)


class GateFixtureTests(CatalogFixture):
    def test_missing_key(self):
        cat = self.catalog("App", {"settings.title": entry("Settings")})
        self.assertGate([cat], ["ar"], "settings.title", "missing-key")

    def test_positional_placeholder_mismatch(self):
        cat = self.catalog("App", {"at": entry("%1$@ at %2$@", ar="%@ في %1$@")})
        self.assertGate([cat], ["ar"], "at", "placeholder-mismatch")

    def test_placeholder_type_and_count_mismatch(self):
        cat = self.catalog("App", {
            "mins": entry("%lld min", ar="%@ دقيقة"),
            "two": entry("%1$@ at %2$@", ar="%1$@ في"),
        })
        _, failures, _ = self.run_check([cat], ["ar"])
        self.assertIn((cat, "mins", "placeholder-mismatch"), failures)
        self.assertIn((cat, "two", "placeholder-mismatch"), failures)

    def test_arabic_plural_with_two_of_six_forms(self):
        cat = self.catalog("App", {"minutes": entry(
            plural({"one": "%lld minute", "other": "%lld minutes"}),
            ar=plural({"one": "دقيقة واحدة", "other": "%lld دقيقة"}))})
        self.assertGate([cat], ["ar"], "minutes", "plural-categories")

    def test_plain_arabic_for_english_plural_fails(self):
        cat = self.catalog("App", {"minutes": entry(
            plural({"one": "%lld minute", "other": "%lld minutes"}), ar="%lld دقيقة")})
        self.assertGate([cat], ["ar"], "minutes", "plural-categories")

    def test_plain_value_for_english_plural_is_fine_with_other_only_language(self):
        cat = self.catalog("App", {"minutes": entry(
            plural({"one": "%lld minute", "other": "%lld minutes"}), zh_Hans="%lld 分钟")})
        code, _, lines = self.run_check([cat], ["zh-Hans"])
        self.assertEqual((code, lines), (0, []))

    def test_plural_inside_substitution(self):
        def sub(forms):
            return {"stringUnit": {"state": "translated", "value": "%#@mins@"},
                    "substitutions": {"mins": {"argNum": 1, "formatSpecifier": "lld",
                                               "variations": {"plural": {k: unit(v) for k, v in forms.items()}}}}}
        en = sub({"one": "%arg minute", "other": "%arg minutes"})
        ok = self.catalog("Ok", {"m": entry(en, ar=sub({k: v.replace("%lld", "%arg") for k, v in AR_PLURAL.items()}))})
        self.assertEqual(self.run_check([ok], ["ar"])[2], [])
        bad = self.catalog("Bad", {"m": entry(en, ar=sub({"one": "دقيقة", "other": "%arg دقيقة"}))})
        self.assertGate([bad], ["ar"], "m", "plural-categories")

    def test_arabic_value_entirely_latin_is_wrong_script(self):
        cat = self.catalog("App", {"settings.title": entry("Settings", ar="Preferences")})
        self.assertGate([cat], ["ar"], "settings.title", "wrong-script")

    def test_arabic_value_equal_to_english(self):
        cat = self.catalog("App", {"settings.title": entry("Settings", ar="Settings")})
        self.assertGate([cat], ["ar"], "settings.title", "untranslated-english")

    def test_latin_language_value_equal_to_english(self):
        cat = self.catalog("App", {"settings.title": entry("Display", fr="Display")})
        self.assertGate([cat], ["fr"], "settings.title", "untranslated-english")

    def test_glossary_term_absent(self):
        cat = self.catalog("App", {"fajr.at": entry("Fajr at %@", ar="الصلاة عند %@")})
        self.assertGate([cat], ["ar"], "fajr.at", "glossary-term")

    def test_glossary_term_alt_english_form_and_scope_keys(self):
        cat = self.catalog("App", {
            "qiblah": entry("Show Qiblah direction", ar="إظهار الاتجاه"),
            "asr.standard": entry("Standard", ar="قياسي"),
        })
        _, failures, _ = self.run_check([cat], ["ar"])
        self.assertIn((cat, "qiblah", "glossary-term"), failures)
        self.assertIn((cat, "asr.standard", "glossary-term"), failures)

    def test_empty_value(self):
        cat = self.catalog("App", {"settings.title": entry("Settings", ar="  ")})
        self.assertGate([cat], ["ar"], "settings.title", "empty-value")

    def test_mirror_drift_between_two_catalogs(self):
        a = self.catalog("App", {"prayer.fajr": entry("Fajr", ar="الفجر")})
        b = self.catalog("Ext", {"prayer.fajr": entry("Fajr", ar="فجر")})
        self.assertGate([a, b], ["ar"], "prayer.fajr", "mirror-drift")

    def test_mirror_drift_of_english_in_source_mode(self):
        a = self.catalog("App", {"compass.N": entry("N")})
        b = self.catalog("Ext", {"compass.N": entry("North")})
        code, failures, _ = self.run_check([a, b])
        self.assertNotEqual(code, 0)
        self.assertTrue({(a, "compass.N", "mirror-drift"), (b, "compass.N", "mirror-drift")} & failures)

    def test_state_new_on_translated_entry(self):
        cat = self.catalog("App", {"settings.title": entry("Settings", ar=unit("الإعدادات", "new"))})
        self.assertGate([cat], ["ar"], "settings.title", "state")

    def test_english_state_new_is_accepted(self):
        cat = self.catalog("App", {"%@ at %@": entry(unit("%1$@ at %2$@", "new"), ar="%2$@ في %1$@")})
        self.assertEqual(self.run_check([cat], ["ar"])[2], [])


class PluralNeededTests(CatalogFixture):
    """Fix round 1: count strings must get plural variations in languages with > 2 categories."""

    def test_plain_arabic_for_integer_specifier_fails(self):
        cat = self.catalog("App", {"lead": entry("Lead time: %lld minutes", ar="مدة التنبيه: %lld دقيقة")})
        self.assertGate([cat], ["ar"], "lead", "plural-needed")

    def test_positional_integer_specifier_counts(self):
        cat = self.catalog("App", {"adj": entry("%1$@ adjustment: %2$lld minutes", ar="تعديل %1$@: %2$lld دقيقة")})
        self.assertGate([cat], ["ar"], "adj", "plural-needed")

    def test_exempted_key_passes(self):
        cat = self.catalog("App", {"step": entry("Step %1$lld of %2$lld", ar="الخطوة %1$lld من %2$lld")})
        self.exempt("App/Localizable.xcstrings::step")
        code, _, lines = self.run_check([cat], ["ar"])
        self.assertEqual((code, lines), (0, []))

    def test_language_with_only_one_other_is_not_subject(self):
        cat = self.catalog("App", {"lead": entry("Lead time: %lld minutes", tr="Hatırlatma: %lld dakika")})
        code, _, lines = self.run_check([cat], ["tr"])
        self.assertEqual((code, lines), (0, []))

    def test_arabic_with_plural_variations_passes(self):
        cat = self.catalog("App", {"lead": entry("Lead time: %lld minutes", ar=plural(AR_PLURAL))})
        code, _, lines = self.run_check([cat], ["ar"])
        self.assertEqual((code, lines), (0, []))

    def test_string_specifier_only_is_not_subject(self):
        cat = self.catalog("App", {"at": entry("Fajr at %@", ar="الفجر عند %@")})
        self.assertEqual(self.run_check([cat], ["ar"])[2], [])

    def test_stale_exemption_is_reported_in_source_mode(self):
        cat = self.catalog("App", {"step": entry("Step one")})  # no integer specifier any more
        self.exempt("App/Localizable.xcstrings::step")
        self.assertGate([cat], [], "step", "plural-exempt-stale")


class PlainOkTests(CatalogFixture):
    """Fix round 1: plain strings for English plurals are fine only in plain_ok languages."""

    def en_plural_entry(self, **langs):
        return entry(plural({"one": "%lld minute", "other": "%lld minutes"}), **langs)

    def test_plain_ok_language_passes(self):
        cat = self.catalog("App", {"m": self.en_plural_entry(tr="%lld dakika")})
        code, _, lines = self.run_check([cat], ["tr"])
        self.assertEqual((code, lines), (0, []))

    def test_one_other_language_not_in_plain_ok_fails(self):
        cat = self.catalog("App", {"m": self.en_plural_entry(de="%lld Minuten")})
        self.assertGate([cat], ["de"], "m", "plural-categories")

    def test_russian_plain_fails(self):
        cat = self.catalog("App", {"m": self.en_plural_entry(ru="%lld минут")})
        self.assertGate([cat], ["ru"], "m", "plural-categories")


class SourceGateTests(CatalogFixture):
    def test_missing_comment(self):
        cat = self.catalog("App", {"settings.title": entry("Settings", comment="")})
        self.assertGate([cat], [], "settings.title", "source-comment")

    def test_multi_placeholder_source_must_be_positional(self):
        cat = self.catalog("App", {"face": entry("Face %.0f° %@")})
        self.assertGate([cat], [], "face", "source-placeholder")

    def test_mixed_positional_source(self):
        cat = self.catalog("App", {"x": entry("%1$@ and %@")})
        self.assertGate([cat], [], "x", "source-placeholder")

    def test_missing_english_value(self):
        cat = self.catalog("App", {"x": {"comment": "c", "localizations": {}}})
        self.assertGate([cat], [], "x", "source-empty")


class CliTests(CatalogFixture):
    def test_unknown_language_is_a_usage_error(self):
        cat = self.catalog("App", {"a": entry("A")})
        code, _, _ = self.run_check([cat], ["xx"])
        self.assertEqual(code, 2)

    def test_output_line_format(self):
        cat = self.catalog("App", {"settings.title": entry("Settings")})
        _, _, lines = self.run_check([cat], ["ar"])
        self.assertTrue(lines)
        for line in lines:
            self.assertRegex(line, r"^App/Localizable\.xcstrings :: settings\.title :: [a-z-]+( :: .*)?$")

    def test_base_language_fallback_for_plurals(self):
        self.assertEqual(check_catalogs.required_plurals("zh-Hans", PLURALS["languages"]), ["other"])
        self.assertEqual(check_catalogs.required_plurals("ar", PLURALS["languages"]), list(AR_PLURAL))


class RealGlossaryRegressionTests(unittest.TestCase):
    """Fix round 1 probes against the checked-in glossary: loose alts must no longer pass."""

    @classmethod
    def setUpClass(cls):
        cls.terms = json.loads((REPO / "docs/i18n/glossary.json").read_text())["terms"]

    def failures(self, key, en, ar):
        return check_catalogs.glossary_failures(key, en, ar, "ar", self.terms)

    def test_breakfast_is_not_iftar(self):
        self.assertTrue(self.failures("x", "Iftar at", "فطور عند"))
        self.assertEqual(self.failures("x", "Iftar at", "الإفطار عند"), [])

    def test_hijri_year_is_not_sunnah(self):
        self.assertTrue(self.failures("x", "Sunnah Times", "أوقات السنة الهجرية"))
        self.assertEqual(self.failures("x", "Sunnah Times", "أوقات السنن"), [])

    def test_bare_seeing_is_not_moon_sighting(self):
        self.assertTrue(self.failures("menu.moonSighting", "Moon Sighting…", "رؤية…"))
        self.assertEqual(self.failures("menu.moonSighting", "Moon Sighting…", "رؤية الهلال…"), [])

    def test_qiyasi_is_not_standard(self):
        self.assertTrue(self.failures("asr.method.standard", "Standard", "قياسي"))
        self.assertEqual(self.failures("asr.method.standard", "Standard", "الجمهور"), [])

    def test_alif_maqsura_and_ta_marbuta_fold(self):
        self.assertEqual(self.failures("prayer.duha", "Duha", "الضحي"), [])
        self.assertEqual(self.failures("x", "Qibla", "القبله"), [])


class PlaceholderParserTests(unittest.TestCase):
    def test_tokens(self):
        p = check_catalogs.placeholders
        self.assertEqual(p("%@ at %@"), {1: "@", 2: "@"})
        self.assertEqual(p("%2$@ at %1$@"), {1: "@", 2: "@"})
        self.assertEqual(p("Face %1$.0f° %2$@"), {1: ".0f", 2: "@"})
        self.assertEqual(p("%lld%%"), {1: "lld"})
        self.assertEqual(p("%#@mins@ left"), {1: "#@mins@"})
        self.assertEqual(p("100%% sure"), {})


SPEC_LANGS = ["ar", "ur", "id", "tr", "fr", "bn", "fa", "ms", "hi", "ru", "de", "es", "pt-BR", "zh-Hans",
              "sw", "ha", "uz", "az", "kk", "ps", "so", "ta", "it", "nl", "ja", "ko", "zh-Hant", "sq", "bs", "ml"]


class RealDataFileTests(unittest.TestCase):
    """The checked-in data files are well-formed and cover every spec §4 language."""

    def test_plural_table_covers_every_spec_language(self):
        table = json.loads((REPO / "docs/i18n/cldr-plurals.json").read_text())["languages"]
        allowed = {"zero", "one", "two", "few", "many", "other"}
        for lang in SPEC_LANGS:
            with self.subTest(lang=lang):
                cats = check_catalogs.required_plurals(lang, table)
                self.assertTrue(cats and "other" in cats and set(cats) <= allowed)
        self.assertEqual(check_catalogs.required_plurals("ar", table), ["zero", "one", "two", "few", "many", "other"])

    def test_every_spec_language_has_a_script_rule(self):
        for lang in SPEC_LANGS:
            with self.subTest(lang=lang):
                self.assertIn(check_catalogs.base_language(lang), check_catalogs.SCRIPTS_BY_LANGUAGE)

    def test_glossary_schema(self):
        glossary = json.loads((REPO / "docs/i18n/glossary.json").read_text())
        self.assertEqual(check_catalogs.validate_glossary(glossary), [])
        ids = [t["id"] for t in glossary["terms"]]
        self.assertEqual(len(ids), len(set(ids)))
        languages = json.loads((REPO / "docs/i18n/languages.json").read_text())["languages"]
        for t in glossary["terms"]:
            # Task 14 shipped the pilot language only; each wave adds its language (docs/i18n/languages.json).
            self.assertIn("ar", t["translations"])
            self.assertTrue(set(t["translations"]) <= set(languages), set(t["translations"]) - set(languages))
            self.assertEqual(t["translations"]["ar"]["status"], "draft")
            for tr in t["translations"].values():
                self.assertIn(tr["status"], check_catalogs.GLOSSARY_STATUSES)

    def test_validate_glossary_reports_problems(self):
        bad = {"terms": [{"id": "x", "en": "X", "kind": "nope", "usage": "", "translations": {"ar": {"alt": []}}}]}
        self.assertTrue(check_catalogs.validate_glossary(bad))

    def test_plain_ok_languages_have_at_most_one_and_other(self):
        data = json.loads((REPO / "docs/i18n/cldr-plurals.json").read_text())
        for lang in data["plain_ok"]:
            with self.subTest(lang=lang):
                self.assertIn(lang, SPEC_LANGS)
                self.assertTrue(set(check_catalogs.required_plurals(lang, data["languages"])) <= {"one", "other"})
        for lang in ("ar", "ru", "bs", "fr", "es", "it", "pt-BR", "de", "nl"):
            self.assertNotIn(lang, data["plain_ok"])

    def test_plural_exempt_entries_have_reasons(self):
        exempt = json.loads((REPO / "docs/i18n/plural-exempt.json").read_text())
        self.assertTrue(exempt)
        for key, reason in exempt.items():
            if key.startswith("_"):
                continue
            self.assertIn("::", key)
            self.assertTrue(reason.strip())

    def test_allowlist_schema(self):
        allow = json.loads((REPO / "docs/i18n/untranslatable.json").read_text())
        for item in allow["values"] + allow["keys"]:
            self.assertIn("reason", item)
            self.assertTrue(item["scope"] in ("all", "latin") or isinstance(item["scope"], list))


if __name__ == "__main__":
    unittest.main()
