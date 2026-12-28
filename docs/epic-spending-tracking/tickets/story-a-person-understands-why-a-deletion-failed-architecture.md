---
title: 'Architecture: a person understands why a deletion failed'
type: architecture
ticket: '6'
story: story-a-person-understands-why-a-deletion-failed.md
translated: true
approved: '2026-12-28'
created: '2026-12-28'
---

# Architecture: a person understands why a deletion failed

The behaviour is described in the [story](story-a-person-understands-why-a-deletion-failed.md). Only what changes is here.

## 1. Shared

**Data.** Unchanged: no new tables, no migrations.

**Main rule.** The frontend tells the reasons apart by the HTTP status and the fields of the response, never by the text of `error`.

| Response | Where | What it means for the person |
|---|---|---|
| 404 | all three `DELETE` | the record is already gone (DEL-1 – DEL-4, INV-1) |
| 409 with the field `operations` (a number) | `DELETE /categories/{id}` without `moveTo` | the category holds operations (DEL-5, DEL-6, DEL-8) |
| 422 with `errors.moveTo` | `DELETE /categories/{id}?moveTo=` | the chosen category does not exist or is another account's (DEL-7) |
| 429 | all | too many requests |
| 401 | all | as now, through the shared middleware |
| the rest, including no connection | all | a failure, can be retried (DEL-9, DEL-10) |

There are two changes to the API:

1. The 409 response gets a number `operations`. The text of `error` stays the same.
2. A missing or foreign `moveTo` gives 422 with `errors.moveTo` instead of 404. A `moveTo` equal to the category being deleted already answers this way. If the category itself is missing, the response is 404.

A foreign and a missing record are indistinguishable, as before (INV-1).

**Release order.** Backend first. The current frontend works with it: it reads the number from the unchanged text. The new frontend with the old backend would not show the category choice.

**Retry after a dropped connection.** If the deletion succeeded and the response was lost, a retry gives 404, and the person sees "already deleted". No separate protection against retries is needed.

## 2. Backend

- **`category.service`, `remove`:** checks separately whether the category exists (404) and whether `moveTo` does (422); adds the number to the 409. The transaction and row locking are unchanged: every refusal changes nothing.
- **`HttpExceptionFilter`:** today it passes only `error` and `errors`. Only `operations` is added; other fields of an exception still do not reach the response. The "either `error` or `errors`" rule stays.
- **DTO:** the 409 of category deletion has its own schema, so that `operations` does not appear in the description of all errors. `openapi.json` is regenerated.
- **Operations and import:** unchanged, 404 already exists.
- **Memory and limits:** unchanged.
- **Logs (INV-4):** the number of operations is neither an amount nor a description. `@SensitiveData()` stays on the controller.
- **Tests:** `test/corrections.spec.ts`: the 409 has `operations`; a missing and a foreign `moveTo` give 422 and the operations stay where they are. The existing expectation of 404 for a foreign `moveTo` changes to 422 in two tests: moving categories and access to another account's records.
- **Document:** `docs/REQUEST_PIPELINE.md`, the section about the error body.

## 3. Frontend

**Server data and cache.** Pages read data on the server, no `useQuery` is added. When the record is already gone:

- operation: the existing `onDeleted` (`router.refresh()`), which also refreshes the month totals;
- import: `router.refresh()`;
- category: go to `/categories` and `router.refresh()`, as after success. A refresh alone is not enough: the edit page of a deleted category gives `notFound()`.

When `moveTo` is missing: `router.refresh()` refreshes the list of categories, the dialog stays open, the choice is cleared. The dialog removes the refused category itself, without waiting for the refresh.

**Telling errors apart.**

- `ApiError` (`shared/services/api`) gets `status` from the HTTP response and an optional `operations`. Existing places that read `error` do not change.
- One function without React appears in `shared/services/error`: error → "the record is missing", "too many requests" or "failure". The three features use it; the category one also handles 409 and 422.
- `parseHeldOperations` is removed.
- `handleApiError` does not change: other screens use it and they are outside the story.

**Where to show.**

| What | Where | Why |
|---|---|---|
| The record is already gone | `info` toast after the dialog closes | the dialog is already gone |
| Failure, too many requests, missing `moveTo` | text inside the dialog with `role="alert"` | a modal dialog can hide a toast from a screen reader |

The text in the dialog disappears when the next attempt starts.

**Components.** The texts differ but the look is one, so a small component for a message in a dialog appears in `shared/components/common` with a story. No shared delete dialog: the three dialogs have different content.

**Only category (DEL-8).** If the 409 has `operations` and there are no other categories, the dialog shows an explanation and a link to `/categories/new` instead of the choice; there is no delete button.

**Local state.** Mutation state and `useState` in the category dialog. No store is needed.

**Address.** Nothing is added.

**Rendering cost.** Lists do not change, dialogs are still created only when opened.

**Texts (INV-2).** react-intl, uk and en, `FormattedMessage` in JSX. "Too many requests" comes from the existing translation.

**Phone (INV-3).** A toast has a fixed width of 376px, and some phones are narrower. Check at 360px during the frontend stage and, if needed, limit the width to the screen; this is a shared component, so the change affects all toasts.

**Fit with `fe-architecture`:** requests in `entities`, logic in `features/*/model`, look in `features/*/ui`, shared code in `shared`. No new slices.

**Tests.**

- vitest: the recognition function (404, 409, 422, 429, 500, dropped connection).
- e2e in `corrections.spec.ts`: DEL-1 – DEL-3 with two tabs, DEL-5, DEL-7, DEL-8, a dropped connection and a 500 response through request interception, English, phone.

## 4. Open questions

None. After verification the first two entries in `deferred-work.md` are closed.
