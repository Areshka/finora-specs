---
title: 'Backend: manual operations, categories, a match with a manual one and cancelling an import'
type: feature
ticket: '2'
repo: finora-backend
created: '2026-12-15'
status: built
translated: true
baseline_revision: '8d34f82996e06c4f82d4a3b9d8189e31960695c7'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
context:
  - docs/epic-spending-tracking/tickets/story-a-person-corrects-operations-and-categories.md
  - docs/epic-spending-tracking/tickets/story-a-person-corrects-operations-and-categories-architecture.md
  - docs/epic-spending-tracking/tickets/story-a-person-imports-a-bank-statement-architecture.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Touches:** REQ-03, REQ-04, REQ-05, REQ-07, REQ-08, REQ-09, REQ-18, REQ-19, INV-1, INV-4.

**Problem:** a person cannot add, change or delete an operation, manage categories, answer a match with a manual operation or cancel an import.

**Approach:** by the approved architecture: optional `sourceKey` and `importId`, the table `IgnoredSourceKey`, new endpoints for operations, categories and imports, `possibleMatch` in `preview` and `sameAsOperationId` in `imports`. The import of story 1 that is already built does not break.

## Limits

**Always:** foreign data never gets into a response and is never changed, a foreign `id` is 404 (INV-1). Deleting and cancelling are one transaction; those that touch keys take `FOR NO KEY UPDATE` on the account row, like the import confirmation. The logs have no amounts, descriptions, category names or card numbers (INV-4). `sourceKey` never changes.

**Never:** renaming and ordering categories; batch operations; restoring the deleted; search and filters; changing the shape of the existing `preview`/`imports` responses beyond the added fields.

## Case matrix

The rows of the story matrix, all with the same "expected". The API tests check each one; the browser rows (INV-2, INV-3) are in the frontend plan.

| ID | Scenario | Expected |
|----|----------|-----------|
| REQ-03 | A cash expense, an income without a category | Saved in the month of the date |
| REQ-03 | An expense without a category; amount `0`, `-5`; amount over the limit; date outside 2000–2100; description over 500 | 422, nothing saved |
| REQ-04 | Changing a manual and an imported one | New values; an imported one is not duplicated by uploading again |
| REQ-04 | Expense ↔ income | The category is cleared / required |
| REQ-04 | A date in another month; the time of day of an imported one is kept | The operation is in the new month |
| REQ-04 | A transfer: change the type | 422; date, amount, description can be changed |
| REQ-05 | Deleting; deleting an imported one and uploading again | Gone; does not come back |
| REQ-07 | A new category; a duplicate regardless of case and spaces; empty; over 100 | Created; 409; 422; 422 |
| REQ-08 | Deleting an empty one | Gone |
| REQ-09 | A used one without `moveTo` | 409 with the number of operations |
| REQ-09 | A used one with `moveTo` | The operations and remembered payees move |
| REQ-09 | `moveTo` is the same or a foreign category | 422 / 404, nothing changed |
| REQ-18 | A match: the same type and amount, ±2 days | `preview` gives `possibleMatch`; 3 days or another amount — no |
| REQ-18 | Two manual ones and one row | One suggestion; the other is free |
| REQ-18 | `sameAsOperationId` | The row is not saved, the key is ignored; uploading again does not ask |
| REQ-18 | `sameAsOperationId` invalid (foreign, not manual, not a match, twice) | 409, nothing saved |
| REQ-19 | Cancelling one of two imports | Only its operations disappear; manual ones stay |
| REQ-19 | Cancelling and uploading again | The operations appear again |
| REQ-19 | The list of imports | Date and count; a cancelled one disappears; up to 100 |
| INV-1 | A second account: change, delete, cancel by foreign `id`s | 404, nothing changed |
| INV-4 | The new routes at `LOG_LEVEL=debug` | The logs have no amounts, descriptions, category names, cards |

</frozen-after-approval>

## Code Map

Backend `../finora-backend` (a new branch from `origin/develop`):
- `prisma/schema/operation.prisma` — `sourceKey`, `importId` optional; a new model `IgnoredSourceKey`; a new migration (also `CREATE UNIQUE INDEX … (userId, lower(name))` on `categories`)
- `src/use-cases/finance/` — new `create-operation`, `update-operation`, `delete-operation`, `create-category`, `delete-category`, `list-imports`, `cancel-import`; changed `preview-import.use-case.ts` (matches, ignored keys), `confirm-import.use-case.ts` (`sameAsOperationId`, ignored keys), `operation-rules.ts`, `saved-operations.ts`, `category.service.ts`, `finance.module.ts`
- `src/presentation/controllers/{operation,category,import}.controller.ts`, `src/presentation/dto/` — new DTOs and `@SensitiveData()`
- `test/finance.spec.ts` (or new files beside it); `openapi.json` — `pnpm generate:openapi`

## Tasks

- [x] Schema and migration: `sourceKey`/`importId` optional, `IgnoredSourceKey`, a unique index on `lower(name)`; check that the existing queries (duplicates, `list-operations`) work with `NULL`
- [x] Operations: `POST`, `PUT`, `DELETE`; the rules of amount, date, description, type, transfer; deleting an imported one adds a key to `IgnoredSourceKey` under the account lock
- [x] Categories: `POST` (trimming, case, 1–100), `DELETE` with `moveTo`, moving the operations and `PayeeCategory`, 409 with the count, 409 on the foreign key race
- [x] Category icon (added after the changes to the story were approved): `Category.icon` (optional), a migration, the set of keys in `category-icons.ts`, `icon` in `POST` and the responses, 422 for an unknown key; `pnpm generate:openapi`; tests
- [x] Imports: `GET /imports` (grouping by `importId`, up to 100), `DELETE /imports/{id}` (404 for a foreign or already cancelled one)
- [x] `preview-import`: the duplicate count with ignored keys; `possibleMatch` (type, amount, ±2 days by calendar date, greedy from the nearest, one manual one to one row, no transfers)
- [x] `confirm-import`: `sameAsOperationId` with a second check (409), the key in `IgnoredSourceKey`, the row is not saved; duplicates with ignored ones
- [x] DTOs and controllers; `pnpm generate:openapi`
- [x] Tests: every row of the matrix; the log test (INV-4) with the new routes; the existing tests of story 1 pass unchanged

**Acceptance criteria:**
- REQ-03: WHEN a person submits a date, amount and a category for an expense, the API shall save the operation in the month of that date.
- REQ-09: IF the deleted category has operations and no other category is given, THEN the API shall refuse and name how many operations it holds.
- REQ-18: WHEN an uploaded row matches a manual operation and the person says they are the same, the API shall keep only the manual operation and not ask again on the next upload.
- REQ-19: WHEN a person cancels an import, the API shall remove every operation of that import and no manual one.
- INV-1: WHEN another account uses the identifiers of the first account, the API shall refuse and change nothing.
- INV-4: WHEN the journeys run at `LOG_LEVEL=debug`, the logs shall contain no amount, description, category name or card number.

## Implementation Notes

- Built on the branch `feat/correct-operations-and-categories` (from `origin/develop`, `8d34f82`), committed as `1b1175d`.
- Checked: backend 142 API tests (107 before, 35 new in `test/corrections.spec.ts`), `typecheck`, `lint` (no warnings), `build`, `generate:openapi` — all pass; run on temporary containers.
- The race "an operation is added while its category is deleted": the foreign key `operations_categoryId_fkey` has `ON DELETE SET NULL`, so the error `P2003` does not occur, and the operation would silently be left without a category. Instead of "409, try again" the category is taken by a row lock: saving an operation, changing one and confirming an import take `FOR SHARE`, deleting a category takes `FOR UPDATE`. The deletion waits for the write, and a write into an already deleted category gets 422 "Unknown category". The architecture says 409 here and is clarified by this; the behaviour for the person is the same (nothing is lost).
- `OperationResponse.categoryId` in `openapi.json` was generated as an array of strings; fixed with `ApiProperty({ type: String, nullable: true })` — now `["string","null"]`, like in the month list.
- `alreadyImported` in the `imports` response does not count the rows named "same" as a manual one: they are neither saved nor imported earlier.
- `PUT /operations/{id}` takes the same account lock as the import confirmation, so that `sameAsOperationId` is not checked against an operation that is being changed right now.
- The log test (INV-4): the number `7351` is searched only as a separate word; before, it accidentally matched inside the random hexadecimal request identifiers and the test sometimes failed.

## Plan Change Log

## Review Log

- medium / patch — the race of deleting a category would leave an operation without a category (the key is `ON DELETE SET NULL`), the test did not check it: row locks on the categories, the test checks that every operation has the category it was moved to.
- medium / patch — `categoryId` of the `POST`/`PUT` response in `openapi.json` was an array: fixed.
- low / patch — the log test still printed debugging values: removed.
- low / patch — `alreadyImported` counted the "same" rows: fixed together with a test.
- low / patch — `PUT` did not take the account lock: it does now.
- low / patch — the test "up to 100 imports" did not check that they are the newest: it does now.
- rejected — a missing test for a second change of the date of an imported operation and for moving a category without remembered payees: the first change already checks the time of day, the second case changes no branch of the code.

## Design Notes

- The list of imports is taken by grouping on `importId`, there is no imports table: a cancelled import disappears by itself.
- `IgnoredSourceKey` is one table for two reasons (deleting, "same"): for the duplicate count there is no difference.
- The frontend plan depends on the new `openapi.json`: this plan is built first.

## Verification

**Commands:**
- backend `pnpm docker:deps && pnpm db:migrate && pnpm typecheck && pnpm lint && pnpm build && pnpm test && pnpm generate:openapi` — expected: passes

**Manual checks:**
- None; the check on a real statement stays in story 1. Ports 3000, 3001, 5432, 6379 are taken by something else: do the check in a copy of the repository on temporary containers.
