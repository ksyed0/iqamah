# ID Registry

Single source of truth for the next available ID in each artefact sequence. Update immediately whenever a new artefact is created.

---

## Current ID Sequences

| **Sequence** | **Next Available ID** | **Last Assigned** |
|--------------|-----------------------|-------------------|
| EPIC         | EPIC-0020             | EPIC-0019         |
| US           | US-0089               | US-0088           |
| TASK         | TASK-0001             | None              |
| AC           | AC-0460               | AC-0459           |
| TC           | TC-0154               | TC-0153           |
| BUG          | BUG-0087              | BUG-0086          |
| ENH          | ENH-0030              | ENH-0029          |

---

## Rules

- **Always consult this file** before creating any new artefact
- **Update immediately** after assigning a new ID
- **IDs are permanent** — never reused, even if artefact is retired
- **Retired artefacts** are marked `Status: Retired`, not deleted
- **Cross-references** must use full ID format (e.g., US-0003)

---

**Last Updated:** 2026-11-28 (whole-branch review fix wave — BUG-0086 registered: English-only adhaan names, error messages and pill VoiceOver labels under Arabic). Earlier: (Task 18 — assigned EPIC-0019 Localisation, latest-SDK support and adaptive layout; US-0081–US-0088; AC-0408–AC-0459; TC-0139–TC-0153 in TEST_CASES.md; BUG-0073–BUG-0085 in BUGS.md). Earlier the same day: (Task 18 step 1 — registry corrected: the EPIC row was stale, EPIC-0018 already existed, so next EPIC is EPIC-0019. US/AC/TC/BUG/ENH rows re-verified by scanning RELEASE_PLAN.md, TEST_CASES.md, BUGS.md and ENHANCEMENTS.md: highest in use were US-0080, AC-0407, TC-0138, BUG-0072 (Task 17), ENH-0029 — rows were already correct). Previous: 2026-11-27 (docs reconciliation — EPIC-0018 / US-0076–0080 / AC-0383–0407 now formally defined in RELEASE_PLAN.md; no new IDs assigned). Previous: 2026-07-24 (US-0045 Live Activity auto-start — implementation complete. TC-0030–TC-0035 updated, TC-0138 added for BGTask simulation path. Unit test coverage limited to existing PrayerCalculatorTests; ActivityKit/BGTaskScheduler not mockable.)
