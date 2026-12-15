---
title: 'Frontend: manual operations, categories, the match question and the list of imports'
type: feature
ticket: '2'
repo: finora-frontend
after: story-a-person-corrects-operations-and-categories-backend-plan.md
created: '2026-12-15'
status: built
baseline_revision: cb9e0ea8b7c014ea6dcec987ce42e3a80498cd99
translated: true
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
context:
  - docs/epic-spending-tracking/tickets/story-a-person-corrects-operations-and-categories.md
  - docs/epic-spending-tracking/tickets/story-a-person-corrects-operations-and-categories-architecture.md
  - docs/epic-spending-tracking/tickets/story-a-person-imports-a-bank-statement-frontend-plan.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Touches:** REQ-03, REQ-04, REQ-05, REQ-07, REQ-08, REQ-09, REQ-18, REQ-19, INV-2, INV-3.

**Problem:** the web app has no adding, changing and deleting of operations, no management of categories, no question about a match with a manual operation and no cancelling of an import.

**Approach:** by the approved architecture. Reading stays on the server in `page.tsx` without `useQuery`; actions are `useMutation` and `router.refresh()`. New pages "Categories" and "Imports", a form and a menu in the rows of the month list, the match question in the import review. Built from the backend's `openapi.json`.

## Limits

**Always:** reading on the server, data as props; `'use client'` as low as possible; `FormattedMessage` by default. Texts in uk and en; category names are not translated. No horizontal scroll on a phone (INV-3). Deleting and cancelling only after a confirmation. The answer to a match is required before saving.

**Never:** `useQuery` for reading; a store; API changes; renaming and ordering categories; search and filters.

## Case matrix

| ID | Scenario | Expected |
|----|----------|-----------|
| REQ-03 | "Add an operation": an expense with a category; an income without one | The operation in the list of its month |
| REQ-03 | An expense without a category; amount `0` | An error next to the field, nothing saved |
| REQ-04 | "Change" a manual and an imported one | The list shows the new values |
| REQ-04 | A transfer | The type cannot be changed; date, amount, description can |
| REQ-05 | "Delete" → confirm; cancel the dialog | The operation disappears; without a confirmation nothing |
| REQ-05 | Delete the last operation of a page | The previous page is shown |
| REQ-07 | Add a category; a duplicate | It appears; a message about the duplicate |
| REQ-08, REQ-09 | Delete an empty one; delete a used one | It disappears; the dialog asks for another category and shows the number of operations |
| REQ-18 | A review with a matching row | The manual operation and the question "Yes / No" are shown; without an answer saving is stopped and the page of the first such row opens |
| REQ-18 | "Yes" / "No" | One / two operations stay |
| REQ-19 | The imports page: cancel | A confirmation; the import disappears from the list, its operations are not in the month |
| INV-2, INV-3 | English on a narrow screen | Translated, no horizontal scroll |

</frozen-after-approval>

## Code Map

Frontend `../finora-frontend` (a new branch from `origin/develop`; `next-env.d.ts` is changed by the owner — do not touch):
- `src/shared/services/api/api-types.ts` — only `pnpm generate:api-types` from the new `openapi.json`
- `app/[locale]/(app)/(finance)/` — new `categories/page.tsx` (+`loading.tsx`) and `imports/page.tsx` (+`loading.tsx`); the model is `operations/page.tsx`
- `src/entities/{operation,category}` — types and API calls; a new `entities/import`
- `src/features/` — new `manage-operation` (form, menu, deleting), `manage-category`, `cancel-import`; `import-statement` changes (the match question, `sameAsOperationId`, answers by the number in the full list)
- `src/views/operations`, new `views/categories`, `views/imports`
- `src/widgets/layouts/main/config/navigation.ts` — "Categories", "Imports"
- `src/shared/components/ui/` — check the existing sheet/dialog, form, menu; `sheet.tsx`
- `src/application/locales/` — uk and en; `e2e/tests/` — new scenarios beside `import.spec.ts`, `e2e/helpers/statement.ts`; the skills `fe-architecture`, `fe-api`, `fe-intl`, `fe-ui-styling`

## Tasks

- [x] `api-types.ts` — `pnpm generate:api-types`
- [x] `entities` — types and API calls (operations, categories, imports)
- [x] `features/manage-operation` — the add and change form (a sheet on a phone, a dialog on a computer), the menu "Change" / "Delete", a confirmation dialog; `useMutation` and `router.refresh()`
- [x] `views/operations` — the button "Add an operation" and the menu in the rows
- [x] `categories/page.tsx` and `views/categories` — list, adding, deleting; a dialog to choose another category with the number of operations
- [x] `imports/page.tsx` and `views/imports` — the list and "Cancel" with a confirmation
- [x] `features/import-statement` — `possibleMatch`, the question "Yes / No", answers by the number in the full list, stopping the save with a jump to the page of the first row without an answer, `sameAsOperationId`
- [x] Navigation, `locales` (uk and en), API errors (409, 422) next to the field or in a dialog
- [x] e2e: the rows of the matrix; a statement with a matching row (made up); both languages, a phone; the existing tests of story 1 pass

**Acceptance criteria:**
- REQ-03: WHEN a person submits a valid expense, the web app shall show it in the list of its month.
- REQ-09: WHEN a person deletes a category that has operations, the web app shall ask for another category and show how many operations move.
- REQ-18: WHEN an uploaded row matches a manual operation, the web app shall ask whether they are the same and stop saving until it is answered.
- REQ-19: WHEN a person confirms cancelling an import, the web app shall remove it from the list and its operations from the month.
- INV-3: WHILE the screen is phone-sized, every new page, form and dialog shall work without horizontal page scroll.

## Implementation Notes

Added after the review at the owner's request (beyond the original plan; the behaviour is written in the story and the architecture):
- The date field of the operation form is `shared/components/ui/date-picker.tsx` (Popover + the shared Calendar) with a story, instead of `type="date"`.
- Success toasts: add/change/delete an operation, add/delete a category, cancel an import.
- The "Difference" card of the month in `views/operations`.
- Choosing a month and a year in `month-switcher.tsx` (a popover with two `Select`s).
- The category icon (the changes to the story and the architecture are approved): a choice in the add form (`ToggleGroup`, part of the set behind "Show more"), `getCategoryIcon` takes `icon` from the API or picks by name; icons on the categories page and in the operation badge; `api-types.ts` regenerated; an e2e test for the icon.
- The session from the server in `SessionProvider`, the colours of the cards, the list and the categories, updated skeletons — at the owner's request.
- Built on the branch `feat/correct-operations-and-categories` (from `origin/develop`, `cb9e0ea`), committed as `ec95465`.
- The full `pnpm e2e` on chromium and mobile-chrome: 95 passed, 22 skipped (Google), 3 failed — the known old ones on mobile-chrome.

## Plan Change Log

## Review Log

## Review Triage Log

| Finding | Verdict | Route | Evidence |
|---|---|---|---|
| All answers "Yes" → the save button is disabled | high | patch (fixed) | `disabled={!added}` did not count the rows with "Yes"; now `toSave` |
| Focus on "Yes" after "No" without a category | medium | patch (fixed) | focus on `match-yes` only without an answer |
| `maxLength` 600 against 500 | low | patch (fixed) | changed to 500 |
| An answer erases the row's mark | low | rejected | `save()` marks it again; only UX |
| Errors of deleting/cancelling are not translated, a 404 leaves a stale list | medium | defer | the default `handleApiError`; a separate change |
| The count is parsed from the English text of the 409; an empty choice with a single category | medium | defer | works with the current backend; needs an error code in the API |
| The import date without `timeZone` on the server | low | defer | check whether it is needed |
| A remount of the form because of `useBreakpoint` | maybe-false | rejected | the form is mounted only when open; e2e passes |
| `MonthSwitcher` moved | low | rejected | cosmetic |

## Verification

**Commands:**
- frontend `pnpm typecheck && pnpm lint && pnpm test && pnpm build && pnpm e2e` — expected: passes (three known old mobile-chrome failures: language, recovery, sign-in; they fail on a clean `develop` too)

**Manual checks:**
- None; the check on a real statement stays in story 1. Ports 3000, 3001, 5432, 6379 are taken by something else: do the build and e2e in a copy of the repositories on temporary containers.
