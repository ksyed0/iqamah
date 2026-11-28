# ID Registry

Single source of truth for the next available ID in each artefact sequence. Update immediately whenever a new artefact is created.

---

## Current ID Sequences

| **Sequence** | **Next Available ID** | **Last Assigned** |
|--------------|-----------------------|-------------------|
| EPIC         | EPIC-0019             | EPIC-0018         |
| US           | US-0081               | US-0080           |
| TASK         | TASK-0001             | None              |
| AC           | AC-0408               | AC-0407           |
| TC           | TC-0139               | TC-0138           |
| BUG          | BUG-0073              | BUG-0072          |
| ENH          | ENH-0030              | ENH-0029          |

---

## Rules

- **Always consult this file** before creating any new artefact
- **Update immediately** after assigning a new ID
- **IDs are permanent** — never reused, even if artefact is retired
- **Retired artefacts** are marked `Status: Retired`, not deleted
- **Cross-references** must use full ID format (e.g., US-0003)

---

**Last Updated:** 2026-11-28 (Task 18 step 1 — registry corrected: the EPIC row was stale, EPIC-0018 already existed, so next EPIC is EPIC-0019. US/AC/TC/BUG/ENH rows re-verified by scanning RELEASE_PLAN.md, TEST_CASES.md, BUGS.md and ENHANCEMENTS.md: highest in use were US-0080, AC-0407, TC-0138, BUG-0072 (Task 17), ENH-0029 — rows were already correct). Previous: 2026-11-27 (docs reconciliation — EPIC-0018 / US-0076–0080 / AC-0383–0407 now formally defined in RELEASE_PLAN.md; no new IDs assigned). Previous: 2026-07-24 (US-0045 Live Activity auto-start — implementation complete. TC-0030–TC-0035 updated, TC-0138 added for BGTask simulation path. Unit test coverage limited to existing PrayerCalculatorTests; ActivityKit/BGTaskScheduler not mockable.)
