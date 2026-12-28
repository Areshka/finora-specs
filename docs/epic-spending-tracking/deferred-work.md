- source_plan: `docs/epic-spending-tracking/tickets/story-a-person-corrects-operations-and-categories-frontend-plan.md`
  summary: The import date on the "Imports" page is formatted on the server without the person's time zone.
  evidence: `intl.formatDate` in a server component; check whether it is noticeable (unverified).
- source_plan: `docs/epic-spending-tracking/plan-2-matched-row-returns.md`
  summary: A manual operation that a row was already matched with is offered as a match to later imports too, although story 2 lets it answer one row only (low).
  evidence: older than this change: `findMatches` and `checkSame` do not exclude operations that have a record in `IgnoredSourceKey`; `manualOperationId` now makes that possible.
- source_plan: `docs/epic-spending-tracking/tickets/story-a-person-understands-why-a-deletion-failed-frontend-plan.md`
  summary: After the session is checked while offline, every write fails with 401 until the page is reloaded, even once the connection is back.
  evidence: reproduced on 2026-12-28: offline, `visibilitychange`, online, then two deletions answered 401; `SessionProvider` of next-auth keeps `session = null` and does not ask again. The check runs every 4 minutes and on returning to the tab, so DEL-9 holds only for a short disconnection.
- source_plan: `docs/epic-spending-tracking/tickets/story-a-person-understands-why-a-deletion-failed-frontend-plan.md`
  summary: The text of an `info` toast has low contrast in the light theme (3.7:1 instead of 4.5:1).
  evidence: calculated from `--info`, `--info-foreground` and `opacity-90` in `toast.tsx`; the other light variants use the same pattern and were not calculated.
