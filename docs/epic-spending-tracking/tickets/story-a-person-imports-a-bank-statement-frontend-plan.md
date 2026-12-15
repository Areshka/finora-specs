---
title: 'Frontend: pages in the review list and in the month list'
type: feature
ticket: '1'
repo: finora-frontend
after: story-a-person-imports-a-bank-statement-backend-plan.md
created: '2026-12-15'
status: built
translated: true
baseline_revision: 'a8f9e67b30d0db721644fe817876f2a7a04a3810'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
context:
  - docs/epic-spending-tracking/tickets/story-a-person-imports-a-bank-statement.md
  - docs/epic-spending-tracking/tickets/story-a-person-imports-a-bank-statement-architecture.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Touches:** REQ-10, REQ-16, REQ-23, INV-2, INV-3.

**Problem:** the import review list and the month list draw all rows at once; with hundreds of operations the page is slow.

**Approach:** both lists show 25 rows per page. The month list and the categories are read on the server in `page.tsx` and go into the view as props, without `useQuery` (after Cardbid, see the architecture, "Server reading"). The month is split by the API (`?month=&page=`); the review is split by the frontend itself, because `preview` returns everything whole. First the rendering cost is measured, then again after the changes. The built import is described in [story-a-person-imports-a-bank-statement-plan.md](story-a-person-imports-a-bank-statement-plan.md).

## Boundaries

**Always:** page size 25 (owner decision, 2026-12-15). Month and page are in the address. Chosen categories are kept by number in the full list, so moving between pages does not lose them. "No category: N" is calculated over the whole list. Texts through react-intl, Ukrainian and English. No horizontal scroll on a phone (INV-3).

**Never:** `useQuery` for reading these pages; a store; virtualisation; API changes; category management (story 2); a dashboard (story 3).

## Case matrix

| ID | Scenario | Input | Expected |
|----|----------|-------|----------|
| REQ-10 | Review of 60 operations | Upload a statement | Page 1 of 3, 25 rows; on top the summary over all 60 |
| REQ-16 | Categories on different pages | Choose a category on page 1, go to 2 and back | The choice is kept |
| REQ-16 | A missing category on another page | Save when an expense without a category is only on page 3 | Saving stopped, page 3 opened, the row marked |
| REQ-12 | Saving the whole list | Confirm a review of 3 pages | All 60 saved, not only the visible page |
| REQ-23 | A month of 60 operations | Open the month | Page 1 of 3; totals over all 60 |
| REQ-23 | Address | Refresh the page, press "back" | The same month and the same page |
| REQ-23 | Moving between pages | Press "next" | The previous list stays dimmed while the server returns the new page; then the new one |
| REQ-23 | First entry and direct visit | Open `/operations?month=…&page=2` directly | The page at once with data from the server (no spinner in the view itself) |
| REQ-23 | Page past the last | Open `page=9` with 3 pages | Redirect to page 3 |
| REQ-12 | After saving | Confirm the review | A move to the month with fresh data (no stale cache) |
| INV-2, INV-3 | English on a narrow screen | Go through the review and the month | Translated, no horizontal scroll |

</frozen-after-approval>

## Code Map

Frontend `../finora-frontend` (branch `feat/import-statement`, or a new one from `origin/develop`; `next-env.d.ts` is changed by the owner — do not touch):
- `src/shared/services/api/api-types.ts` — only `pnpm generate:api-types` after the backend's new `openapi.json`
- `app/[locale]/(app)/(finance)/operations/page.tsx`, `import/page.tsx`, new `operations/loading.tsx` — server reading; model: `/home/omoskalenko/projects/cardbid/app-monorepo/apps/web/app/[locale]/(app)/account/listings/page.tsx` and `src/views/account/listings`
- `app/[locale]/(app)/account/my-account/page.tsx` — an existing server example in this project
- `src/shared/hooks/use-pagination.ts`, `use-transition-with-progress.ts`, `src/shared/schemas/search-params` — already there
- `src/entities/operation/api/api.ts` — `getOperations` for the server (through `setAuthorization`), without `OPERATIONS_QUERY_KEY`
- `src/views/operations/ui/operations.tsx` — takes data as props
- `src/features/import-statement/model/use-import-statement.ts` — review state, category choice by row number
- `src/features/import-statement/ui/import-statement.tsx`, `ui/review-row.tsx`
- `src/shared/components/ui/pagination.tsx`, `src/shared/components/common/pagination-controller.tsx` — check whether they fit
- `src/application/locales/` — uk and en
- `e2e/tests/import.spec.ts`, `e2e/helpers/statement.ts`; skills `fe-architecture`, `fe-api`, `fe-intl`, `fe-ui-styling`

## Tasks

**Execution:**
- [x] Measure before the changes: a review of 500 operations (time until the rows appear, number of DOM nodes, memory); write the numbers into Implementation notes
- [x] `api-types.ts` — `pnpm generate:api-types` from the new `openapi.json`
- [x] `entities/operation` — `page` in the request
- [x] Server reading: `operations/page.tsx` (`force-dynamic`, `searchParams`, session, request, props), `import/page.tsx` (categories as a prop), `operations/loading.tsx`; remove `useQuery`, keys, `placeholderData`, invalidation
- [x] `views/operations` — data as props; pages through `usePagination` + `useTransitionWithProgress`; page past the last — `redirect` on the server; "page X of Y"; totals from the response
- [x] After saving the import — a move to the month, which is read again
- [x] `features/import-statement` — pages of 25 on the client; choice by number in the full list; when saving, the page of the first row without a category opens; the summary over the whole list
- [x] Rendering cost: if after paging a row is still heavy — defer filling the dropdown until it opens; write the "after" numbers
- [x] `locales` — new texts uk and en
- [x] `e2e/tests/import.spec.ts` — adjust to server reading (new matrix rows: direct visit, page past the last, after saving); matrix rows; a made-up statement of 60 operations, both languages, phone

**Acceptance criteria:**
- REQ-23: WHEN a person opens a month of 60 operations, the web app shall show 25 on the first page, and the totals of all 60.
- REQ-16: WHEN an expense without a category is on another page, the web app shall stop saving and open that page.
- REQ-12: WHEN a person confirms a review of 3 pages, the month shall show all of its operations.
- INV-3: WHILE the screen is phone-sized, both lists and their page controls shall work without horizontal page scroll.

## Implementation notes

- Measurement (Chrome 1280 px, dev server, a review of 500 operations, one category per row): before — rows appeared in ~4170 ms, 5977 DOM nodes, ~317 MB JS heap; after (25 rows) — ~680 ms, 781 nodes, ~60 MB. Deferring the dropdown filling was not needed.
- `PaginationController` fit; react-intl was added for "Back/Next" and the navigation label, `aria-current` for the buttons, on a phone the button texts are for screen readers only.
- Month list: the page is in the address (`&page=N`, the first without the parameter), moving between pages through `router.push`, the month through `replace` with the page reset.
- Server reading: `operations/page.tsx` and `import/page.tsx` — `force-dynamic`, `getServerSession` + `searchParams`/`params` through `Promise.all`, a request with the token; categories are taken the same way and go as props (`Operations`, `Import` → `ImportStatement`). Address parsing and `operationsPath` live in `entities/operation/lib/operations-query.ts`. A page past the last — `redirect` on the server (taking the language from `params.locale` into account); the "no such page" branch in the view is removed. A read error is shown by the existing `app/[locale]/(app)/error.tsx` (the view no longer has its own error state). `operations/loading.tsx` — a skeleton (`OperationsLoading`).
- `useQuery`, `OPERATIONS_QUERY_KEY`, `placeholderData`, invalidation and the category cache are removed; only `useMutation` is left in `use-import-statement`. After saving — `router.push` to the month: the page is `force-dynamic`, so it is read again, `router.refresh()` is not needed.
- Moving between pages and months — `startTransition` from `useTransitionWithProgress`; `isPending` dims the list and sets `aria-busy`. The page links are `createUrl` from `usePagination`.
- e2e: the API request is made by the server, so `page.route` on `/api/v1/operations` no longer works; the delay is now on the RSC request (`/operations?...page=2&_rsc=`). Checks added: the browser does not call `/api/v1/operations` and `/categories`; a direct visit to `page=2` returns the rows in the response HTML; after saving into another month, going back to the previous one shows fresh data.
- The e2e tests were run through a temporary config with the system Chrome (Playwright 1.66 browsers are not installed); the config did not stay in the repository.
- `'use client'` is pushed down to the leaves: `Operations` and `Import` are now server components (amounts, dates, the list, "Page X of Y" are formatted by `getServerIntl` with the language from the page), `OperationSummary` without hooks takes ready strings; the client ones are `MonthSwitcher`, `OperationsPagination`, the thin `OperationsPending`/`OperationsList` (a shared `isPending` for dimming the list), `ImportForm`, `ImportStatement`, `ReviewRow`.

## Plan change log

## Review log

The first pass (client `useQuery`) became outdated after the move to server reading; its findings (`keepPreviousData` between months, page past the last) are closed by the change itself: the server page does not substitute another month, and `redirect` leads to the last page.

The pass over server reading:

- rejected — `getServerSession` supposedly rotates the refresh token without saving it: `renew` in the backend does not rotate the token (it only updates `lastUsedAt`), and `my-account` reads the same way.
- deferred — an expired token without a session gives a generic error screen, not a move to sign-in: the existing template behaves the same; `proxy.ts` catches the no-session case. A separate task for all server pages.
- accepted — the default month is taken from the server clock (near midnight on the 1st with the server in UTC it may show the previous month); the user can give the month explicitly in the address. A fix needs the user's time zone.
- accepted — "back" after several month switches skips them (`replace`, as planned); pages within a month work with "back".
- accepted — a category read error now gives a generic error page, not a partial page (an architecture decision).
- rejected — a missing mapper in `entities/operation` (the response shape is already fit for the view), import order (lint passes), an API refusal for a page past the last (the backend returns 200 with empty `data`).
