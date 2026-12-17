---
title: 'Backend: a guest reads what Finora does'
type: feature
ticket: '5'
repo: finora-backend
created: '2026-12-16'
status: built
translated: true
baseline_revision: '00f470c'
risk: medium
context:
  - docs/epic-spending-tracking/tickets/story-a-guest-reads-what-finora-does.md
  - docs/epic-spending-tracking/tickets/story-a-guest-reads-what-finora-does-architecture.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** HOME-2, HOME-4, INV-1, INV-4.

**Problem:** the guest page has nowhere to take live numbers from.

**Approach:** a public `GET /api/v1/stats/public` with two total counts.

## Boundaries

**Always:** two numbers only; no operation field is read.

**Never:** amounts, descriptions, number of people, data of one account; new tables or migrations.

## Case matrix

| ID | Scenario | Expected |
|----|----------|-----------|
| HOME-2 | A request without a token | 200, two integers |
| HOME-2 | Added by hand | Recorded +1, from statements unchanged |
| HOME-2 | Import of N rows | Both +N |
| HOME-2 | Deleting an operation, cancelling an import | The numbers go down |
| HOME-4 | Empty database | Zeros |
| INV-1 | Operations of two accounts | A common total, no breakdown |

</frozen-after-approval>

## Code Map

`../finora-backend`, a new branch from `origin/develop`:

- `src/use-cases/stats/public-stats.use-case.ts`, `stats.module.ts` — new; two `operation.count` (all; `importId: { not: null }`)
- `src/presentation/controllers/stats.controller.ts`, `dto/stats.dto.ts` — new; no guards; fields `recorded`, `imported`
- `src/app.module.ts` — module and controller
- `test/stats.spec.ts` — new, modelled on `dashboard.spec.ts`
- `openapi.json`

## Tasks

- [x] Use case, module, DTO, controller
- [x] `pnpm generate:openapi`
- [x] Tests per the matrix; the test database is shared, so compare the growth, not absolute numbers

**Acceptance criteria:**
- WHEN anyone requests the public totals, the API shall return the number of operations and the number of imported ones, and nothing else.

## Verification

`pnpm docker:deps`, `pnpm db:migrate`, then `pnpm typecheck`, `pnpm lint`, `pnpm build`, `pnpm test`. Do not touch the owner's database: tests on temporary containers on other ports.

## Implementation Notes

- Branch `feat/public-stats` from `origin/develop` (2026-12-16), not committed.
- `pnpm typecheck`, `eslint`, `generate:openapi`, `build`, `test` (192/192) on temporary containers. No migrations.
