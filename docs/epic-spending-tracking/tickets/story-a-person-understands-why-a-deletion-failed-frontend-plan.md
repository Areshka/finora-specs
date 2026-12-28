---
title: 'Frontend: a person understands why a deletion failed'
type: feature
ticket: '6'
repo: finora-frontend
created: '2026-12-28'
status: built
translated: true
baseline_revision: 'a404f5b15215c1ee6455a0b350c7151f5dd7d82c'
route: full
route_source: auto
risk: low
review: quick
review_source: pinned
lenses_ran: [quick, practice-fit]
review_loop_iteration: 0
context:
  - docs/epic-spending-tracking/tickets/story-a-person-understands-why-a-deletion-failed.md
  - docs/epic-spending-tracking/tickets/story-a-person-understands-why-a-deletion-failed-architecture.md
  - ../finora-frontend/AGENTS.md
  - ../finora-frontend/.agents/skills/fe-architecture/SKILL.md
  - ../finora-frontend/.agents/skills/fe-coding-standards/SKILL.md
  - ../finora-frontend/.agents/skills/fe-api/SKILL.md
  - ../finora-frontend/.agents/skills/fe-ui-styling/SKILL.md
  - ../finora-frontend/.agents/skills/fe-intl/SKILL.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** REQ-05, REQ-08, REQ-09, REQ-19, INV-1, INV-2, INV-3, INV-4

**Problem:** a failed deletion of an operation or a category, or a failed import cancellation, shows an English "Error", and an already deleted record stays on screen. The frontend reads the number of operations of a category from English text.

**Approach:** per sections 1 and 3 of the approved architecture. The reason is determined by the status and fields of the response; "already deleted" is an `info` toast after the dialog closes, the rest is text in the dialog itself.

## Boundaries & Constraints

**Always:**
- INV-1: a foreign and a missing record are shown the same way.
- INV-2: all texts in Ukrainian and English; the `error` text from the server is not shown in these actions.
- INV-3: everything fits at 360px, a screen reader announces the message.
- INV-4: nothing is added to the logs.
- The chosen category is kept after a failure; the text in the dialog disappears when a new attempt starts.

**Never:** change `handleApiError`, successful flows and their texts, or the forms for adding and changing; make a shared delete dialog, a store, `useQuery`, new slices or routes; commit.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| DEL-1 | The operation is already gone | 404 | Dialog closed, `info` toast, `onDeleted()` refreshes the list and totals | – |
| DEL-2 | The category is already gone | 404 | `info` toast, go to `/categories`, the grid without it | – |
| DEL-3, DEL-4 | The import is already gone | 404 | Dialog closed, `info` toast, list refreshed | – |
| DEL-5, DEL-6 | The category holds operations | 409 with `operations` | The number and a choice of another category, without error text | 409 without `operations` is a failure |
| DEL-7 | The chosen category is gone | 422 with `errors.moveTo` | The dialog explains, the choice is empty, the refused category is not in it, list refreshed | – |
| DEL-8 | Nowhere to move | 409 with `operations`, no other categories (including after DEL-7) | An explanation and a link to `/categories/new`, without a choice or a delete button | – |
| DEL-9 | No connection | The request did not arrive, the browser is offline | Failure text, dialog open, a retry after the connection returns succeeds | The request does not wait in a queue and does not run by itself |
| DEL-10 | Server error | 500, including without JSON | Same as DEL-9 | – |
| – | Too many requests | 429 | The existing translation `api.tooManyRequests` in the dialog | – |

</frozen-after-approval>

## Code Map

Paths from `../finora-frontend/`.

- `src/shared/services/api/error.ts` -- `ApiError`; `middleware.ts` creates it at the end of `onResponse`, where `response.status` is available. Do not change the `error` field.
- `src/shared/services/error/index.ts` -- the export of the recognition function is added here.
- `src/entities/category/api/api.ts` -- remove `parseHeldOperations` and `HOLDS`; the only consumer is `delete-category.ts`.
- `src/features/manage-operation/model/delete-operation.ts`, `ui/operation-menu.tsx` (`DeleteOperation`) -- the refresh comes from the existing `onDeleted` of the context.
- `src/features/cancel-import/model/cancel-import.ts`, `ui/cancel-import-button.tsx`.
- `src/features/manage-category/model/delete-category.ts`, `ui/delete-category-button.tsx` -- `held`, `moveTo`, `others`.
- `src/shared/components/ui/toast.tsx` -- fixed width `w-[376px]`; the `info` variant already exists.
- `src/shared/components/primitives/link-base.tsx`, `ui/link.tsx` -- links add the language themselves.
- `src/shared/providers/*` (`ReactQueryProvider`) -- `networkMode` is not set: offline a mutation pauses and runs by itself once the connection returns. Do not change globally.
- `src/shared/services/intl/validation-messages.ts` -- the source of `api.tooManyRequests`; id and `defaultMessage` must match.
- `e2e/tests/corrections.spec.ts` -- helpers `signedIn`, `addOperation`, `menu`, `upload`, `fitsTheScreen`; `e2e/helpers/auth.ts` -- `readSession`.

## Tasks & Acceptance

**Execution:**
- [x] `src/shared/services/api/api-types.ts` -- `pnpm generate:api-types` (`fe-api`) -- the 409 of category deletion has `operations`
- [x] `src/shared/services/api/error.ts`, `middleware.ts` -- `ApiError` gets `status` and an optional `operations` (`fe-api`) -- recognition without text
- [x] `src/entities/category/api/api.ts` -- remove `parseHeldOperations` (`fe-architecture`)
- [x] `src/shared/services/error/get-failure-reason.ts`, `index.ts` -- a function without React: error → `missing`, `too-many-requests` or `failure` (`fe-api`)
- [x] `src/shared/components/common/dialog-error.tsx` and a story -- text in a dialog with `role="alert"`; for `too-many-requests` shows the shared text, otherwise `children` (`fe-ui-styling`)
- [x] `src/shared/components/ui/toast.tsx` -- limit the width to the screen (`fe-ui-styling`) -- 376px does not fit at 360px
- [x] `src/features/manage-operation`, `src/features/cancel-import` (`model`, `ui`) -- 404, failure and 429 per the matrix; `networkMode: 'always'` (`fe-api`)
- [x] `src/features/manage-category` (`model`, `ui`) -- the same, plus 409, 422 and the "nowhere to move" state (`fe-api`, `fe-ui-styling`)
- [x] `src/application/locales` -- `pnpm translations`, Ukrainian texts through `newTranslations.json` (`fe-intl`)
- [x] `src/shared/services/error/get-failure-reason.test.ts`, `src/shared/services/api/middleware.test.ts` -- 404, 409, 422, 429, 500, non-JSON, dropped connection; `status` and `operations` in `ApiError`
- [x] `e2e/tests/corrections.spec.ts` -- DEL-1 – DEL-10 (DEL-4 and DEL-6 too), 429, English, 360px

**Acceptance Criteria:**
- REQ-09: IF the `error` text of a 409 response is different, THEN the category dialog shows the same number of operations.
- REQ-09: IF the category for the move is already gone, THEN no operation changes its category.
- INV-2: IF an action failed on a Ukrainian page, THEN the dialog and toast have no English words.
- INV-3: IF a message is shown on a 360px screen, THEN it fits and causes no horizontal scrolling.

## Implementation Notes

- A message has the background `bg-destructive` and `text-destructive-foreground`: `text-destructive` alone reads poorly in the dark theme.
- `aria-live="polite"` on the description of the category dialog: a 409 response changes only this text, and without it a screen reader would stay silent (INV-3).
- The 409 branch refreshes the list of categories. Until it arrives, the dialog may show "nowhere to move" for a moment.
- Verified on 2026-12-28 against the backend from `feat/deletion-reasons`: types, lint, 72 unit tests, build, all e2e. No commits: the owner asked for that.

## Plan Change Log

## Review Triage Log

2026-12-28, pass 1 (`quick`, `practice-fit`): high 0, medium 2, low 7, false 1, maybe-false 0.

| Finding | Verdict | Decision and evidence |
|---|---|---|
| The "nowhere to move" state is wrong when the page is stale | medium | patch: the 409 branch did not refresh the list; added `router.refresh()` and a test |
| No test of a successful category deletion after a failure (DEL-9, DEL-10) | medium | patch: only 409 and 422 followed a failure |
| The "request does not run by itself" check could miss the request | low | patch: the counter was read after the connection returned |
| `english` without a prefix in the new test block | low | patch |
| A `.catch` chain in `middleware.test.ts` | low | patch |
| Contrast of the `info` toast in the light theme 3.7:1 | low | defer: calculated from tokens; the shared tokens and `opacity-90` are older than this change |
| `operations` in the shared `ApiError` | low | rejected: decided so in the approved architecture, section 3 |
| `common.deleteFailed` and `api.tooManyRequests` declared twice | low | rejected: same id and text, `common.cancel` repeats the same way; the fix adds a shared module |
| No explicit return types in new functions | low | rejected: the types are inferred, existing code is written the same way |
| Toast outside `handleApiError` | false | "already deleted" is not an API error but a calm message per the architecture; the reason comes from the shared function in `shared/services/error` |

Found outside the review by the implementer, reproduced with a temporary test: after the session is checked offline, next-auth keeps `session = null`, and a retry gives 401 until the page is reloaded. Defer: the `SessionProvider` flaw is older than this change and affects all writes.

## Design Notes

- The dialog remembers refused categories itself and removes them from `others`; the current choice is derived from this list, so it clears without an effect.
- "Nowhere to move" is a derived state: `held !== null` and an empty list, not a separate API response. It takes priority over the text about a missing category.
- The dialog closes first, then the toast is shown: otherwise the modal dialog hides it from a screen reader.
- `networkMode: 'always'` only on the three mutations: otherwise DEL-9 gives an endless wait and a deletion without the person's knowledge after the connection returns.

## Verification

**Commands** (in `finora-frontend`):
- `pnpm typecheck && pnpm lint && pnpm test:ci && pnpm build` -- expected: no errors
- `pnpm e2e corrections` against the backend from branch `feat/deletion-reasons` with a temporary database, Redis and Mailpit -- expected: all tests pass
- `git diff --stat` -- expected: only files from this plan
