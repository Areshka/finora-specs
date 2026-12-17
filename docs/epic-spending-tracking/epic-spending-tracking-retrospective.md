---
epic: epic-spending-tracking
date: 2026-12-17
verdict: accepted-with-open-items
criteria: declared
headless: false
translated: true
---

# Retrospective: spending tracking

**Summary:** the epic is accepted with open items. No blocking product defects were found; on 2026-12-17 the owner confirmed the check on a real statement.

## Epic summary

Epic: [epic-spending-tracking](epic-spending-tracking.md).

| # | Story | Plans | Status |
|---|---|---|---|
| 1 | [Statement import](tickets/story-a-person-imports-a-bank-statement.md) | general, backend, frontend | `built` |
| 2 | [Correcting operations and categories](tickets/story-a-person-corrects-operations-and-categories.md) | backend, frontend | `built` |
| 3 | [Month dashboard](tickets/story-a-person-reads-the-month-on-a-dashboard.md) | backend, frontend | `built` |
| 4 | [Categories in a grid](tickets/story-a-person-manages-categories-in-a-grid.md) | backend, frontend | `done` |
| 5 | [Guest home page](tickets/story-a-guest-reads-what-finora-does.md) | backend, frontend | `built` |

By plan frontmatter there are no unfinished stories. The check was made by reading the folder: `tickets.py status` and `trace` fail with "both plans for ticket 5".

### Code ranges

| Repository | Range | Caveat |
|---|---|---|
| `finora-backend` | `e34d55c..05d7ca5` | includes profile commits (`f2d603a`, `27c9fb8`) from another epic |
| `finora-frontend` | `3a0daf0..ef6044d` | the same, plus a redesign, error pages and fixes outside the stories |

No separate range per story was established: plans have different or no `baseline_revision`, and story 4 went into the commit of story 3 (`b128056`, `641d36b`).

### State of the code repositories at the time of the retrospective (2026-12-17)

Remote branches were not updated (no `git fetch`), PR state on GitHub was not checked (no `gh`).

| Where | What is not committed or merged |
|---|---|
| `finora-backend` | `develop` clean, equal to `origin/develop` (`05d7ca5`). `main` — PR #1 only. The fix for F1 was made later, see A3. |
| `finora-frontend` | Branch `feat/guest-menu`: 2 commits (`61075a3`, `ef6044d`) pushed but not in `origin/develop`. |
| `finora-frontend` | Uncommitted: 12 files in `e2e/` and a new `e2e/helpers/test.ts`. |
| `finora-frontend` | Local `develop` is 2 commits behind `origin/develop`. `main` — PR #3. |
| `finora-specs` | `README.md` was committed during the run (`fdd5aca`, not by this session). |

So the `main` of both repositories has nothing of this epic.

### Evidence

- **Available:** the epic file, `tickets.toml`, stories, architectures, plans, `deferred-work.md`, `.memlog.md`, the statement format, git of both repositories.
- **Not available:** session logs (no analysis of "why a session went wrong"), run folders, CI results, a previous retrospective.

## Findings

### Behaviour

**F1. A statement row called "the same" disappears for good after the manual operation is deleted.** Medium. Fix now. **Owner decision (2026-12-17):** after the manual operation is deleted, the statement row is to be offered for import again.

- Reproduced on `05d7ca5`: manual expense → import of the same row answered "yes" (`saved: 0`) → delete the manual one → a new preview shows the row as already imported, the month has 0 operations.
- Cause: the row's key is written to `IgnoredSourceKey` ([confirm-import.use-case.ts](../../../finora-backend/src/use-cases/finance/confirm-import.use-case.ts)), and deleting the manual operation does not touch it ([delete-operation.use-case.ts](../../../finora-backend/src/use-cases/finance/delete-operation.use-case.ts)).
- An import where every row is "the same" does not appear in the list of imports, so there is nothing to cancel the answer with.
- No story described this case. Story 2 only said "uploading again does not ask again".
- Effect: an expense silently drops out of the month.

### Tests

**F2. On the committed `ef6044d`, 13 of 166 browser tests fail.** Medium. Fix now.

- Run: chromium and mobile-chrome, production build, separate containers. 11 failures in `account.spec.ts` (profile epic), 2 in `dashboard.spec.ts` (INV-2, INV-3 of this epic).
- The errors checked are test errors: during streamed rendering there is a hidden copy of the page, and a locator finds two elements.
- With the uncommitted `e2e/` changes: 164 pass, 2 fail. It is one test on two devices: the locator «Акаунт створено через Google» ("Account created through Google") in [account.spec.ts](../../../finora-frontend/e2e/tests/account.spec.ts) stayed outside `main`.

**F3. The frontend CI does not run e2e.** Medium. Fix now.

- [ci.yml](../../../finora-frontend/.github/workflows/ci.yml): `typecheck`, `lint`, `test:ci`, `build`.
- Effect: failures pile up, and plans carry them over as "old" (frontend plans of stories 2, 3, 4, 5).

### Reconciliation of specs with the implementation

**F4. The epic does not match what was built.** Low. Fix now (documents).

- REQ-02 requires redirecting a signed-in person from the home page to the dashboard. Story 5 replaced that, the epic file did not.
- Pages of 25 are in REQ-10 and REQ-23 of story 1, but not in the epic.
- The coverage matrix and Notes name three stories; `tickets.toml` has five.
- Story 2 still says the name and icon of a category cannot be changed and the colour is not chosen. Stories 3 and 4 changed that.

**F5. The home page shows the percentage of operations from statements, which the story does not have.** Low. Accept or add to the story. Seen on the built page: "1 328 · 92%".

### Deferred and still open

The three items of [deferred-work.md](deferred-work.md) present at the time were checked in code and are not done. Defer.

- **D1.** Errors of deleting an operation or category and of cancelling an import go to the default `handleApiError` (`features/{manage-operation,manage-category,cancel-import}/model`).
- **D2.** The number of operations in the delete-category dialog is parsed from the 409 text (`parseHeldOperations` in `entities/category/api/api.ts`).
- **D3.** The import date is formatted on the server without `timeZone` ([imports.tsx](../../../finora-frontend/src/views/imports/ui/imports.tsx)). The effect depends on the server's time zone; not checked.

### Process

**P1. The "one plan per repository" convention breaks `tickets.py`.** `status` and `trace` do not work for this folder. REQ coverage had to be checked by hand.

**P2. Stories 4 and 5 have no record of an independent review.** Their plans have no `Review Log`, `Review Triage Log` or `Code Review`. Stories 1–3 have one.

**P3. The plans of story 4 are a few lines each.** No `baseline_revision`, tasks or check matrix; status `done` instead of `built`.

**P4. Approval is not recorded everywhere.** Architectures 1–3 have `approved` in frontmatter. The stories and architectures 4 and 5 do not, so rule 2 of `AGENTS.md` cannot be checked from the files. Some changes of story 5 are marked "approved by the owner" in the plan.

### What worked

- 192 backend API tests pass on `05d7ca5`.
- Reviews found serious defects before commit: parsing a workbook without a memory bound (story 1), a race on deleting a category (story 2), a search text leak into the web server log (story 3).
- The old failures of `language`, `recovery`, `sign-in` did not reproduce in this run.

### Coverage of the analysis

The `bmad-review` skill and subagents were not run for the retrospective; the lenses were applied by hand and narrowly.

- **Read:** the backend finance use cases (import, operations, categories, month, dashboard), the logging interceptor.
- **Sampled only:** the frontend.
- **Not done:** a dependency graph (architecture delta), a full duplication map.
- **File size:** the largest use case is up to 201 lines, the largest views are `operations.tsx` 276 and `dashboard.tsx` 233 lines. No bloated classes seen.

## Behaviour check

Copies of `05d7ca5` and `ef6044d` in a temporary folder, separate Postgres, Redis and Mailpit, ports 3100 and 3101. The repositories and the app on 3000/3001 were not changed. The containers were removed afterwards.

| What | Result |
|---|---|
| Backend `jest` | 192/192 |
| Frontend `typecheck`, `lint`, `test:ci`, `build` | pass; 57 unit tests, 2 lint warnings |
| Playwright, chromium and mobile-chrome, `ef6044d` | 153 passed, 13 failed (F2) |
| The same with the uncommitted `e2e/` | 164 passed, 2 failed (F2) |
| ISR on a production build | after deleting 5 operations: `STALE` with old numbers, then `HIT` with new ones |
| Scenario F1 | reproduced by a temporary test in the copy |
| INV-4 | no test descriptions or amounts in the logs of the manual run; level `info`, so a weaker check than the API tests at `debug` |

Not checked: firefox, webkit, mobile-safari, a real phone, a real statement, link previews, the home page with the backend stopped.

## Previous retrospective

Nothing to check against: no epic has a retrospective file.

## Actions

| # | Action | Owner | Source |
|---|---|---|---|
| A1 | **Done** (owner's confirmation, 2026-12-17): the check on a real statement | Owner | Done when; stories 1 and 3 |
| A2 | On a phone add, change and delete an operation; check the dashboard | Owner | Done when; story 3 |
| A3 | Backend fixed on branch `fix/matched-row-returns` ([plan](plan-2-matched-row-returns.md)); reviewed, not committed | Owner, then `bmad-build` | F1 |
| A4 | Add the Google locator in `account.spec.ts`, commit the `e2e/` changes | `bmad-build` in the frontend | F2 |
| A5 | Add e2e to the frontend CI (with the backend and services) | `bmad-build` | F3 |
| A6 | Merge `feat/guest-menu` into `develop` | Owner | state of the repositories |
| A7 | Update the epic (REQ-02, pages, five stories) and mark the replaced rules of story 2; decide on F5 | Sofia (`bmad-agent-po`) | F4, F5 |
| A8 | Run `/bmad-code-review` on the changes of stories 4 and 5 | Owner runs it | P2 |
| A9 | Reconcile plan names with `tickets.py`, or update `AGENTS.md` that the tool is not used | Owner | P1 |
| A10 | Record `status` and `approved` in every story; `baseline_revision` in the plan; one commit per story | `AGENTS.md`, owner | P3, P4 |
| A11 | Before deploy: set up the production proxy logs without search terms | Owner | story 3, decision 9 (not closed in code review) |
| A12 | Before deploy: set `NEXT_PUBLIC_APP_URL`; after — check the preview (SEO-2) | Owner | story 5 |
| A13 | Look at the preview pictures in `public/static/og/` and check ISR by the steps of story 5 (checked on a copy, not yet by the owner) | Owner | story 5 |
| A14 | **Done** (2026-12-17): the untranslated documents and `docs/product.md` translated into English; before deploy check again | any specs session | `AGENTS.md`, rule 1 |
| A15 | Items D1–D3: API error codes, texts in both languages, the date's time zone | `bmad-build`, deferred | deferred-work |

## Decision records

Candidates, none approved or written (no `adr-*.md` was looked for outside this folder):

1. **Duplicates by `sourceKey` and the `IgnoredSourceKey` table** — Design Notes of the general plan of story 1 and the backend plan of story 2; `f4d6aa0`, `1b1175d`; REQ-13, REQ-05, REQ-18.
2. **Preview without server state** — Design Notes of the plan of story 1; `f4d6aa0`; REQ-12.
3. **Locking category rows instead of a 409 on the foreign key** — Implementation Notes of the backend plan of story 2; `1b1175d`; REQ-09.

## Acceptance verdict

**`accepted-with-open-items`.** The criteria are from the epic (`declared`).

| Done when | State |
|---|---|
| A real statement with all cards, without retyping | confirmed by the owner on 2026-12-17 |
| Uploading again adds nothing | tests pass; not separately confirmed on a real statement |
| Add, change, delete on a phone | phone emulation passes; a real phone not separately confirmed |
| Dashboard totals equal the sum of the list | API and e2e tests pass |
| A second account sees nothing | API tests pass |

The owner answered "Так, перевірено" (yes, checked) to the question about a real statement. No details (all cards, uploading again, comparison with Excel, phone) were given.

Open items: F1–F5, D1–D3, P1–P4 and actions A2–A13, A15.

## Open questions

- Did the check include uploading the statement again and a phone?
- Were stories 4 and 5 reviewed without a record in the plan?

## Assumptions

The run was started from another session; there were no confirmations from the owner during the analysis. The owner confirmed the check on a real statement after the report.

- The epic was taken as finished by plan statuses, since `tickets.py` does not work.
- The owner was not asked about concerns before the analysis; no team discussion was held.
- All actions and decision records are proposals.
