---
title: 'Architecture: a person corrects operations and categories'
type: architecture
ticket: '2'
story: story-a-person-corrects-operations-and-categories.md
status: approved
approved: '2026-12-15'
translated: true
created: '2026-12-15'
---

# Architecture: a person corrects operations and categories

Decisions that both repositories depend on. The behaviour is described in the [story](story-a-person-corrects-operations-and-categories.md), not here. The base is the architecture of story 1: [story-a-person-imports-a-bank-statement-architecture.md](story-a-person-imports-a-bank-statement-architecture.md). Only what changes is described here.

Status: **approved by the owner on 2026-12-15** together with the story; the three open questions of section 4 are taken as proposed.

**The change of 2026-12-17 is approved by the owner:** `IgnoredSourceKey.manualOperationId` (decision 5 of the story).

## 1. Shared

### Data

| Change | Why |
|---|---|
| `Operation.sourceKey` and `Operation.importId` become optional | a manual operation has neither a key nor an import; the mark "imported" is `importId IS NOT NULL` |
| A new table `IgnoredSourceKey`: `id`, `userId`, `sourceKey`, `createdAt`, an optional `manualOperationId` (a foreign key to `Operation`, `ON DELETE CASCADE`); index `(userId, sourceKey)` | keys that the statement no longer adds: a deleted imported operation (decision 4) and a row named "same" as a manual one (REQ-18) |
| `Category.icon`: an optional string, the key of an icon from a fixed set | the chosen icon; `NULL` — the icon by name (the starting and earlier added categories stay as they are) |
| A unique index `(userId, lower(name))` on categories | a category name is not repeated regardless of case; written as an SQL migration, because Prisma cannot express it |

The list of imports needs no table of its own: it is selected from the operations by grouping on `importId` (the date is the earliest `createdAt`, plus the count). A cancelled import disappears by itself, because there are no operations left.

### Endpoints

| Method and path | Purpose |
|---|---|
| `POST /api/v1/operations` | a manual operation: date, type (`EXPENSE` or `INCOME`), positive amount, category (for an expense only), optional description |
| `PUT /api/v1/operations/{id}` | replaces the values of an operation (REQ-04) |
| `DELETE /api/v1/operations/{id}` | deletes; if the operation is imported, adds its key to `IgnoredSourceKey` |
| `POST /api/v1/categories` | a new category by name and an optional icon |
| `DELETE /api/v1/categories/{id}?moveTo={id}` | without operations — deletes; with operations and no `moveTo` — 409 with the number of operations; with `moveTo` — moves and deletes |
| `GET /api/v1/imports` | the account's imports, newest first, up to 100: `id`, date, number of operations |
| `DELETE /api/v1/imports/{id}` | deletes all operations of this import |
| `POST /api/v1/imports/preview` | (changed) a row may additionally have `possibleMatch` — the candidate manual operation |
| `POST /api/v1/imports` | (changed) a row may have `sameAsOperationId` |

All of them are behind `AccessTokenGuard` and `ConfirmedEmailGuard`. A foreign or missing `id` is 404, not 403: a foreign identifier reveals nothing (INV-1). The shape of requests and responses belongs to the backend DTOs (`openapi.json`). If a row of the month list has no `id` and `categoryId` yet, the DTO adds them.

### Rules

- **Manual operation.** A date without time (time of day 00:00), a strictly positive amount not greater than `999 999 999 999.99`, a date from 2000-01-01 to 2100-12-31, a description of up to 500 characters. The sign of the amount comes from the type: an expense is stored negative.
- **Change.** `PUT` replaces the values completely. Expense ↔ income freely: for an income the category is cleared, for an expense it is required. A transfer stays a transfer: the type does not change, there is no category. For an imported operation the calendar date changes and the time of day is kept; `sourceKey` never changes, so uploading again does not duplicate it.
- **Duplicates with ignored keys.** Before: N identical rows against M saved ones add N−M. Now: M = saved + ignored with the same key. Deleting an imported operation and the answer "same" each add one key. Cancelling an import adds no keys: the same rows can be uploaded again.
- **Match with a manual one (REQ-18).** For every new row `preview` looks for a free manual operation (`importId IS NULL`) of the same type and the same amount whose calendar date differs by no more than two days; transfers are not matched. One manual operation fits only one row: the assignment is greedy, from the nearest date. `preview` saves nothing.
- **Confirming a match.** A row with `sameAsOperationId` is not saved, and its key is added to `IgnoredSourceKey` together with the `manualOperationId` of that operation. Deleting the manual operation removes such a record, so the row is new again. The keys of deleted imported operations have no `manualOperationId` and stay for good. The API checks the match again (an own manual operation, type, amount, ±2 days, once in the request); if it does not hold — 409, nothing saved. A row without `sameAsOperationId` that `preview` called a match is saved as different.
- **Category icon.** The set of keys is fixed and described in the backend DTO (an enum in `openapi.json`); an unknown key is 422. Responses with categories (`GET /categories`, the category in a month list row where it is already present) contain `icon` (`null` if none was chosen). The API does not allow changing the `icon` of an existing category.
- **Deleting a category.** `moveTo` is an own category, different from the deleted one. In one transaction: the operations move, the remembered payee categories (`PayeeCategory`) that pointed to the deleted one move to `moveTo`, without `moveTo` they are deleted with the category, the category is deleted. If an operation added in parallel in this category fails on the foreign key — 409 "try again".
- **New category.** The name is trimmed, 1–100 characters; a duplicate (regardless of case) is 409; the position is the next after the last.
- **Serialisation.** Deleting an imported operation, cancelling an import and confirming an import take the same `FOR NO KEY UPDATE` on the account row as the confirmation of story 1: nobody sees half of a change.
- **Remembering payee categories (REQ-17)** learns only when an import is reviewed, not when an operation is changed.

## 2. Backend

- New use cases in `use-cases/finance`: `create-operation`, `update-operation`, `delete-operation`, `create-category`, `delete-category`, `list-imports`, `cancel-import`. `preview-import` (matches, ignored keys in the duplicate count) and `confirm-import` (`sameAsOperationId`, ignored keys) change.
- Migration: two `ALTER … DROP NOT NULL`, `ALTER TABLE "Category" ADD COLUMN "icon"` (optional), the table `IgnoredSourceKey`, the index on `lower(name)`. Existing data does not change.
- New controllers with financial data have `@SensitiveData()`; amounts, descriptions and category names do not appear in the logs, neither in a body nor in an error text (INV-4). The log test covers the new routes.
- Cancelling and deleting are one transaction each.
- For decision 5: a separate migration adds `manualOperationId` and an index on it. Existing records keep `NULL`: nothing tells which operation they belonged to. The code of `delete-operation` does not change, the database removes the record. The frontend and the API contract do not change.

## 3. Frontend

- **Structure (FSD).** `features/{manage-operation,manage-category,cancel-import}` (form and actions), `views/{categories,imports}`, changes in `views/operations` and in `features/import-statement`; `entities/operation` and `entities/category` get types and API calls.
- **Reading stays on the server** (the decision of story 1): the pages `categories/page.tsx` and `imports/page.tsx` are `async`, `force-dynamic`, with the session and the request on the server and the data as props. Actions are `useMutation`; after success — `router.refresh()`, the server reads again. There are no new `useQuery`, no store is needed.
- **Session.** The `(app)` layout reads the session on the server and gives it to `SessionProvider`, so the first render already knows whether to show the header links. The cost: every page of the layout is dynamic.
- **Operations.** On the month page the button "Add an operation" opens a form (a sheet on a phone, a dialog on a computer); every row has a menu "Change" / "Delete". Deleting is a confirmation dialog. When the last operation of a page is deleted, the server already redirects to the last existing page. The date is chosen in the shared calendar.
- **Difference of the month.** A third card under income and expenses in `views/operations`, full width. It is computed in the server component from `totals.income` and `totals.expenses` (no new API fields) in kopiykas; expenses are taken by absolute value. The sign "+" / "−" is always there, the colour only underlines it (`text-success-foreground`, `text-destructive`); zero has no colour.
- **Choosing a month.** In `views/operations/ui/month-switcher.tsx` the name of the month is a button with a popover: two `Select`s (month, year 2000–2100); a choice does `router.replace` to `?month=…` without a page, like the arrows. There are no new requests or API.
- **Category icon.** The add form has a choice of an icon from the set (buttons in a grid, one chosen; initially "by name"); a part of the set is behind "Show more". `entities/category` holds the set of keys and the match of a key to a lucide icon; `getCategoryIcon(category)` takes `icon`, and with `null` — the icon by name. The categories page and the category badge in an operation row use it; the set of keys comes from the types generated from `openapi.json`.
- **Categories.** A new page with a list, an add form and deletion. For a used category the dialog asks for another category (a choice) and shows the number of operations.
- **Imports.** A new page with a list (date, count) and "Cancel" with a confirmation.
- **Import review.** A row with `possibleMatch` shows the found manual operation and the question "Is this the same operation?" with the answers "Yes" and "No". The answer is required: while some match has no answer, saving stops and the page of the first row without an answer opens (as for a missing category, REQ-16). The answers are kept by the number in the full list; "Yes" sends `sameAsOperationId`.
- **Navigation.** "Categories" and "Imports" are added to the header; on a phone they are in the menu.
- **Texts.** react-intl, Ukrainian and English; category names are not translated (the decision of story 1).
- **Forms.** The approach, the validation schema and the buttons follow the skills `fe-architecture`, `fe-ui-styling`, `fe-intl`; API errors (409) are shown next to the field or in a dialog.

## 4. Open questions

The owner's decisions of 2026-12-15 are in the story. Not decided, taken as proposed unless the owner objects:

1. The list of imports without pages, up to the last 100.
2. The date of a manual operation is from 2000 to 2100, future dates are allowed.
3. Changing the category of an imported operation does not teach the payee memory.
