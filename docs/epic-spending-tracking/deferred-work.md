- source_plan: `docs/epic-spending-tracking/tickets/story-a-person-corrects-operations-and-categories-frontend-plan.md`
  summary: Translation and handling of API errors (404 included) for deleting an operation, deleting a category and cancelling an import.
  evidence: these actions go through the default `handleApiError` with an English "Error"; after a 404 the dialog stays and the list is stale.
- source_plan: `docs/epic-spending-tracking/tickets/story-a-person-corrects-operations-and-categories-frontend-plan.md`
  summary: The number of operations in the delete-category dialog is taken from the English text of the 409; with a single category the choice is empty.
  evidence: `parseHeldOperations` parses "holds N operations"; changing the text on the backend would break REQ-09 (unverified for a text change).
- source_plan: `docs/epic-spending-tracking/tickets/story-a-person-corrects-operations-and-categories-frontend-plan.md`
  summary: The import date on the "Imports" page is formatted on the server without the person's time zone.
  evidence: `intl.formatDate` in a server component; check whether it is noticeable (unverified).
- source_plan: `docs/epic-spending-tracking/plan-2-matched-row-returns.md`
  summary: A manual operation that a row was already matched with is offered as a match to later imports too, although story 2 lets it answer one row only (low).
  evidence: older than this change: `findMatches` and `checkSame` do not exclude operations that have a record in `IgnoredSourceKey`; `manualOperationId` now makes that possible.
