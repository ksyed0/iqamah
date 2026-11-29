# Owner decisions: EPIC-0019 (ENH-0019, SDK, Duo, XCUITest)

These are the open items that need the owner's call, as of 2026-11-28. Each has the controller's recommendation. The work they block is EPIC-0019 in `docs/RELEASE_PLAN.md`; the evidence is in `docs/i18n/ar-pilot/FINDINGS.md`, `docs/BUGS.md` and `docs/SDK_COMPAT_RESULTS.md`.

| # | Decision | Blocks | Recommendation |
|---|---|---|---|
| 1 | Beta visibility for system-language users (F7) | — | **DECIDED 2026-11-29:** preview notice (one-time notice + Beta mark on the System row); implemented |
| 2 | Brand in Arabic: Latin "Iqamah" or إقامة | — | **DECIDED 2026-11-29:** show "Iqamah · إقامة" in standalone titles for all languages; implemented |
| 3 | Run the translation waves (Task 16), and in what order, at what cost | — | **DECIDED 2026-11-29:** all waves W1-W4 (29 languages); done, see `docs/i18n/WAVE_RESULTS.md` |
| 4 | UI-test time budgets TC-0099/0109/0116/0122 (BUG-0072) | Closing EPIC-0015 | Re-baseline the per-suite budgets; split the visionOS-compat suite out of the iPhone nightly |
| 5 | Minimum OS unchanged | — | Confirm; revisit when install-base data exists |
| 6 | Commit trailers (Opus vs Sonnet) | Clean history before push | Accept as is |
| 7 | Push and a hosted CI run | Verifying every CI/nightly change | Push the branch, then run the nightly by hand |
| 8 | Duo inner screen verification, and the Xcode skill export | AC-0435/0436 | Run `scripts/duo-smoke.sh` interactively; skill export optional |
| 9 | Native reviewer for Arabic; inbox for "Report a translation issue" | Dropping Beta (AC-0448); support load | Use a dedicated support address; recruit one reviewer from the community |
| 10 | Download older simulator runtimes (26.x/18/17) | AC-0413 | Approve one iOS 26.x runtime after freeing disk |

---

## 1. Beta visibility for system-language users (F7)

**Decided 2026-11-29: options (b) + (a), implemented** (one-time notice per Beta language, plus a Beta mark on the System row). See FINDINGS F7.

Arabic ships inside the bundle (`ar.lproj` in every product). iOS therefore picks Arabic for any device whose system language is Arabic, even though the app's own setting is "System". The **Beta** mark appears only on the picker rows («العربية · Beta»). A system-Arabic user can see Arabic UI without ever being told it is an unreviewed translation.

**Options:**
- **(a)** A Beta note on the System row when the effective language is a Beta language (for example «لغة النظام · Beta»).
- **(b)** A one-time, dismissible notice on first launch in a Beta language, linking to "Report a translation issue".
- **(c)** Withhold `ar` from system-language users: order or limit `CFBundleLocalizations` so iOS does not select it automatically, and offer it only by explicit choice. This needs care, because a bundled `.lproj` is used whenever it matches, and it is the least discoverable option.

**Recommendation:** (b), the one-time notice, plus (a), the System-row note. Both are cheap and honest, and neither hides the language. Decide this before more languages ship, because each wave multiplies the exposure.

## 2. Brand: Latin "Iqamah" vs إقامة

**Decided 2026-11-29: show both, in every language.** The `Brand` type (IqamahCore) gives "Iqamah · إقامة", used only where the brand is a standalone title; sentences, notifications, accessibility labels, widgets, the watch and the App Store name keep the short Latin name. English-effective users now see the added Arabic name in those titles (an explicit owner decision, not a Step 0 regression).

Today the brand stays Latin ("Iqamah" / "IQAMAH", `shouldTranslate: false`) in every catalog.

**Recommendation:** keep Latin "Iqamah" as the brand everywhere, because it matches the App Store name and icon. If the owner wants إقامة, it should be a display-name change in the `ar` catalog only, never a key change.

## 3. Translation waves (Task 16)

The pipeline is proven by the Arabic pilot: glossary, translate, an independent review by a different model, mechanical gates, then UI smoke. It runs about **2 large agent runs per language** (translate + review), plus a gate/fix pass.

**Proposed order:**
- **W1:** `ur`, `id`, `tr`, `fr`, `bn`, `fa`, `ms`.
- **W2:** `hi`, `ru`, `de`, `es`, `pt-BR`, `zh-Hans`, `sw`, `ha`.
- **W3/W4:** the low-resource languages (`ps`, `so`, `ha`, `uz`, `kk`, `az`, `sq`, `bs`, `ml`). These stay **held** until the language spike and the first real "Report a translation issue" feedback justify them.

**Before the fr/es/it/pt/bs waves:** verify `docs/i18n/cldr-plurals.json` (it was written from memory) and add a per-wave Latin-cognate allowlist.

**Recommendation:** approve **W1 only**, after decisions 1 and 2. Reassess after the first feedback.

## 4. UI-test time budgets (BUG-0072)

| Suite | Measured | Budget |
|---|---|---|
| iPhone, whole target (41 tests) | 346 s | 90 s |
| iPad mini | 383 s | 120 s |
| iPad Pro 11, nightly selectors | 135 s | 120 s |
| Watch | 92 s | 60 s |
| macOS | unmeasured | 60 s |
| Nightly critical path (sum of timeouts) | 92 min | 20 min |

The targets now also contain the visionOS-compat, adaptive-layout and Arabic suites. The US-0067 class alone takes 84 s.

**Options:** re-baseline the ACs; split suites or jobs; share launches across read-only tests.

**Recommendation:**
- Re-baseline AC-0335/0342/0348 to measured values plus headroom.
- Move the visionOS-compat suite out of the iPhone nightly job.

## 5. Minimum OS

Kept at iOS 17 / macOS 14 / watchOS 10 (spec §2). Only 6 dead availability checks existed, and all were removed.

**Recommendation:** confirm. Revisit when App Store Connect install-base data shows how many users run iOS 17/18.

## 6. Commit trailers

The repo asks for `Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>`. Of the 81 unpushed commits before Task 18, **41 carry `Claude Opus 5.5`** instead. They are interleaved with Sonnet-trailer commits between `692590b` and `d125523`:

`692590b 7fd2c6a 25f041c 9593fb7 ef180ca bdc53dc f785fed bde5f41 b5453d5 ac546a8 c57730b c421d16 6ffbccd 451c315 1842895 2a7db4f d17805c 8dfa5ed 8d03107 312f375 c239742 6db4d03 694e68f da3f403 5021c9d 7179c7b 6816c86 3de888d 2f0b379 1ab67aa bc66633 b8884f7 2740c27 1762890 b5d961e 3f99e35 11c1bf1 f81d302 a170c1f 3e26160 d125523`

(Computed read-only with `git log` over `origin/feat/enh-0028-0029-test-coverage..HEAD`.)

**Options:**
- **(a) Amend.** Run a rebase from `692590b^` that rewrites the trailers. **Cost:** every later SHA changes, including:
  - `aa3bb50`, `504306b`, `2bfb132`, `d38c0b7` and `80abbe8`;
  - the Task 18 docs commits.

  The SHAs cited in `docs/BUGS.md`, `docs/RELEASE_PLAN.md`, `docs/i18n/*` and the SDD ledger would then be stale and need a follow-up rewrite. It is safe only because nothing is pushed yet.
- **(b) Accept** the mixed trailers.

**Recommendation:** (b), accept. The trailer is attribution only. Rewriting 80+ commits to change it invalidates the cross-references this documentation depends on.

## 7. Push and hosted CI

Nothing has been pushed. The branch was **81 commits ahead** of `origin/feat/enh-0028-0029-test-coverage` before Task 18 (see the Task 18 report for the final count).

**Verified only locally or statically:**
- the CI matrix (Xcode 26 + latest);
- the Catalog gates job;
- the en+ar nightly;
- `pipefail`, the scheme un-skip and the simulator pick;
- the TC-0120 forced-failure summary;
- the TC-0121 snapshot duration and the TC-0122 wall-clock;
- simulator availability on `macos-15`.

**Recommendation:**
1. Decide item 6 first.
2. Push.
3. Trigger the nightly with `workflow_dispatch`.
4. Force one failure to check the summary.
5. Record the results in TC-0117–TC-0122 and BUG-0082.

## 8. iPhone Duo inner screen

Headless tooling cannot light the inner screen or the half-open posture: `simctl` has no posture command, and XCUITest has no hinge API. The simulator posture control in this tool was never granted.

**To verify:** run `bash scripts/duo-smoke.sh` interactively. It pauses between the closed, open and half-open phases so you can change posture, or set `DUO_POSTURE_CMD`. Phase open must pass `testDuoInnerScreenTwoPanels`, with no black bars and rotation checked. Also look at the widget and Live Activity on both screens.

**Optional:** the simulator tool suggests exporting Xcode's app-resizability skill:

```text
xcrun agent skills export --output-dir ~/.claude/skills
```

It opens Xcode, leaves it running, and saves all of Xcode's agent skills into the folder later Claude Code sessions load. It was **not** run, because it needs your explicit yes.

**Recommendation:** run `duo-smoke.sh` yourself once. The skill export is optional.

## 9. Native review and the report inbox

**Native reviewer.** `nativeReviewed` is empty, so Arabic stays Beta. The 15b review listed items it "could not judge" (`docs/i18n/ar-pilot/TRANSLATION_NOTES.md`):
- fiqh framing (15 Sha'ban, the Tashriq/Hajj exception, Tasu'a);
- the bare الجمهور on the watch;
- the Dynamic Island term;
- bidi on ar-SA/ar-AE devices;
- the compass abbreviations.

**Report inbox.** "Report a translation issue" opens `mailto:` to `TranslationReport.recipient` in `Packages/IqamahCore/Sources/IqamahCore/Services/TranslationReport.swift` (L7). Today that is a personal Gmail address. It is shipped in the binary and visible to every user who taps the link.

**Recommendation:**
- Switch the recipient to a dedicated support alias before any release.
- Recruit one Arabic native reviewer, for example from a mosque or community contact, to clear the "could not judge" list and record the review. Arabic can then drop Beta (AC-0448).

## 10. Older simulator runtimes

No iOS 26.x, 18 or 17 runtimes are installed, so "tested on 26.x" (AC-0413) is open. Disk is tight (about 96% used, 44 GiB free on the data volume, 2026-11-28).

**Command (needs approval and space):**

```text
xcodebuild -downloadPlatform iOS -buildVersion 26.5
```

**Recommendation:** approve one iOS 26.x runtime after freeing space. The deployment target (17.0) stays the floor.
