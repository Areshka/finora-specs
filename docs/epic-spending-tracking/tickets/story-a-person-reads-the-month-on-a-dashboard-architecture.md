---
title: 'Architecture: a person reads the month on a dashboard'
type: architecture
ticket: '3'
story: story-a-person-reads-the-month-on-a-dashboard.md
status: approved
approved: '2026-12-16'
translated: true
created: '2026-12-16'
---

# Architecture: a person reads the month on a dashboard

Decisions that both repositories depend on. Behaviour is in the [story](story-a-person-reads-the-month-on-a-dashboard.md). The base is the architecture of [story 1](story-a-person-imports-a-bank-statement-architecture.md) and [story 2](story-a-person-corrects-operations-and-categories-architecture.md); only changes are here. State of the code — `origin/develop` on 2026-12-16.

Status: **approved by the owner on 2026-12-16** together with the story; the decisions are in the section "Owner decisions" of the story.

## 1. Shared

### Data

| Change | Why |
|---|---|
| `Operation.isRefund`: boolean, `false` by default | a refund stays an `INCOME` with a positive amount: the sign, `sourceKey` and matching with manual ones (REQ-18) do not change |
| `Operation.incomeMonth`: an optional date (first day of a month) | the month an income is moved to; `NULL` — the month of the date. Existing rows need no filling |
| Index `(userId, incomeMonth)` | selecting a month |

`categoryId` is now possible on an income too, if it is a refund.

**Operations of month M** are those where `incomeMonth = M`, or `incomeMonth IS NULL` and `occurredAt` falls within M. This is the single definition for the list, its totals, the dashboard and the comparison.

- **Category colour.** `categories.color` — an integer 1…18, a number in the palette (not hex, so that light and dark themes remain). A new category, starting ones included, gets the number least used in the account, the smallest among equals. The migration hands numbers to existing ones in list order, so colours do not change. `GET` and `POST /api/v1/categories` return `color`; `POST` accepts an optional `color` (1…18), outside the range — 422. There is no changing the colour of an existing category.

### Totals

One function for the list and the dashboard:

- `income` = the sum of `INCOME` without refunds;
- `expenses` = the absolute sum of `EXPENSE` minus the sum of refunds; **can be negative** (the contract now promises an unsigned value);
- transfers are not included.

Money is calculated in decimal numbers on the API side and sent as strings with two places.

### Endpoints

| Method and path | Change |
|---|---|
| `GET /api/v1/dashboard?month=YYYY-MM` | **new**: number of operations of the month, income, expenses, free balance, percentage of income (`null` without income), daily limit (`null` outside the current month), expenses of the previous month and the difference, sums by category (`categoryId` `null` — refunds without a category) |
| `GET /api/v1/operations?month&page` | optional `categoryId`, `amountFrom`, `amountTo`, `search` are added; `total` — the number found, `totals` — of the whole month; a row has `isRefund` and `incomeMonth` |
| `POST /api/v1/operations`, `PUT /api/v1/operations/{id}` | optional `isRefund`, `incomeMonth`; `categoryId` is allowed for a refund |
| `DELETE /api/v1/categories/{id}` | unchanged: `moveTo` moves refunds too |

All are behind `AccessTokenGuard` and `ConfirmedEmailGuard`. Another account's `categoryId` in a filter gives an empty list (the query is limited by `userId` anyway), in saving — 422. The shape of requests and responses belongs to the backend DTOs.

### Rules

- `isRefund: true` — only with `type: income`; otherwise 422.
- `incomeMonth` — only for an income that is not a refund, `2000-01`…`2100-12`; otherwise 422. A month equal to the month of the date is saved as `NULL`.
- `PUT`, as before, replaces the values completely, except `isRefund` and `incomeMonth`: an absent field keeps the saved value if the new values allow it (an old tab does not erase a mark); they are removed by an explicit `false` and `null`. The category of a refund is kept together with the mark.
- The amount filter compares the absolute amount, bounds inclusive. `search` is a substring of the description regardless of case, up to 100 characters; `%` and `_` are ordinary characters.
- **Time.** The current month and "today" are in the `Europe/Kyiv` time zone, the same in the API and the web app.
- **Percentage** = `expenses / income × 100`, rounded to a whole number, not less than 0.
- **Daily limit** = `max(free balance, 0) / (days in the month − today's number + 1)`, rounded down to a kopiyka.
- **Long description.** `PUT` accepts an unchanged description longer than 500 characters. Today an imported operation with such a description (the statement allows up to 5000) cannot be saved, so it could not be marked as a refund.

## 2. Backend

- **Modules.** A new `dashboard.use-case` and a `dashboard` controller in `FinanceModule`. Shared `inMonth(month)` and `monthTotals` sit next to `operation-rules`; `list-operations` moves to them. `create-operation`, `update-operation`, `listed-operation` get the new fields; `update-operation` does not drop the category of a refund.
- **Queries.** The dashboard is two `groupBy` (`type`, `isRefund`, `categoryId`): the chosen and the previous month. Operations are not loaded into memory. No transaction is needed: reading only; a mismatch between the two months during a parallel write is acceptable.
- **Migration.** Two columns and an index; existing data does not change.
- **Today** is passed into the calculation as a parameter, to check "3 days" without faking the clock of the whole app.
- **Categories.** The dashboard does not create starting categories: an empty account has no sums.
- **Memory bounds.** The dashboard response is bounded by the number of categories.
- **Logs (INV-4).** `@SensitiveData()` removes the body, but `url` is written with its parameters (`rest-logging.interceptor`), and errors with `path: request.url` (`base.exception.filter`, which also goes into the response). For `search`, `amountFrom`, `amountTo` that is not enough:
  - for sensitive controllers, `url` and `referer` go into the log without query;
  - `base.exception.filter` removes the query from `path` in logs;
  - Sentry `beforeSend` / `beforeSendTransaction` remove `query_string` and the query of `url`;
  - the log test checks a search request, successful and failed.

## 3. Frontend

- **Structure (FSD).** `entities/dashboard` (request and types), `views/dashboard`, `features/filter-operations`. `MonthSwitcher` is now in `views/operations` and tied to its address and pending state; both pages must use it, so it moves below `views` and takes the path as a parameter.
- **Routes.** `app/[locale]/(app)/(finance)/dashboard/{page,loading}.tsx`, `async`, `force-dynamic`. `proxy.ts`: `/dashboard` — in `PROTECTED_PAGES`; `/` for a signed-in person with a confirmed email — redirect to `/dashboard`, with an unconfirmed one — to `/sign-up/verify-email` (now `/` returns before the checks). Sign-in already leads to `/`, no separate change needed. In `navigation.ts` "Dashboard" is first.
- **Server data and cache.** As in stories 1–2: reading on the server, data as props, no `useQuery` or store; after changes — `router.refresh()`. The dashboard is two parallel requests: the dashboard and the categories (names and icons).
- **Address.** `/dashboard?month=…`; `/operations?month&page&category&from&to&search`. The address is the source of truth for filters; wrong values are dropped, as `month` and `page` are now. Pagination keeps the filters.
- **Local state.** Only what is typed into filter fields before it is applied: search with a delay, `router.replace` in a transition (the old list is dimmed). The existing `SearchInput` calls `onChange` immediately and on mount — check before reuse.
- **Current month.** `toMonth(new Date())` now takes server time; replace with Kyiv's.
- **Totals on the operations page.** `views/operations` does `Math.abs` of expenses; remove it, since expenses can be negative.
- **Operation form.** For an income — a "This is a refund" switch with an optional category, otherwise "Count in month" (the month of the date by default). After saving — navigation to the month the operation counts in, not the month of the date. A list row shows the marks "Refund" and "Counted in …".
- **Charts.** A pie chart (shares of categories with a positive sum) and bars in the list — SVG on the server without client JS; a segment hint is the native `title`. Values are duplicated as text (INV-3). Category colours — the palette `--series-1…18` in the theme, for light and dark. A colour is a palette number (1…18) stored in the category and sent by the API; the dashboard, operations and the category list use exactly it, without a category — grey. `recharts` is not needed.
- **Rendering cost.** The dashboard has up to a few dozen rows; the list, as before, 25. No virtualisation or memoisation is needed.
- **Skills.** `fe-architecture`, `fe-ui-styling`, `fe-intl`, `fe-forms`, `fe-api`; every text in Ukrainian and English, category names are not translated. Types — `pnpm generate:api-types` after the backend.

The month switcher is `features/switch-month`: month and year lists (`MonthYearSelect`), shared by the dashboard and operations; the state is only in the address (`month`).
