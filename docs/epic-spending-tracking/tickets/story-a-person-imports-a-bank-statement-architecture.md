---
title: 'Architecture: a person imports a bank statement'
type: architecture
ticket: '1'
story: story-a-person-imports-a-bank-statement.md
status: approved
approved: '2026-12-15'
translated: true
created: '2026-12-15'
---

# Architecture: a person imports a bank statement

Decisions that both repositories depend on. Behaviour is described in the [story](story-a-person-imports-a-bank-statement.md), not here. The bank's file format is in [privat-statement-format.md](../privat-statement-format.md).

Markers: **built** — already in the code of the `feat/import-statement` branches; **NEW** — a decision that is not in the code yet and needs approval.

## 1. Shared

### Data

| Table | What it stores |
|---|---|
| `Category` | `userId`, `name` (as saved, not translated), `position`; unique pair `userId + name` |
| `Operation` | type `EXPENSE / INCOME / TRANSFER`, signed amount `decimal(14,2)`, `occurredAt` (time on the statement's clock, no time zone), `cardLast4`, `description`, `bankCategory`, `categoryId`, `sourceKey`, `importId`, `createdAt` |
| `PayeeCategory` | `userId`, payee (lower case, up to 500 characters), `categoryId`; primary key `userId + payee` |
| `User.categoriesSeededAt` | a mark that the 17 starting categories have been created |

Not stored: the file itself, balances, the full card number (only the last 4 digits). `importId` is stored already so that story 2 can undo an import.

### Endpoints (built)

| Method and path | Purpose |
|---|---|
| `GET /api/v1/categories` | the account's categories; on first call creates the starting ones |
| `POST /api/v1/imports/preview` | multipart, field `file`, up to 5 MB; returns the list of operations and the number of skipped rows in another currency; stores nothing |
| `POST /api/v1/imports` | accepts the whole reviewed list; stores the new operations or none |
| `GET /api/v1/operations?month=YYYY-MM` | operations of a calendar month, newest first, and totals |

All are behind `AccessTokenGuard` and `ConfirmedEmailGuard`: a guest gets 401, an unconfirmed email gets 403. The shape of requests and responses belongs to the backend DTOs (`openapi.json`).

### Rules (built)

- **Stateless review.** The API keeps nothing between `preview` and `imports`: the frontend holds the list and sends it back whole. The API recalculates the operation type and `sourceKey` itself, so a list that comes back cannot forge them.
- **Type.** Two bank categories of own-card transfers give `TRANSFER`; the rest is `EXPENSE` or `INCOME` by the sign of the amount. Only expenses have a category.
- **Duplicates.** `sourceKey` is a hash of the card, date and time, amount and description; it is written once. N identical rows against M already stored add N−M. Confirmations of one account run one at a time.
- **Payee.** The description up to `. Коментар:`, or the whole description, case- and edge-whitespace-insensitive, no longer than 500 characters.
- **Category suggestion.** First the one remembered for the payee, then by matching the bank category; otherwise empty.
- **Limits.** File up to 5 MB, up to 10,000 rows, up to 30 MB after unpacking; beyond that — 413 "File too large".
- **Month totals.** Income and expenses without a sign; transfers count in neither.

### Paging — NEW

Now both lists are returned and drawn whole. Proposal:

- **Month list: pages on the API side.** `GET /operations?month=YYYY-MM&page=N`, `N` from 1, page size 25. The response additionally contains `page`, `pageSize` and `total` (the number of operations in the month). The totals (`totals`) are calculated over the **whole** month, not the page. Order is `occurredAt` descending, then `id`: it is stable, so an operation does not jump between pages. An invalid `page` — 422; a page out of range — empty `data` with the same `total`.
- **Review list: pages on the frontend side.** `preview` stays one response with the whole list (up to 10,000 rows, roughly a few MB), because `imports` accepts the list whole. The frontend shows 25 at a time.

## 2. Backend

### Built

- **Layers.** The `category`, `import` and `operation` controllers call use cases from `use-cases/finance` (`FinanceModule`); the operation schema is in `core/schemas`.
- **Confirmation.** One transaction; the account row is taken with `FOR NO KEY UPDATE`, so two confirmations of one account cannot both consider a row new. All or nothing.
- **Starting categories.** `updateMany … WHERE categoriesSeededAt IS NULL` in a transaction: parallel requests wait for the first and see the mark.
- **Reading the file.** A separate thread (`worker_threads`) with a 256 MB heap and 30 seconds; the unpacked size is calculated before reading. A file of a few kilobytes can describe a table of billions of cells: the thread ends, the API does not.
- **Logs.** Controllers with financial data have `@SensitiveData()`: the request body and error texts are not logged (only the name, code and places in the code); `body.operations` is added to `redact`.

### NEW

- `list-operations` does `skip/take` for the page, `count` for `total`, and a separate aggregate (`groupBy type`, sum) for the totals. The totals are not calculated from the loaded rows.
- The `(userId, occurredAt)` index already covers the month query; sorting by `id` is only for stability.

## 3. Frontend

### Built

- **Structure (FSD).** `entities/{category,operation}`, `features/import-statement`, `views/{import,operations}`, `shared/components/ui/upload-file` (on `react-dropzone`).
- **Server data (was).** `react-query`: keys `['categories', userId]` and `['operations', userId, month]`; after saving, `['operations']` is invalidated. Replaced by the decision below (section "Server reading").
- **Review state.** Lives in the `useImportStatement` hook (file, chosen categories by row number, marked rows). A store is not needed: the API is stateless, nothing is shared between screens.

### NEW

- **Address.** Month and page in the URL: `/operations?month=YYYY-MM&page=N`. The page can be refreshed, sent and returned to with "back". A page past the last goes to the last (on the server: `redirect`).
- **Server reading (owner decision, 2026-12-15, after Cardbid `account/listings`).** Data is read on the server, without `useQuery`:
  - `app/.../operations/page.tsx` — an `async` component, `export const dynamic = 'force-dynamic'`, takes `searchParams`. In parallel (`Promise.all`) it gets the session (`getServerSession(authConfig)`) and `searchParams`; `month` and `page` are parsed and checked (wrong values → current month and page 1); it makes the `getOperations` request with the token; passes the result to `Operations` as props. Categories for names are taken the same way and passed as a prop.
  - `app/.../import/page.tsx` — likewise takes the categories on the server and passes them as a prop to `ImportStatement`.
  - The API response is turned into its display shape before being passed to the view (like `listingToManageCard`); the mappers live in `entities/operation`.
  - The address is the source of truth: pages and months are switched by links (`usePagination` from `nuqs`, `shallow: false`, `createUrl`), and the server redraws the page itself. `useSearchParams` in the view is no longer needed for data.
  - First entry — `loading.tsx` with a skeleton; a move between pages and months — `useTransitionWithProgress`: while the server returns the new page, the old list stays dimmed (`aria-busy`). There is no explicit cache: its role is played by the server page.
  - Changes (uploading the file, saving) stay client calls to the API; after saving — a move to the month, which the server reads again (`router.push` into the `force-dynamic` page; `router.refresh()` if needed).
  - `placeholderData`, the `['operations', …]` keys, invalidation and the category cache are removed.
- **Review by pages.** The list is split into pages of 25 on the client. Chosen categories are kept by number in the **full** list, not on the page, so moving between pages does not lose them. The summary "No category: N" is calculated over the whole list. If categories are missing when saving, the page of the first such row opens.
- **Rendering cost.** The review row stays memoised. The dropdown probably draws all 17 categories even when closed; this must be measured before and after paging. If a page of 25 rows is still slow, filling the dropdown is deferred until it opens. Virtualisation is not used: with 25 rows it is excessive.
- **Control.** First check whether the existing `shared/components/ui/pagination.tsx` and `common/pagination-controller.tsx` fit; do not write a new one without need. On a phone — no horizontal scroll (INV-3).
- **Texts.** Everything through react-intl, Ukrainian and English.

## 4. Owner decisions (2026-12-15)

1. Page size — **25** for both lists.
2. `preview` returns the list **whole** (up to 10,000 rows); `imports` stays as it is, with no draft on the server.
3. Rendering cost is **measured before** paging (a list of 500 rows), so there is something to compare with afterwards.
