"""Tests for scripts/i18n/export_for_translation.py, apply_translations.py and wavelib.py (Task A).

The tools run against a temp copy of the REAL catalogs and docs/i18n, so shape handling is proven on the
shipped data (including the Arabic nodes: stripped out, re-applied, byte-identical).
"""
import contextlib
import copy
import importlib.util
import io
import json
import pathlib
import shutil
import sys
import tempfile
import unittest

REPO = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "scripts" / "i18n"))
import apply_translations as apply_tool  # noqa: E402
import export_for_translation as export_tool  # noqa: E402
import wavelib  # noqa: E402

CATALOGS = wavelib.CATALOGS
LANGS = wavelib.load_languages(REPO)
CORE = "Packages/IqamahCore/Sources/IqamahCore/Resources/Localizable.xcstrings"


def _unique_plain_key():
    """A translatable core key with a plain English value that exists in no other catalog."""
    others = {k for c in CATALOGS if c != CORE for k in wavelib.load_json(REPO / c)["strings"]}
    for key, entry in sorted(wavelib.load_json(REPO / CORE)["strings"].items()):
        en = (entry.get("localizations") or {}).get("en") or {}
        if key not in others and entry.get("shouldTranslate") is not False and "stringUnit" in en and "variations" not in en \
                and "%" not in en["stringUnit"]["value"]:
            return key
    raise AssertionError("no unique plain key")


UNIQUE_KEY = _unique_plain_key()


def make_root(with_ar=False):
    """Temp repo root holding the real catalogs reduced to English plus nothing else (every translation
    removed, so the fixture is the same whichever waves have shipped), with docs/i18n whose glossary keeps
    only the Arabic entries. With `with_ar` the catalogs keep the real Arabic nodes (an export fixture); by
    default they are removed too (an apply fixture). Returns (tmp dir object, root, removed, expected) where `removed` maps
    {catalog: {key: the real ar node}} and `expected` maps {catalog: the text of that catalog with only en
    and ar, i.e. what re-applying `removed` must reproduce byte for byte}."""
    tmp = tempfile.TemporaryDirectory()
    root = pathlib.Path(tmp.name)
    shutil.copytree(REPO / "docs" / "i18n", root / "docs" / "i18n", ignore=shutil.ignore_patterns("waves", "ar-pilot", "duo-audit"))
    glossary = wavelib.load_json(root / "docs/i18n/glossary.json")
    for term in glossary["terms"]:
        term["translations"] = {k: v for k, v in term["translations"].items() if k == "ar"}
    wavelib.write_text(root / "docs/i18n/glossary.json", wavelib.dump_glossary(glossary))
    removed, expected = {}, {}
    for catalog in CATALOGS:
        data = wavelib.load_json(REPO / catalog)
        removed[catalog] = {}
        for key, entry in data["strings"].items():
            localizations = entry.get("localizations")
            if not localizations:
                continue
            for lang in [k for k in localizations if k != "en"]:
                node = localizations.pop(lang)
                if lang == "ar":
                    removed[catalog][key] = node
        stripped = wavelib.dump_catalog(data)
        full = copy.deepcopy(data)
        for key, node in removed[catalog].items():
            localizations = full["strings"][key]["localizations"]
            localizations["ar"] = node
            full["strings"][key]["localizations"] = {k: localizations[k] for k in sorted(localizations)}
        expected[catalog] = wavelib.dump_catalog(full)
        wavelib.write_text(root / catalog, expected[catalog] if with_ar else stripped)
    return tmp, root, removed, expected


def run(module, argv):
    out, err = io.StringIO(), io.StringIO()
    with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
        code = module.main(argv)
    return code, out.getvalue(), err.getvalue()


def write_side(root, code, name, data):
    wavelib.write_text(root / "docs/i18n/waves" / code / name, json.dumps(data, ensure_ascii=False))


class FormattingTests(unittest.TestCase):
    def test_real_catalogs_round_trip_byte_for_byte(self):
        for catalog in CATALOGS:
            text = (REPO / catalog).read_text(encoding="utf-8")
            self.assertEqual(wavelib.dump_catalog(json.loads(text)), text, catalog)

    def test_real_glossary_round_trips_byte_for_byte(self):
        text = (REPO / "docs/i18n/glossary.json").read_text(encoding="utf-8")
        self.assertEqual(wavelib.dump_glossary(json.loads(text)), text)

    def test_arabic_nodes_are_already_in_xcode_key_order(self):
        for catalog in CATALOGS:
            for key, entry in wavelib.load_json(REPO / catalog)["strings"].items():
                node = (entry.get("localizations") or {}).get("ar")
                if node:
                    self.assertEqual(json.dumps(wavelib.canonical(node)), json.dumps(node), f"{catalog} {key}")


class ExportTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp, root, _, _ = make_root(with_ar=True)
        cls.pkg = {code: export_tool.build(code, root) for code in ("ru", "ja", "tr")}

    @classmethod
    def tearDownClass(cls):
        cls.tmp.cleanup()

    def test_deterministic_bytes(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        a, b = pathlib.Path(tmp.name) / "a.json", pathlib.Path(tmp.name) / "b.json"
        self.assertEqual(run(export_tool, ["ru", "--out", str(a)])[0], 0)
        self.assertEqual(run(export_tool, ["ru", "--out", str(b)])[0], 0)
        self.assertEqual(a.read_bytes(), b.read_bytes())

    def test_default_output_path_is_the_waves_folder(self):
        tmp, root, _, _ = make_root(with_ar=True)
        self.addCleanup(tmp.cleanup)
        self.assertEqual(run(export_tool, ["ru", "--root", str(root)])[0], 0)
        self.assertTrue((root / "docs/i18n/waves/ru/work.json").exists())

    def test_all_30_languages_export(self):
        for code in LANGS:
            package = export_tool.build(code, REPO)
            self.assertEqual(package["language"]["code"], code)
            self.assertEqual(list(package["catalogs"]), CATALOGS)

    def test_unknown_language_is_refused(self):
        with self.assertRaises(SystemExit):
            export_tool.build("xx", REPO)

    def test_every_translatable_key_is_present_once_and_untranslatable_ones_are_not(self):
        package = self.pkg["ru"]
        seen = {}
        for catalog in CATALOGS:
            strings = wavelib.load_json(REPO / catalog)["strings"]
            exported = {e["key"]: e for e in package["catalogs"][catalog]}
            translatable = {k for k, v in strings.items() if v.get("shouldTranslate") is not False}
            self.assertEqual(set(exported), translatable, catalog)
            for key in exported:
                seen.setdefault(key, []).append(catalog)
        for key, catalogs in seen.items():
            primaries = [c for c in catalogs
                         if "mirror_of" not in next(e for e in package["catalogs"][c] if e["key"] == key)]
            self.assertEqual(len(primaries), 1, key)

    def test_entry_content(self):
        package = self.pkg["ru"]
        entries = {e["key"]: e for e in package["catalogs"]["Packages/IqamahCore/Sources/IqamahCore/Resources/Localizable.xcstrings"]}
        fajr = entries["prayer.fajr"]
        self.assertEqual(fajr["en"]["stringUnit"]["value"], "Fajr")
        self.assertTrue(fajr["comment"])
        self.assertEqual(fajr["ar_example"]["stringUnit"]["value"], "الفجر")
        self.assertIn("fajr", fajr["glossary_terms"])
        self.assertNotIn("plural_required", fajr)
        sub = next(e for c in package["catalogs"].values() for e in c if e["key"] == "%@ adjustment: %lld minutes")
        self.assertIn("substitutions", sub["en"])
        self.assertEqual(sub["plural_categories"], ["one", "few", "many", "other"])
        self.assertEqual(sub["placeholders"][""], {"1": "@", "2": "#@minutes@"})
        self.assertIn("minutes", sub["ar_example"]["substitutions"])

    def test_mirrors_are_marked_on_both_sides(self):
        package = self.pkg["ru"]
        watch = {e["key"]: e for e in package["catalogs"]["IqamahWatch/Localizable.xcstrings"]}
        app = {e["key"]: e for e in package["catalogs"]["iqamah/Localizable.xcstrings"]}
        self.assertEqual(watch["Switch"]["mirror_of"], "iqamah/Localizable.xcstrings")
        self.assertEqual(app["Switch"]["also_in"], ["IqamahWatch/Localizable.xcstrings"])
        self.assertNotIn("en", watch["Switch"])

    def test_plural_required_only_where_the_language_needs_it(self):
        def required(code):
            return {e["key"] for c in self.pkg[code]["catalogs"].values() for e in c if e.get("plural_required")}
        self.assertIn("prayerRow.a11y.adjusted", required("ru"))
        self.assertEqual(required("ja"), set(), "ja needs only 'other'")
        self.assertEqual(required("tr"), set())
        exempt = next(e for e in self.pkg["ru"]["catalogs"]["iqamah/Localizable.xcstrings"]
                      if e["key"] == "Display size %lld percent")
        self.assertIn("percentage", exempt["plural_exempt"])
        self.assertNotIn("plural_required", exempt)

    def test_plain_allowed_for_non_inflecting_languages(self):
        plural_keys = [e for c in self.pkg["ja"]["catalogs"].values() for e in c if "plural_categories" in e]
        self.assertTrue(all(e.get("plain_allowed") for e in plural_keys) and plural_keys)
        self.assertFalse(any(e.get("plain_allowed") for c in self.pkg["ru"]["catalogs"].values() for e in c))

    def test_glossary_section_lists_every_required_term(self):
        glossary = wavelib.load_json(REPO / "docs/i18n/glossary.json")
        ids = [t["id"] for t in glossary["terms"]]
        for code, package in self.pkg.items():
            section = package["glossary"]
            self.assertEqual(section["required_term_ids"], ids, code)
            self.assertEqual([t["id"] for t in section["terms"]], ids)
            self.assertEqual(section["terms"][0]["ar_example"]["term"], "الفجر")
            self.assertIsNone(section["terms"][0]["existing"])
            self.assertEqual(section["side_file"], f"docs/i18n/waves/{code}/glossary.json")

    def test_required_false_terms_are_not_listed(self):
        tmp, root, _, _ = make_root(with_ar=True)
        self.addCleanup(tmp.cleanup)
        glossary = wavelib.load_json(root / "docs/i18n/glossary.json")
        glossary["terms"][0]["required"] = False
        wavelib.write_text(root / "docs/i18n/glossary.json", wavelib.dump_glossary(glossary))
        package = export_tool.build("ru", root)
        self.assertNotIn(glossary["terms"][0]["id"], package["glossary"]["required_term_ids"])


class ApplyTests(unittest.TestCase):
    def setUp(self):
        self.tmp, self.root, self.removed, self.expected = make_root()
        self.addCleanup(self.tmp.cleanup)
        self.original = {c: (self.root / c).read_text(encoding="utf-8") for c in CATALOGS}

    def text(self, catalog):
        return (self.root / catalog).read_text(encoding="utf-8")

    def apply(self, *flags, code="ar"):
        return run(apply_tool, [code, "--root", str(self.root), *flags])

    def test_round_trip_with_the_real_arabic_nodes_is_byte_identical(self):
        full = self.expected
        write_side(self.root, "ar", "translations.json", self.removed)
        code, out, err = self.apply("--check")
        self.assertEqual(code, 0, err)
        self.assertEqual({c: self.text(c) for c in CATALOGS}, self.original, "--check writes nothing")
        self.assertEqual(self.apply()[0], 0)
        for catalog in CATALOGS:
            self.assertEqual(self.text(catalog), full[catalog], catalog)

    def test_round_trip_giving_each_key_only_once(self):
        # Only the primary copy of mirrored keys is supplied; the mirrors are written identically.
        package = export_tool.build("ar", self.root)
        translations = {}
        for catalog, entries in package["catalogs"].items():
            translations[catalog] = {e["key"]: self.removed[catalog][e["key"]] for e in entries if "mirror_of" not in e}
        write_side(self.root, "ar", "translations.json", translations)
        self.assertEqual(self.apply()[0], 0)
        for catalog in CATALOGS:
            self.assertEqual(self.text(catalog), self.expected[catalog], catalog)

    def test_idempotent_and_no_changes_reported(self):
        write_side(self.root, "ar", "translations.json", self.removed)
        self.apply()
        after = {c: self.text(c) for c in CATALOGS}
        code, out, _ = self.apply()
        self.assertEqual(code, 0)
        self.assertIn("no changes", out)
        self.assertEqual({c: self.text(c) for c in CATALOGS}, after)

    def single(self, key=UNIQUE_KEY, catalog=CORE, node=None, code="tr"):
        node = node or {"stringUnit": {"state": "translated", "value": "İmsak"}}
        write_side(self.root, code, "translations.json", {catalog: {key: node}})
        return catalog

    def test_state_is_forced_to_needs_review_and_only_that_entry_changes(self):
        catalog = self.single()
        self.assertEqual(self.apply(code="tr")[0], 0)
        before, after = json.loads(self.original[catalog]), json.loads(self.text(catalog))
        self.assertEqual(after["strings"][UNIQUE_KEY]["localizations"]["tr"],
                         {"stringUnit": {"state": "needs_review", "value": "İmsak"}})
        after["strings"][UNIQUE_KEY]["localizations"].pop("tr")
        self.assertEqual(after, before, "everything else is untouched")
        for other in CATALOGS:
            if other != catalog:
                self.assertEqual(self.text(other), self.original[other])
        self.assertEqual(list(json.loads(self.text(catalog))["strings"][UNIQUE_KEY]["localizations"]), ["en", "tr"])

    def test_line_diff_is_confined_to_the_new_entry(self):
        catalog = self.single()
        self.apply(code="tr")
        old, new = self.original[catalog].splitlines(), self.text(catalog).splitlines()
        import difflib
        changed = [l for l in difflib.unified_diff(old, new, lineterm="", n=0) if l[:1] in "+-" and l[:3] not in ("+++", "---")]
        self.assertTrue(all(l.startswith("+") for l in changed), "only additions: " + "\n".join(changed[:5]))
        self.assertLessEqual(len(changed), 8)

    def test_other_languages_are_never_overwritten(self):
        data = wavelib.load_json(self.root / CATALOGS[1])
        data["strings"][UNIQUE_KEY]["localizations"]["fr"] = {"stringUnit": {"state": "translated", "value": "Fadjr"}}
        wavelib.write_text(self.root / CATALOGS[1], wavelib.dump_catalog(data))
        self.single(code="tr")
        self.apply(code="tr")
        locs = json.loads(self.text(CATALOGS[1]))["strings"][UNIQUE_KEY]["localizations"]
        self.assertEqual(locs["fr"]["stringUnit"]["value"], "Fadjr")
        self.assertEqual(list(locs), ["en", "fr", "tr"], "alphabetical like Xcode")

    def test_own_language_is_replaced_on_a_revision_round(self):
        self.single(node={"stringUnit": {"state": "translated", "value": "Sabah"}})
        self.apply(code="tr")
        self.single(node={"stringUnit": {"state": "translated", "value": "İmsak"}})
        self.apply(code="tr")
        loc = json.loads(self.text(CATALOGS[1]))["strings"][UNIQUE_KEY]["localizations"]["tr"]
        self.assertEqual(loc["stringUnit"]["value"], "İmsak")

    def test_mirrored_key_is_written_to_every_catalog_from_one_copy(self):
        self.single(key="Switch", catalog="iqamah/Localizable.xcstrings",
                    node={"stringUnit": {"state": "new", "value": "Değiştir"}})
        self.assertEqual(self.apply(code="tr")[0], 0)
        for catalog in ("iqamah/Localizable.xcstrings", "IqamahWatch/Localizable.xcstrings"):
            loc = json.loads(self.text(catalog))["strings"]["Switch"]["localizations"]["tr"]
            self.assertEqual(loc, {"stringUnit": {"state": "needs_review", "value": "Değiştir"}}, catalog)

    def test_mirror_copies_that_differ_are_rejected(self):
        write_side(self.root, "tr", "translations.json", {
            "iqamah/Localizable.xcstrings": {"Switch": {"stringUnit": {"state": "new", "value": "A"}}},
            "IqamahWatch/Localizable.xcstrings": {"Switch": {"stringUnit": {"state": "new", "value": "B"}}},
        })
        code, _, err = self.apply(code="tr")
        self.assertEqual(code, 1)
        self.assertIn("mirrored copies differ", err)
        self.assertEqual({c: self.text(c) for c in CATALOGS}, self.original)

    def rejected(self, translations, fragment, code="tr"):
        before = {c: self.text(c) for c in CATALOGS}
        write_side(self.root, code, "translations.json", translations)
        status, _, err = self.apply(code=code)
        self.assertEqual(status, 1, err)
        self.assertIn(fragment, err)
        self.assertEqual({c: self.text(c) for c in CATALOGS}, before, "nothing written on error")

    def test_rejects_unknown_key_catalog_and_language(self):
        self.rejected({CORE: {"no.such.key": {"stringUnit": {"value": "x"}}}}, "does not exist")
        self.rejected({"Other/Localizable.xcstrings": {"a": {"stringUnit": {"value": "x"}}}}, "unknown catalog")
        write_side(self.root, "xx", "translations.json", {})
        self.assertEqual(self.apply(code="xx")[0], 1)
        write_side(self.root, "en", "translations.json", {})
        self.assertEqual(self.apply(code="en")[0], 1)

    def test_rejects_should_translate_false(self):
        key = next(k for k, v in wavelib.load_json(self.root / "iqamah/Localizable.xcstrings")["strings"].items()
                   if v.get("shouldTranslate") is False)
        self.rejected({"iqamah/Localizable.xcstrings": {key: {"stringUnit": {"value": "x"}}}}, "shouldTranslate is false")

    def test_rejects_wrong_shapes(self):
        sub_key = "%@ adjustment: %lld minutes"
        iq = "iqamah/Localizable.xcstrings"
        self.rejected({iq: {sub_key: {"stringUnit": {"value": "x %1$@ %2$lld"}}}}, "substitutions")
        self.rejected({CORE: {"prayer.fajr": {"stringUnit": {"value": "x"}, "substitutions": {}}}}, "empty substitutions")
        # Extra / unknown keys and malformed units
        self.rejected({CORE: {"prayer.fajr": {"stringUnit": {"value": "x"}, "comment": "no"}}}, "unexpected keys")
        self.rejected({CORE: {"prayer.fajr": {"stringUnit": {"value": "  "}}}}, "empty or missing value")
        self.rejected({CORE: {"prayer.fajr": {"stringUnit": {"value": "x", "extra": 1}}}}, "only state and value")
        self.rejected({CORE: {"prayer.fajr": {}}}, "stringUnit missing")
        self.rejected({CORE: {"prayer.fajr": "plain string"}}, "node must be an object")

    def test_substitution_shape_must_match_en(self):
        iq = "iqamah/Localizable.xcstrings"
        key = "%@ adjustment: %lld minutes"
        ar = self.removed[iq][key]
        good = copy.deepcopy(ar)
        wrong_arg = copy.deepcopy(ar)
        wrong_arg["substitutions"]["minutes"]["argNum"] = 3
        self.rejected({iq: {key: wrong_arg}}, "argNum must be 2", code="ru")
        wrong_name = copy.deepcopy(ar)
        wrong_name["substitutions"]["mins"] = wrong_name["substitutions"].pop("minutes")
        self.rejected({iq: {key: wrong_name}}, "substitutions", code="ru")
        missing_unit = copy.deepcopy(ar)
        del missing_unit["stringUnit"]
        self.rejected({iq: {key: missing_unit}}, "stringUnit missing", code="ru")
        self.assertEqual(good["substitutions"]["minutes"]["formatSpecifier"], "lld")

    def test_plural_categories_are_validated_per_language(self):
        iq = "iqamah/Localizable.xcstrings"
        key = "%@ adjustment: %lld minutes"
        node = copy.deepcopy(self.removed[iq][key])
        ru = copy.deepcopy(node)
        plural = ru["substitutions"]["minutes"]["variations"]["plural"]
        for dropped in ("zero", "two"):
            plural.pop(dropped)  # ru: one few many other
        write_side(self.root, "ru", "translations.json", {iq: {key: ru}})
        self.assertEqual(self.apply(code="ru")[0], 0, "ar's six forms minus zero/two are exactly ru's four")
        short = copy.deepcopy(ru)
        del short["substitutions"]["minutes"]["variations"]["plural"]["many"]
        self.original = {c: self.text(c) for c in CATALOGS}
        self.rejected({iq: {key: short}}, "needs plural categories", code="ru")
        bogus = copy.deepcopy(ru)
        bogus["substitutions"]["minutes"]["variations"]["plural"]["lots"] = {"stringUnit": {"value": "x"}}
        self.rejected({iq: {key: bogus}}, "unknown plural categories", code="ru")

    def test_a_plain_en_entry_may_become_a_plural_group_but_a_plural_en_may_only_become_plain_for_plain_ok(self):
        iq = "iqamah/Localizable.xcstrings"
        node = self.removed[iq]["prayerRow.a11y.adjusted"]
        self.assertIn("plural", node["variations"])
        ru = {"variations": {"plural": {c: {"stringUnit": {"value": "%lld x"}} for c in ("one", "few", "many", "other")}}}
        write_side(self.root, "ru", "translations.json", {iq: {"prayerRow.a11y.adjusted": ru}})
        self.assertEqual(self.apply(code="ru")[0], 0)
        both = {"stringUnit": {"value": "%lld x"}, **ru}
        self.rejected({iq: {"prayerRow.a11y.adjusted": both}}, "variations", code="de")
        # en plural group → plain string
        data = wavelib.load_json(self.root / iq)
        data["strings"]["prayerRow.a11y.adjusted"]["localizations"]["en"] = {"variations": {"plural": {
            "one": {"stringUnit": {"state": "translated", "value": "%lld minute"}},
            "other": {"stringUnit": {"state": "translated", "value": "%lld minutes"}}}}}
        wavelib.write_text(self.root / iq, wavelib.dump_catalog(data))
        self.original[iq] = self.text(iq)
        plain = {"stringUnit": {"value": "%lld 分"}}
        write_side(self.root, "ja", "translations.json", {iq: {"prayerRow.a11y.adjusted": plain}})
        self.assertEqual(self.apply(code="ja")[0], 0, "ja is plain_ok")
        self.rejected({iq: {"prayerRow.a11y.adjusted": plain}}, "stringUnit", code="ru")

    def test_require_complete_lists_what_is_still_missing(self):
        self.single()
        code, _, err = self.apply("--require-complete", code="tr")
        self.assertEqual(code, 1)
        self.assertIn("no tr localization", err)
        self.assertIn("glossary :: fajr: no tr entry", err)
        self.assertEqual({c: self.text(c) for c in CATALOGS}, self.original)

    def test_require_complete_passes_when_everything_is_there(self):
        write_side(self.root, "ar", "translations.json", self.removed)
        self.assertEqual(self.apply("--require-complete")[0], 0)

    def test_gates_pass_on_the_applied_catalogs(self):
        write_side(self.root, "ar", "translations.json", self.removed)
        self.apply()
        spec = importlib.util.spec_from_file_location("cc", REPO / "scripts/check_catalogs.py")
        cc = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(cc)
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            code = cc.main(["--root", str(self.root), "--lang", "ar"])
        self.assertEqual((code, out.getvalue()), (0, ""))

    def test_nothing_to_apply_is_an_error(self):
        code, _, err = self.apply(code="tr")
        self.assertEqual(code, 1)
        self.assertIn("nothing to apply", err)


class ApplyGlossaryTests(unittest.TestCase):
    def setUp(self):
        self.tmp, self.root, _, _ = make_root()
        self.addCleanup(self.tmp.cleanup)
        glossary = wavelib.load_json(self.root / "docs/i18n/glossary.json")
        self.ids = [t["id"] for t in glossary["terms"]]
        self.side = {i: {"term": f"T-{i}", "alt": [f"A-{i}"], "note": ""} for i in self.ids}
        self.path = self.root / "docs/i18n/glossary.json"
        self.original = self.path.read_text(encoding="utf-8")

    def apply(self, code="tr", *flags):
        return run(apply_tool, [code, "--root", str(self.root), *flags])

    def glossary(self):
        return json.loads(self.path.read_text(encoding="utf-8"))

    def test_merges_a_complete_side_file_as_draft_and_keeps_the_file_format(self):
        write_side(self.root, "tr", "glossary.json", self.side)
        self.assertEqual(self.apply()[0], 0)
        glossary = self.glossary()
        for term in glossary["terms"]:
            self.assertEqual(list(term["translations"]), ["ar", "tr"])
            self.assertEqual(term["translations"]["tr"]["status"], "draft")
        self.assertEqual(wavelib.dump_glossary(glossary), self.path.read_text(encoding="utf-8"))
        before = json.loads(self.original)
        for term in glossary["terms"]:
            term["translations"].pop("tr")
        self.assertEqual(glossary, before, "ar and everything else untouched")

    def test_idempotent_and_keeps_review_status_when_content_is_unchanged(self):
        write_side(self.root, "tr", "glossary.json", self.side)
        self.apply()
        glossary = self.glossary()
        glossary["terms"][0]["translations"]["tr"]["status"] = "reviewed"
        self.path.write_text(wavelib.dump_glossary(glossary), encoding="utf-8")
        after = self.path.read_text(encoding="utf-8")
        code, out, _ = self.apply()
        self.assertEqual(code, 0)
        self.assertIn("no changes", out)
        self.assertEqual(self.path.read_text(encoding="utf-8"), after)
        self.side[self.ids[0]]["term"] = "changed"
        write_side(self.root, "tr", "glossary.json", self.side)
        self.apply()
        self.assertEqual(self.glossary()["terms"][0]["translations"]["tr"]["status"], "draft")

    def test_rejects_missing_unknown_and_malformed_terms(self):
        partial = dict(self.side)
        partial.pop(self.ids[0])
        write_side(self.root, "tr", "glossary.json", partial)
        code, _, err = self.apply()
        self.assertEqual(code, 1)
        self.assertIn("missing required terms", err)
        for bad, fragment in (({**self.side, "nope": {"term": "x"}}, "unknown term id"),
                              ({**self.side, self.ids[0]: {"term": ""}}, "missing 'term'"),
                              ({**self.side, self.ids[0]: {"term": "x", "alt": "y"}}, "'alt' must be a list"),
                              ({**self.side, self.ids[0]: {"term": "x", "bogus": 1}}, "must be an object")):
            write_side(self.root, "tr", "glossary.json", bad)
            code, _, err = self.apply()
            self.assertEqual(code, 1, fragment)
            self.assertIn(fragment, err)
        self.assertEqual(self.path.read_text(encoding="utf-8"), self.original)

    def test_check_does_not_write(self):
        write_side(self.root, "tr", "glossary.json", self.side)
        self.assertEqual(self.apply("tr", "--check")[0], 0)
        self.assertEqual(self.path.read_text(encoding="utf-8"), self.original)

    def test_languages_are_ordered_like_languages_json(self):
        write_side(self.root, "tr", "glossary.json", self.side)
        write_side(self.root, "ur", "glossary.json", self.side)
        self.apply("ur")
        self.apply("tr")
        self.assertEqual(list(self.glossary()["terms"][0]["translations"]), ["ar", "ur", "tr"])

    def test_gate_enforces_the_merged_terms(self):
        write_side(self.root, "tr", "glossary.json", self.side)
        self.apply()
        spec = importlib.util.spec_from_file_location("cc", REPO / "scripts/check_catalogs.py")
        cc = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(cc)
        glossary = self.glossary()
        self.assertEqual(cc.glossary_coverage(glossary["terms"], "tr")[1], [])
        self.assertEqual(cc.validate_glossary(glossary), [])


if __name__ == "__main__":
    unittest.main()
