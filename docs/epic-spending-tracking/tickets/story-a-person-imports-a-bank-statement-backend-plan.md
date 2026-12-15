---
title: 'Backend: pages of the month operations list'
type: feature
ticket: '1'
repo: finora-backend
created: '2026-12-15'
status: built
translated: true
baseline_revision: 'e6af581e856956a5a2f0551c0858a89a2598d567'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
  - docs/epic-spending-tracking/tickets/story-a-person-imports-a-bank-statement.md
  - docs/epic-spending-tracking/tickets/story-a-person-imports-a-bank-statement-architecture.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Touches:** REQ-10, REQ-23, INV-1, INV-4.

**Problem:** `GET /operations?month=` returns the whole month as one list; with hundreds of operations the response and rendering are heavier than needed.

**Approach:** the month list is returned in pages of 25; the income and expense totals are calculated over the whole month. The rest of the import (`preview`, `imports`, duplicates, limits) is already built under the plan [story-a-person-imports-a-bank-statement-plan.md](story-a-person-imports-a-bank-statement-plan.md) and does not change.

## Boundaries

**Always:** page size 25 (owner decision, 2026-12-15). Totals are over the whole month, without transfers. Order is `occurredAt` descending, then `id` (stable). Other people's operations never get into the response (INV-1). The logs contain no amounts, descriptions or card numbers (INV-4).

**Never:** change `preview` and `imports`; paging of the import; filters and search; new tables.

## Case matrix

| ID | Scenario | Input | Expected | Error |
|----|----------|-------|----------|-------|
| REQ-23 | A month with 60 operations | `page=1`, `2`, `3` | 25, 25 and 10 operations; `total` 60; order with no gaps or repeats | — |
| REQ-23 | Totals | Page 2 of a month with income and expenses | `totals` are over all 60, not the page; transfers in neither | — |
| REQ-23 | `page` not given | `?month=2026-11` | Page 1 | — |
| REQ-23 | Page out of range | `page=99` | `data` empty, `total` the same | — |
| REQ-23 | Invalid page | `page=0`, `page=abc` | Nothing is read | 422 |
| REQ-23 | Empty month | A month with no operations | `data` empty, `total` 0, totals `0.00` | — |
| INV-1 | Another account | A second account asks for the same month | Empty, `total` 0 | — |

</frozen-after-approval>

## Code Map

Backend `../finora-backend` (branch `feat/import-statement`, or a new one from `origin/develop` if that one is already merged):
- `src/use-cases/finance/list-operations.use-case.ts` — currently `findMany` for the whole month and totals from the loaded rows
- `src/presentation/dto/operation.dto.ts` — `OperationMonthQuery`, `OperationMonthResponse`
- `src/presentation/controllers/operation.controller.ts`
- `test/finance.spec.ts` — the month test ("lists one month, newest first, and an empty month")
- `prisma/schema/operation.prisma` — the `(userId, occurredAt)` index is already there

## Tasks

- [x] `list-operations.use-case.ts` — `skip/take` for the page, `count` for `total`, a separate aggregate (`groupBy type`, sum of the amount) for the totals; order `occurredAt desc, id asc`
- [x] `operation.dto.ts` — request: `page` (integer ≥ 1, default 1); response: `page`, `pageSize`, `total`; `pnpm generate:openapi`
- [x] `test/finance.spec.ts` — every row of the matrix; adjust the existing month test; the log check (INV-4) stays

**Acceptance criteria:**
- REQ-23: WHEN a person opens a month of 60 operations, the API shall return them in pages of 25, 25 and 10, with the totals of all 60.
- INV-1: WHEN another account asks for the month, the API shall return nothing.
- INV-4: WHEN the journeys run at `LOG_LEVEL=debug`, the logs shall contain no amount, description or card number.

## Implementation notes

- `page` is capped at 1,000,000 so that `skip` does not overflow (not in the plan).
- The response has `page`, `pageSize` (25), `total`; the response schema sets minimums (1, 1, 0).
- Verified: backend 107 API tests, `typecheck`, `lint`, `build`, `generate:openapi` — all pass; run in a copy of the repository on temporary containers.
- Remaining: the frontend plan.

## Plan change log

## Review log

- low / patch — the paged route was not part of the log check (INV-4): a `page=2` request was added to the log test.
- low / patch — the test did not reach the order by `id` for equal `occurredAt`: a test with 30 operations at the same second was added.
- low / patch — in the response schema `page`, `pageSize`, `total` had no minimums: added, `openapi.json` updated.
- low / rejected — three reads without a shared snapshot may diverge for a moment during a simultaneous import: one owner's data changes only through their own requests, and a fix needs a transaction.
- rejected — empty sections and unticked tasks of the plan: this is plan bookkeeping, not a code defect; closed here.

## Design notes

- The totals are not calculated from the loaded rows: otherwise they would depend on the page.
- The `(userId, occurredAt)` index covers the month query; `id` in the sort is only for a stable order.
- The frontend plan depends on the new `openapi.json`: this plan is built first.

## Verification

**Commands:**
- backend `pnpm docker:deps && pnpm db:migrate && pnpm typecheck && pnpm lint && pnpm build && pnpm test && pnpm generate:openapi` — expected: passes

**Manual checks:**
- None; the check on a real statement stays in the story.
