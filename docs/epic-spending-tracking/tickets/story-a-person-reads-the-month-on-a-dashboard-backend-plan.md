---
title: 'Backend: dashboard, refunds, the month of an income and operation search'
type: feature
ticket: '3'
repo: finora-backend
created: '2026-12-16'
status: built
translated: true
baseline_revision: '65e2b93'
risk: medium
context:
  - docs/epic-spending-tracking/tickets/story-a-person-reads-the-month-on-a-dashboard.md
  - docs/epic-spending-tracking/tickets/story-a-person-reads-the-month-on-a-dashboard-architecture.md
  - docs/epic-spending-tracking/tickets/story-a-person-corrects-operations-and-categories-architecture.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** REQ-21, REQ-22, REQ-24, REQ-25–REQ-30, INV-1, INV-4.

**Problem:** the API knows nothing of refunds or moving an income, does not search operations and does not calculate a dashboard.

**Approach:** per the approved architecture. Import, manual entry and categories of stories 1–2 do not break.

## Boundaries

**Always:** other people's data never appears in a response and is never changed (INV-1); logs hold no amounts, descriptions or search text (INV-4); `sourceKey` does not change; money is decimal numbers.

**Never:** category limits; search across all months; a refund mark in `preview` / `imports`; moving a refund to another month.

## Case matrix

| ID | Scenario | Expected |
|----|----------|-----------|
| REQ-21 | Income 100 with `isRefund` and a category / without | Income excludes it; expenses are 100 lower; the amount is in the category / without a category |
| REQ-21 | Refunds exceed expenses | Expenses and the category amount are negative |
| REQ-21 | `isRefund` on an expense or a transfer; another account's category | 422, nothing changed |
| REQ-21 | Remove the mark; change the type to expense | Category cleared / required; no mark |
| REQ-21 | Mark an imported one and upload the statement again | The mark stays, no duplicate |
| REQ-21 | Delete a category holding a refund with `moveTo` | The refund moves |
| REQ-22 | A salary of 27.11 with `incomeMonth` December | December's list, totals and dashboard have it, November's do not |
| REQ-22 | `incomeMonth` = the month of the date | Saved as not moved |
| REQ-22 | `incomeMonth` on an expense or a refund; outside 2000–2100 | 422 |
| REQ-24 | `categoryId`; `amountFrom`/`amountTo` by absolute value; `search` in Ukrainian in another case; combined | Only matching ones; `total` — found, `totals` — of the whole month |
| REQ-24 | `%`, `_` in `search` | Ordinary characters |
| REQ-24 | `amountFrom` > `amountTo`; not a number; `search` longer than 100 | 422 |
| REQ-25–27 | A month with known sums and a transfer | Totals agree with the list; the sum of categories = expenses |
| REQ-28 | No income; expenses above income; expenses negative | `null`; 150; 0 |
| REQ-29 | 3 days including today, balance 300; negative; another month | `100.00`; `0.00`; `null` |
| REQ-29 | The night of the first day of a month in Kyiv | "Today" is Kyiv's |
| REQ-30 | Two months; the previous one empty | Both amounts and the difference; `0.00` |
| INV-1 | A second account: dashboard, filter by another's category | Own data only; empty |
| INV-4 | A successful and a failed search at `LOG_LEVEL=debug` | No query in the logs |
| — | `PUT` of an imported one with an unchanged description over 500 | Saved; a new description over 500 — 422 |

</frozen-after-approval>

## Code Map

Backend `../finora-backend`, a new branch from `origin/develop`:

- `prisma/schema/operation.prisma` — `isRefund`, `incomeMonth`, index `(userId, incomeMonth)`; a new migration
- `src/use-cases/finance/operation-rules.ts` (or a neighbouring file) — `inMonth`, `monthTotals`, percentage, daily limit, Kyiv "today"
- `src/use-cases/finance/` — a new `dashboard.use-case.ts`; changes in `list-operations`, `create-operation`, `update-operation`, `manual-operation`, `listed-operation`, `finance.module`
- `src/presentation/` — a new `controllers/dashboard.controller.ts` and `dto/dashboard.dto.ts`; `dto/operation.dto.ts`, `controllers/operation.controller.ts`
- `src/infrastructure/common/interceptors/rest-logging.interceptor.ts`, `common/filters/base.exception.filter.ts`, `bootstrap/application.bootstrap.ts`
- `test/dashboard.spec.ts` (new), modelled on `corrections.spec.ts`; `openapi.json`

## Tasks

- [x] Schema and migration; existing data does not change
- [x] `inMonth` and `monthTotals`; `list-operations` uses them (signed expenses; fix the `totals` description in the DTO)
- [x] `POST` / `PUT`: `isRefund`, `incomeMonth`, the category of a refund, the 422 rules; responses with the new fields
- [x] `PUT`: an unchanged description over 500 characters is accepted
- [x] Filters of `GET /operations`; check by test whether Prisma escapes `%` and `_`, and escape them if not
- [x] `GET /api/v1/dashboard` with guards and `@SensitiveData()`
- [x] Logs: `url` and `referer` without query for sensitive controllers; `path` without query in the error filter logs; Sentry without `query_string`
- [x] `pnpm generate:openapi`; check that nullable fields did not become arrays (as happened with `categoryId`)
- [x] Tests: every row of the matrix; the daily limit and Kyiv "today" on pure functions with a passed date; existing tests pass

**Acceptance criteria:**
- REQ-21: WHEN a person marks incoming money as a refund, the API shall subtract it from expenses and not count it as income.
- REQ-22: WHEN a person assigns an income to another month, the API shall count and list it in that month only.
- REQ-24: WHEN filters are given, the API shall return only matching operations and totals of the whole month.
- REQ-29: WHEN the current month is requested, the API shall return the free balance divided by the days left in Kyiv time.
- INV-4: WHEN a search runs at `LOG_LEVEL=debug`, the logs shall contain no search text or amount.

## Implementation Notes

- Branch `feat/month-dashboard` from `origin/develop` (`65e2b93`), not committed. Migration `20261216095510_month_dashboard`; the owner's dev database is not migrated.
- Checked on temporary containers (5433, 6380, 1027/8027): `typecheck`, `lint`, `build`, `generate:openapi`, 185 tests (new ones — `test/dashboard.spec.ts`).
- Beyond the plan: the dashboard response has `operationCount` (needed by the empty state); the query is removed from `path` in the error response body too, not only in the logs; Sentry also does not collect database query parameters and local variables.
- `%`, `_` and `\` in a search are escaped in `list-operations`; a test checks it.
- There was no independent code review.

## Verification

- `pnpm docker:deps && pnpm db:migrate && pnpm typecheck && pnpm lint && pnpm build && pnpm test && pnpm generate:openapi` — passes. If the ports are taken, run in a copy of the repository on temporary containers.

## Design Notes

- Deploy together with the frontend: the old frontend would drop the refund mark and the moved month on `PUT`, because `PUT` replaces the values completely.
- The frontend plan relies on the new `openapi.json`, so this one is built first.

## Code Review

### 2026-12-16

Both repositories together: 3 need a decision, 5 patches, 0 deferred, 7 rejected.

- [x] [Review][Decision] `PUT` without `isRefund`/`incomeMonth` erases the refund mark and the moved month — an old tab or the old frontend would do it silently. Options: (a) keep the saved values when the fields are absent; (b) require the fields; (c) leave as is. Decided: (a), done.
- [x] [Review][Patch] Tests: moving a month through `PUT`, the daily limit value, `Referer` without search terms in the logs [test/dashboard.spec.ts]
- [x] [Review][Patch] Month 2100 is accepted for an income but cannot be read; a redundant `.refine`; the field description says 500 while the limit is 5000 [src/presentation/dto/operation.dto.ts:24,93-105]

**Rejected:**
- An empty date breaks the month choice — not true: the calendar is `required`, there is always a date.
- `logging.fetches.fullUrl` writes the search to logs — not true: dev server only; the web app has no Sentry or analytics.
- A month with transfers only has no hint — not true: the story speaks of a month without operations.
- "Count in month" is not tied to the fields — minor; fixing it changes the API of a shared component.
- "Add an operation" on an empty dashboard does not open the form for that month — minor; the story requires only the navigation.
- A category deleted between two reads is labelled "Refunds without a category" — minor, a race only.

**After the patches:** typecheck, lint, build, generate:openapi, test (186/186) — pass.

**Category colour (2026-12-16, at the owner's request):** `categories.color` (1…18), migration `20261216120000_category_color` hands them out to existing ones in list order; a new one gets the least used; `color` in API responses. typecheck, lint, build, test (187/187) pass.
Choosing a colour: `POST /api/v1/categories` accepts an optional `color`.
