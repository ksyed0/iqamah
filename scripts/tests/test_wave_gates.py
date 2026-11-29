"""Wave tooling gates for all 30 languages (Task A): registry consistency, CLDR plural mutation tests,
per-language cognates and glossary support in scripts/check_catalogs.py.

Run: python3 -m unittest discover scripts/tests
"""
import copy
import json
import pathlib
import unittest

from test_check_catalogs import GLOSSARY, REPO, CatalogFixture, check_catalogs, entry, plural, unit  # noqa: F401

DOCS = REPO / "docs" / "i18n"
LANGS = json.loads((DOCS / "languages.json").read_text(encoding="utf-8"))["languages"]
PLURALS = json.loads((DOCS / "cldr-plurals.json").read_text(encoding="utf-8"))
WAVES = {
    1: "ur id tr fr bn fa ms".split(),
    2: "hi ru de es pt-BR zh-Hans sw ha".split(),
    3: "uz ps so az kk ta it nl".split(),
    4: "ja ko zh-Hant sq bs ml".split(),
}
TARGETS = [c for wave in WAVES.values() for c in wave]


class LanguageRegistryTests(unittest.TestCase):
    def test_registry_covers_ar_and_all_29_wave_languages(self):
        self.assertEqual(len(TARGETS), 29)
        self.assertEqual(sorted(LANGS), sorted(["ar", *TARGETS]))
        for wave, codes in WAVES.items():
            for code in codes:
                self.assertEqual(LANGS[code]["wave"], wave, code)
        self.assertEqual(LANGS["ar"]["wave"], 0)

    def test_every_entry_has_the_required_fields(self):
        for code, info in LANGS.items():
            for field in ("english", "autonym", "script", "rtl", "wave", "hold", "plural_categories", "plain_ok"):
                self.assertIn(field, info, f"{code}: {field}")
            self.assertTrue(info["english"] and info["autonym"], code)
            self.assertIsInstance(info["rtl"], bool)
            self.assertIsInstance(info["hold"], bool)

    def test_rtl_is_exactly_ar_ur_fa_ps(self):
        self.assertEqual({c for c, i in LANGS.items() if i["rtl"]}, {"ar", "ur", "fa", "ps"})

    def test_hold_flags_are_the_low_resource_languages(self):
        self.assertEqual({c for c, i in LANGS.items() if i["hold"]}, {"ps", "so", "ha", "uz", "kk", "az", "sq", "bs", "ml"})

    def test_plural_categories_and_plain_ok_agree_with_cldr_plurals_json(self):
        for code, info in LANGS.items():
            self.assertEqual(info["plural_categories"], check_catalogs.required_plurals(code, PLURALS["languages"]), code)
            self.assertEqual(info["plain_ok"], check_catalogs.base_language(code) in PLURALS["plain_ok"]
                             or code in PLURALS["plain_ok"], code)

    def test_script_field_agrees_with_the_script_gate(self):
        expected = {"Latin": check_catalogs.LATIN, "Arabic": ("ARABIC",), "Bengali": ("BENGALI",),
                    "Devanagari": ("DEVANAGARI",), "Cyrillic": ("CYRILLIC",), "Tamil": ("TAMIL",),
                    "Malayalam": ("MALAYALAM",), "Han": ("CJK",), "Japanese": ("CJK", "HIRAGANA", "KATAKANA"),
                    "Hangul": ("HANGUL", "CJK")}
        for code, info in LANGS.items():
            self.assertEqual(check_catalogs.scripts_for(code), expected[info["script"]], code)

    def test_every_code_is_accepted_by_check_catalogs(self):
        for code in LANGS:
            self.assertIsNotNone(check_catalogs.required_plurals(code, PLURALS["languages"]), code)
            self.assertIsNotNone(check_catalogs.scripts_for(code), code)

    def test_every_target_has_a_cognates_file_with_a_valid_empty_schema(self):
        for code in TARGETS:
            path = DOCS / "cognates" / f"{code}.json"
            self.assertTrue(path.exists(), str(path))
            data = json.loads(path.read_text(encoding="utf-8"))
            self.assertEqual(check_catalogs.validate_cognates(data), [], code)
            self.assertEqual((data["values"], data["keys"]), ([], []), f"{code}: starts empty")

    def test_cldr_plurals_records_its_source(self):
        verified = PLURALS["verified"]
        self.assertEqual(verified["cldr_version"], "49")
        self.assertRegex(verified["date"], r"^\d{4}-\d{2}-\d{2}$")
        self.assertIn("cldr-json", verified["source"])


class VerifyCldrScriptTests(unittest.TestCase):
    def setUp(self):
        import importlib.util
        spec = importlib.util.spec_from_file_location("verify_cldr", REPO / "scripts/i18n/verify_cldr_plurals.py")
        self.mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(self.mod)

    @staticmethod
    def cldr(**rules):
        return {"supplemental": {"plurals-type-cardinal": {
            code: {f"pluralRule-count-{c}": "x" for c in cats} for code, cats in rules.items()}}}

    def test_matching_rules_pass_and_regional_codes_fall_back(self):
        cldr = self.cldr(ru=["one", "few", "many", "other"], pt=["one", "many", "other"], ja=["other"])
        plurals = {"languages": {"ru": ["one", "few", "many", "other"], "pt-BR": ["one", "many", "other"], "ja": ["other"]}}
        self.assertEqual(self.mod.compare(cldr, plurals, {}), [])

    def test_a_wrong_category_list_is_reported(self):
        cldr = self.cldr(fr=["one", "many", "other"])
        problems = self.mod.compare(cldr, {"languages": {"fr": ["one", "other"]}}, {})
        self.assertEqual(len(problems), 1)
        self.assertIn("fr", problems[0])

    def test_languages_json_is_also_compared(self):
        cldr = self.cldr(ja=["other"])
        problems = self.mod.compare(cldr, {"languages": {"ja": ["other"]}}, {"ja": {"plural_categories": ["one", "other"]}})
        self.assertTrue(any("languages.json" in p for p in problems))


class PluralGateMutationTests(CatalogFixture):
    """Mutation tests of the plural gate against the REAL cldr-plurals.json for ru, fr and ja: dropping any
    required category, adding a bogus one, or collapsing to a plain string must flip a passing entry to a
    failure (except where a plain string is legitimate)."""

    FORMS = {
        "ru": {"one": "%lld минута", "few": "%lld минуты", "many": "%lld минут", "other": "%lld минуты"},
        "fr": {"one": "%lld mn", "many": "%lld de mn", "other": "%lld mn"},
        "ja": {"other": "%lld 分"},
    }

    def setUp(self):
        super().setUp()
        (self.root / "docs" / "i18n" / "cldr-plurals.json").write_text(json.dumps(PLURALS))

    def run_one(self, lang, forms, en_plural=True):
        en = plural({"one": "%lld minute", "other": "%lld minutes"}) if en_plural else unit("%lld minutes")
        loc = plural(forms) if isinstance(forms, dict) else unit(forms)
        cat = self.catalog("App", {"minutes": entry(en, **{lang: loc})})
        return cat, self.run_check([cat], [lang])

    def test_valid_forms_pass(self):
        for lang, forms in self.FORMS.items():
            _, (code, _, lines) = self.run_one(lang, forms)
            self.assertEqual((code, lines), (0, []), lang)

    def test_dropping_any_required_category_fails(self):
        for lang in ("ru", "fr"):
            for category in self.FORMS[lang]:
                forms = {k: v for k, v in self.FORMS[lang].items() if k != category}
                cat, (code, failures, lines) = self.run_one(lang, forms)
                self.assertNotEqual(code, 0, f"{lang} without {category}")
                self.assertIn((cat, "minutes", "plural-categories"), failures, f"{lang} without {category}: {lines}")

    def test_unknown_category_fails(self):
        for lang in ("ru", "fr", "ja"):
            cat, (code, failures, _) = self.run_one(lang, {**self.FORMS[lang], "lots": "%lld"})
            self.assertIn((cat, "minutes", "plural-categories"), failures, lang)

    def test_ja_only_needs_other_and_a_plain_string_is_legitimate(self):
        cat, (code, _, lines) = self.run_one("ja", "%lld 分")
        self.assertEqual((code, lines), (0, []))
        cat, (code, _, lines) = self.run_one("ja", {"other": "%lld 分"})
        self.assertEqual((code, lines), (0, []))

    def test_plain_ru_or_fr_for_plural_english_fails(self):
        for lang in ("ru", "fr"):
            cat, (code, failures, _) = self.run_one(lang, "%lld minutes")
            self.assertIn((cat, "minutes", "plural-categories"), failures, lang)

    def test_plural_needed_for_ru_and_fr_but_not_ja(self):
        for lang, ok in (("ru", False), ("fr", False), ("ja", True)):
            cat = self.catalog("App", {"count": entry("%lld items", **{lang: "%lld"})})
            code, failures, _ = self.run_check([cat], [lang])
            self.assertEqual((cat, "count", "plural-needed") in failures, not ok, lang)

    def test_a_tampered_table_is_detected_by_the_verify_step_not_silently_accepted(self):
        # If the table lost ru's 'many', the entry that lacks it would pass: this is why the table
        # itself is checked against CLDR (verify_cldr_plurals.py), pinned here.
        tampered = copy.deepcopy(PLURALS)
        tampered["languages"]["ru"] = ["one", "few", "other"]
        (self.root / "docs" / "i18n" / "cldr-plurals.json").write_text(json.dumps(tampered))
        forms = {k: v for k, v in self.FORMS["ru"].items() if k != "many"}
        _, (code, _, _) = self.run_one("ru", forms)
        self.assertEqual(code, 0, "a wrong table is not the gate's job to notice")
        self.assertEqual(PLURALS["languages"]["ru"], ["one", "few", "many", "other"])


class CognateTests(CatalogFixture):
    def cognates(self, code, **data):
        folder = self.root / "docs" / "i18n" / "cognates"
        folder.mkdir(parents=True, exist_ok=True)
        (folder / f"{code}.json").write_text(json.dumps(data))

    def setUp(self):
        super().setUp()
        plurals = json.loads((self.root / "docs/i18n/cldr-plurals.json").read_text())
        plurals["languages"]["de"] = ["one", "other"]
        (self.root / "docs/i18n/cldr-plurals.json").write_text(json.dumps(plurals))

    def test_identical_word_fails_without_a_cognate_entry(self):
        cat = self.catalog("App", {"kind": entry("Normal", de="Normal")})
        self.assertGate([cat], ["de"], "kind", "untranslated-english")

    def test_cognate_value_allows_it_case_insensitively_for_that_language_only(self):
        self.cognates("de", values=[{"value": "normal", "reason": "German loanword, same spelling"}], keys=[])
        cat = self.catalog("App", {"kind": entry("Normal", de="Normal", tr="Normal")})
        code, failures, _ = self.run_check([cat], ["de"])
        self.assertEqual(code, 0)
        code, failures, _ = self.run_check([cat], ["tr"])  # tr has no cognate file
        self.assertIn((cat, "kind", "untranslated-english"), failures)

    def test_cognate_key_exempts_the_whole_key(self):
        self.cognates("de", values=[], keys=[{"key": "kind", "reason": "Same word in German"}])
        cat = self.catalog("App", {"kind": entry("Mobile Network Standard", de="Mobile Network Standard")})
        self.assertEqual(self.run_check([cat], ["de"])[0], 0)

    def test_every_word_must_be_covered(self):
        self.cognates("de", values=[{"value": "Normal", "reason": "loanword"}], keys=[])
        cat = self.catalog("App", {"kind": entry("Normal mode", de="Normal mode")})
        self.assertGate([cat], ["de"], "kind", "untranslated-english")

    def test_cognates_do_not_leak_between_languages(self):
        self.cognates("de", values=[{"value": "Normal", "reason": "loanword"}], keys=[])
        self.cognates("tr", values=[], keys=[])
        cat = self.catalog("App", {"kind": entry("Normal", de="Normal", tr="Normal")})
        _, failures, _ = self.run_check([cat], ["de", "tr"])
        self.assertIn((cat, "kind", "untranslated-english"), failures)
        self.assertEqual(sum(1 for f in failures if f[1] == "kind"), 1)

    def test_schema_errors_are_failures(self):
        for bad in ({"values": [{"value": "two words", "reason": "x"}]},
                    {"values": [{"value": "Word"}]},
                    {"keys": [{"reason": "no key"}]},
                    {"values": "nope"}):
            self.cognates("de", **bad)
            cat = self.catalog("App", {"kind": entry("Normal", de="Normal")})
            _, failures, lines = self.run_check([cat], ["de"])
            self.assertTrue(any(f[2] == "cognates-schema" for f in failures), f"{bad}: {lines}")

    def test_absent_file_is_the_same_as_empty(self):
        cat = self.catalog("App", {"kind": entry("Normal", de="Normal")})
        _, failures, _ = self.run_check([cat], ["de"])
        self.assertIn((cat, "kind", "untranslated-english"), failures)

    def test_non_latin_wrong_script_is_also_exempted_by_a_cognate(self):
        # ru/kk-style: a Latin product word kept in a Cyrillic translation.
        plurals = json.loads((self.root / "docs/i18n/cldr-plurals.json").read_text())
        (self.root / "docs/i18n/cldr-plurals.json").write_text(json.dumps(plurals))
        cat = self.catalog("App", {"wifi": entry("Wi-Fi", ru="Wi-Fi")})
        self.assertGate([cat], ["ru"], "wifi", "wrong-script")
        self.cognates("ru", values=[{"value": "Wi-Fi", "reason": "product name, kept in Latin"}], keys=[])
        self.assertEqual(self.run_check([cat], ["ru"])[0], 0)


class PerLanguageGlossaryTests(CatalogFixture):
    def setUp(self):
        super().setUp()
        (self.root / "docs" / "i18n" / "cldr-plurals.json").write_text(json.dumps(PLURALS))

    def glossary(self, translations_by_term, required=None):
        g = copy.deepcopy(GLOSSARY)
        for term in g["terms"]:
            term["translations"].update(translations_by_term.get(term["id"], {}))
            if required and term["id"] in required:
                term["required"] = required[term["id"]]
        (self.root / "docs" / "i18n" / "glossary.json").write_text(json.dumps(g, ensure_ascii=False))

    @staticmethod
    def tr(term, alt=(), status="draft"):
        return {"term": term, "alt": list(alt), "note": "", "status": status}

    def test_language_with_no_entries_skips_the_term_gate(self):
        cat = self.catalog("App", {"prayer.fajr": entry("Fajr", tr="Sabah")})
        self.assertEqual(self.run_check([cat], ["tr"])[0], 0)

    def test_require_glossary_makes_that_a_failure(self):
        cat = self.catalog("App", {"prayer.fajr": entry("Fajr", tr="Sabah")})
        out = self.run_cli([cat], ["tr"], extra=["--require-glossary"])
        self.assertEqual(out[0], 1)
        self.assertIn("glossary-missing", "\n".join(out[1]))

    def run_cli(self, catalogs, langs, extra=()):
        import contextlib
        import io
        args = ["--root", str(self.root)]
        for c in catalogs:
            args += ["--catalog", c]
        args += ["--lang", *langs, *extra]
        out = io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(io.StringIO()):
            code = check_catalogs.main(args)
        return code, out.getvalue().splitlines()

    def test_term_is_enforced_once_the_language_has_a_complete_glossary(self):
        self.glossary({"fajr": {"tr": self.tr("Sabah")}, "qibla": {"tr": self.tr("Kıble", ["kible"])},
                       "asr-standard": {"tr": self.tr("Cumhur")}})
        bad = self.catalog("Bad", {"prayer.fajr": entry("Time for Fajr", tr="Namaz vakti")})
        self.assertGate([bad], ["tr"], "prayer.fajr", "glossary-term")
        good = self.catalog("Good", {"prayer.fajr": entry("Time for Fajr", tr="Sabah namazı vakti")})
        self.assertEqual(self.run_check([good], ["tr"])[0], 0)

    def test_partial_glossary_reports_each_missing_required_term(self):
        self.glossary({"fajr": {"tr": self.tr("Sabah")}})
        cat = self.catalog("App", {"prayer.fajr": entry("Fajr", tr="Sabah")})
        code, failures, lines = self.run_check([cat], ["tr"])
        self.assertEqual(code, 1)
        self.assertEqual({f[1] for f in failures if f[2] == "glossary-missing"}, {"qibla", "asr-standard"})

    def test_required_false_opts_a_term_out(self):
        self.glossary({"fajr": {"tr": self.tr("Sabah")}}, required={"qibla": False, "asr-standard": False})
        cat = self.catalog("App", {"prayer.fajr": entry("Fajr", tr="Sabah")})
        self.assertEqual(self.run_check([cat], ["tr"])[0], 0)

    def test_required_must_be_boolean(self):
        self.glossary({}, required={"qibla": "yes"})
        cat = self.catalog("App", {"x": entry("Fajr", ar="الفجر")})
        _, failures, _ = self.run_check([cat], ["ar"])
        self.assertIn(("docs/i18n/glossary.json", "qibla", "glossary-schema"), failures)

    def test_latin_languages_match_diacritic_insensitively(self):
        self.glossary({"fajr": {"tr": self.tr("İmsak")}, "qibla": {"tr": self.tr("Kıble")},
                       "asr-standard": {"tr": self.tr("Cumhur")}})
        cat = self.catalog("App", {"prayer.fajr": entry("Time for Fajr", tr="imsak vakti")})
        self.assertEqual(self.run_check([cat], ["tr"])[0], 0)

    def test_persian_urdu_pashto_letter_variants_fold(self):
        self.glossary({"fajr": {"fa": self.tr("فجر"), "ur": self.tr("فجر")},
                       "qibla": {"fa": self.tr("قبله"), "ur": self.tr("قبلہ")},
                       "asr-standard": {"fa": self.tr("جمهور"), "ur": self.tr("جمہور")}})
        # Persian writes ه / Urdu ہ for the same letter; ZWNJ is ignored.
        persian = self.catalog("P", {"prayer.fajr": entry("Qibla Fajr", fa="قبلہ و ف‌جر")})
        self.assertEqual(self.run_check([persian], ["fa"])[0], 0)

    def test_norm_target_for_ar_is_unchanged(self):
        n = check_catalogs.norm_target
        self.assertEqual(n("الفَجْر"), n("الفجر"))
        self.assertEqual(n("الصلاة"), n("الصلاه"))
        self.assertEqual(n("إقامة", "ar"), n("اقامة", "ar"))

    def test_real_glossary_has_ar_for_every_required_term(self):
        glossary = json.loads((DOCS / "glossary.json").read_text(encoding="utf-8"))
        have, missing = check_catalogs.glossary_coverage(glossary["terms"], "ar")
        self.assertEqual(missing, [])
        self.assertGreaterEqual(len(have), 50)


if __name__ == "__main__":
    unittest.main()
