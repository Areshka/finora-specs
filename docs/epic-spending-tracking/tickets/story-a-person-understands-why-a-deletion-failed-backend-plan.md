---
title: 'Backend: a person understands why a deletion failed'
type: feature
ticket: '6'
repo: finora-backend
created: '2026-12-28'
status: built
translated: true
baseline_revision: '6eb69e25e34d7e92369ae24d39135ec7d9bb0f3c'
route: oneshot
route_source: auto
risk: low
review: quick
review_source: pinned
lenses_ran: [quick, practice-fit]
review_loop_iteration: 0
context:
  - docs/epic-spending-tracking/tickets/story-a-person-understands-why-a-deletion-failed.md
  - docs/epic-spending-tracking/tickets/story-a-person-understands-why-a-deletion-failed-architecture.md
  - ../finora-backend/AGENTS.md
  - ../finora-backend/docs/REQUEST_PIPELINE.md
  - ../finora-backend/docs/PROJECT_STRUCTURE.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** REQ-05, REQ-08, REQ-09, REQ-19, INV-1, INV-2, INV-3, INV-4

**Problem:** a refusal to delete a category reports the number of operations only in English text, and a missing category for the move gives 404, the same as a missing category itself. The frontend cannot tell the reasons apart reliably.

**Approach:** per sections 1 and 2 of the approved architecture. The 409 gets a number `operations` beside the unchanged `error`; a missing or foreign `moveTo` gives 422 with `errors.moveTo`, and a missing category itself 404. Every refusal changes nothing, and a foreign record cannot be told from a missing one. The error filter passes only `operations`. Successful deletion, operations, import and the database are unchanged.

</frozen-after-approval>

## Implementation Notes

The oneshot route: fewer than 100 lines of simple changes expected, and the decisions are already in the architecture.

- The text of `errors.moveTo` is the same as for a match with the category being deleted; a missing and a foreign `moveTo` are indistinguishable.
- `operations` in the 409 schema is optional: a 409 caused by a concurrent change (`PrismaExceptionFilter`) has no number. For the frontend: a 409 without `operations` is a failure that can be retried.
- The expectation of 404 for a foreign `moveTo` is changed to 422 in two tests.
- No commits: the owner asked for that.

## Review Triage Log

- 2026-12-28, pass 1 (`quick`, `practice-fit`): high 0, medium 0, low 0, false 0, maybe-false 0. Neither reviewer has findings.

## Verification

**Commands** (in `finora-backend`; the database, Redis and Mailpit are temporary containers on other ports):
- `pnpm typecheck && pnpm lint && pnpm build && pnpm test` -- expected: no errors
- `pnpm generate:openapi` -- expected: the `openapi.json` diff holds only the responses of `DELETE /categories/{id}` and the new schema
