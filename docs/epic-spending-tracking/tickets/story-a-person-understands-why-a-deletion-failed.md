---
id: 6
type: story
title: "A person understands why a deletion failed"
parent: epic-spending-tracking
covers: [REQ-05, REQ-08, REQ-09, REQ-19]
invariants: [INV-1, INV-2, INV-3, INV-4]
after: [4]
refined: false
hitl: false
risk: low
translated: true
approved: '2026-12-28'
checked: '2026-12-28'
---

# A person understands why a deletion failed

## Description

When deleting an operation or a category, or cancelling an import, fails, the person sees in the language of the app what happened and what to do next, and the list on screen shows the real state.

Today they see an English "Error" with an English explanation. If the record was already deleted in another tab, the dialog stays open and the record is still in the list.

## Rules

- **The record is already gone** (deleted in another tab or on another device): the dialog closes, the list refreshes, and a calm message is shown, not an error. The person wanted the record gone, and it is.
  - operation: «Цю операцію вже видалено» (This operation is already deleted);
  - category: «Цю категорію вже видалено» (This category is already deleted), and the person returns to the category grid;
  - import: «Цей імпорт уже скасовано, або його операції видалено» (This import is already cancelled, or its operations are deleted).
- **The category holds operations:** as before, this is not an error. The dialog shows how many operations the category holds and asks to choose another one.
- **The category chosen for the move is already gone:** nothing is deleted or moved. The dialog stays open, explains this and offers to choose another one from the refreshed list.
- **Nowhere to move** (the category with operations is the only one): instead of an empty choice, the dialog explains that another category has to be added first and links to adding one. There is no delete button.
- **Failure** (no connection, server error): «Не вдалося видалити. Спробуйте ще раз» (Could not delete. Try again) or «Не вдалося скасувати імпорт. Спробуйте ще раз» (Could not cancel the import. Try again). The dialog stays open, the chosen category is kept, and the attempt can be repeated.
- **Too many requests:** the existing translated text about it; the dialog stays open.
- **The session has ended:** as now, a redirect to the page about the ended session.
- **Language:** the title and text of every message exist in Ukrainian and English. No technical or untranslated text is shown to the person.
- **Another account's record:** the answer is the same as for a record that does not exist. A message never reveals that the record exists for someone else.

## Case matrix

| ID | Scenario | Action | Expected |
|----|----------|-----|-----------|
| DEL-1 | The operation is already deleted in another tab | Confirm the deletion | Dialog closed, "already deleted" message, the operation is not in the list, month totals refreshed |
| DEL-2 | The category is already deleted | Confirm the deletion | "Already deleted" message, the grid without this category |
| DEL-3 | The import is already cancelled | Confirm the cancellation | Dialog closed, message, the import is not in the list |
| DEL-4 | All operations of the import were deleted one by one, and the list was opened earlier | Confirm the cancellation | Same as DEL-3 |
| DEL-5 | The category holds operations | Confirm the deletion | The number of operations and a choice of another category, without an error message |
| DEL-6 | An operation was added to an empty category while the dialog was open | Confirm the deletion | Same as DEL-5 |
| DEL-7 | The category chosen for the move is already deleted | "Move and delete" | Nothing changed, the dialog explains, the category is no longer in the choice |
| DEL-8 | The only category holds operations | Confirm the deletion | An explanation and a link to add a category, without an empty choice |
| DEL-9 | No connection | Each of the three actions | Failure message, dialog open, a retry after the connection returns succeeds |
| DEL-10 | Server error | Each of the three actions | Same as DEL-9; no technical text |
| INV-1 | Another account's operation, category or import | Direct request | The answer is the same as for a record that does not exist; nothing changed |
| INV-2 | English | DEL-1 – DEL-10 | All texts in English; in Ukrainian, not a single English word |
| INV-3 | Phone, screen reader | DEL-1 – DEL-10 | The message fits, it is announced |
| INV-4 | Logs | DEL-1 – DEL-10 | No amounts, descriptions or card numbers |

## Acceptance criteria

- IF the record is already gone, THEN the app closes the dialog.
- IF the record is already gone, THEN the app shows the list without this record.
- IF the category holds operations, THEN the dialog shows their number.
- IF the category for the move is already gone, THEN Finora changes no operation.
- IF a failure occurred, THEN the dialog stays open for another try.
- The app shows every message of these actions in the language of the page.
- A change of the error text on the server does not affect how the category deletion dialog works.

## Do not change

- Successful deletion and cancellation, their messages and the rules for moving operations (stories 2 and 4).

## Out of scope

- Errors when adding and changing operations and categories, or when uploading a statement.
- Restoring what was deleted.
- The import date without the person's time zone (a separate entry in deferred-work).

## References

- epic — {project-root}/docs/epic-spending-tracking/epic-spending-tracking.md, section Requirements
- story 2 — {project-root}/docs/epic-spending-tracking/tickets/story-a-person-corrects-operations-and-categories.md, section Rules
- story 4 — {project-root}/docs/epic-spending-tracking/tickets/story-a-person-manages-categories-in-a-grid.md, section Rules
- deferred work — {project-root}/docs/epic-spending-tracking/deferred-work.md, the first two entries (closed by this story and removed)

## Notes

- Decision (2026-12-28): "the record is already gone" is shown as a calm message, not as an error.
- Decision (2026-12-28): when the category is the only one, the dialog leads to adding another instead of allowing operations without a category (the epic forbids an expense without a category).
