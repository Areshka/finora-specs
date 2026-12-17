---
title: 'Backend: a statement row returns after its manual operation is deleted'
type: bugfix
ticket: '2'
repo: finora-backend
created: '2026-12-17'
status: built
baseline_revision: '05d7ca5'
route: oneshot
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
translated: true
context:
  - docs/epic-spending-tracking/tickets/story-a-person-corrects-operations-and-categories.md
  - docs/epic-spending-tracking/tickets/story-a-person-corrects-operations-and-categories-architecture.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** REQ-05, REQ-18, INV-1, INV-4

**Problem:** a statement row called "the same" does not come back after the manual operation is deleted, and the expense disappears from the month.

**Approach:** `IgnoredSourceKey.manualOperationId` with a foreign key to the operation and `ON DELETE CASCADE`; confirming an import fills it. The frontend and the API contract do not change, existing records keep `NULL` (decision 5 of story 2).

</frozen-after-approval>

## Implementation Notes

- Oneshot: one column, a migration, one `createMany`, two tests.
- Branch `fix/matched-row-returns` from `develop` `05d7ca5`, not committed. Migration `20261217160200_ignored_key_manual_operation`; the owner's database is not migrated.
- `typecheck`, `lint`, `build`, `generate:openapi` (no change), `test` 194/194 on temporary containers.
- The test was tightened after the review; `typecheck`, `lint`, `build`, `test` 194/194 pass again.
- The owner's `nest start --watch` was stopped.

## Review Triage Log

- low / patch — the test "the manual one is only changed" did not check the result of `PUT` and of the import: checks added.
- low / defer — one manual operation can answer rows of different imports: older than this change, recorded in [deferred-work.md](deferred-work.md).

## Verification

- `pnpm typecheck && pnpm lint && pnpm build && pnpm test && pnpm generate:openapi` on temporary containers; `openapi.json` does not change. Do not migrate the owner's database.
