---
id: 2
type: story
title: "A person corrects operations and categories"
parent: epic-spending-tracking
covers: [REQ-03, REQ-04, REQ-05, REQ-07, REQ-08, REQ-09, REQ-18, REQ-19]
invariants: [INV-1, INV-2, INV-3, INV-4]
after: [1]
refined: true
hitl: false
risk: medium
translated: true
---

# A person corrects operations and categories

## Description

A person adds, changes and deletes operations by hand, manages categories and cancels an import. The import and the month list from story 1 stay as they are.

## Requirements

The wording of the requirements comes from the epic.

- **REQ-03 — Manual entry:** WHEN a person submits a date, amount and, for an expense, a category, Finora shall save the operation.
- **REQ-04 — Edit:** WHEN a person saves changes to an operation, Finora shall replace that operation's values.
- **REQ-05 — Delete:** WHEN a person confirms deleting an operation, Finora shall remove the operation.
- **REQ-07 — Add category:** WHEN a person submits a new category name, Finora shall add the category to that account.
- **REQ-08 — Delete category:** WHEN a person deletes a category without operations, Finora shall remove the category.
- **REQ-09 — Used category:** IF the deleted category has operations, THEN Finora shall require another category and move them there.
- **REQ-18 — Manual match:** IF an uploaded operation matches a manual one, THEN Finora shall ask whether they are the same.
- **REQ-19 — Cancel import:** WHEN a person cancels an import, Finora shall remove every operation saved by that import.

## Owner decisions (2026-12-15)

1. **Cancelling an import:** an "Imports" page with a list (date, number of operations) and a "Cancel" button with a confirmation; any import can be cancelled.
2. **Match with a manual operation (REQ-18):** the answer "same" keeps the manual operation with its category and description, and the statement row is not saved. The answer "different" saves both.
3. **Editing:** in an operation that an import created, everything can be changed (date, amount, type, category, description). The duplicate key stays, so uploading the statement again does not duplicate it.
4. **Deleting:** a deleted imported operation does not come back when the same statement is uploaded again.

## Owner decisions (2026-12-17)

5. **Deleting a manual operation that a row was matched with:** the statement row is offered for import again.

Decision 5, the matching rule and two rows of the matrix were approved by the owner on 2026-12-17.

## Rules

- **Manual operation:** a date (no time), an amount greater than zero, a type "expense" or "income", an optional description. A category is required for an expense only; an income has none (epic).
- **Changing the type:** expense ↔ income freely; moving to income clears the category, moving to expense makes it required. A transfer between own cards stays a transfer: it does not become an expense or an income, nor the other way round; its date, amount and description can be changed.
- **Match with a manual one:** a match is a manual operation of the same type and the same amount whose date differs from the row's date by no more than two days. One manual operation matches at most one statement row; transfers are not matched.
- **Deleting the manual one after "same":** once such a manual operation is deleted, the next upload of the statement shows its row as new; if another manual operation matches, Finora asks again. Changing the manual operation (date, amount, type) does not bring the row back. This does not apply to answers given before this change: their link to the manual operation was not saved, and those rows stay skipped.
- **Category icon:** when adding a category, an icon can be chosen from a fixed set (the same one Finora picks by name: a cart, a car, a home, a gift and so on, and a neutral "tag"). If none is chosen, the icon is picked by name, as for the starting categories. The icon is shown on the categories page and next to the category of an operation. The icon of an existing category cannot be changed (nor can its name). The colour is not chosen.
- **Deleting a category:** without operations — at once; with operations — another category is required, and the operations move to it. Remembered payee categories that pointed to the deleted one move to the same category.
- **Difference of the month:** under the month's income and expenses their difference is shown: income minus expenses for the whole month, not only for the page. A positive one has a "+" sign and is green, a negative one has a "−" sign and is red, zero has no sign and no colour. The sign is always there, the colour only underlines it (INV-3). It changes together with the totals after an operation is added, changed or deleted.
- **Choosing a month:** on the operations page the name of the month opens a choice of month and year (2000–2100); the choice goes to that month, first page. The "previous / next" arrows stay.
- **Cancelling an import:** removes all operations of that import, including those changed after the import. Manual operations stay. Operations deleted separately before the cancelling do not come back when the statement is uploaded again (decision 4).

## Case matrix

| ID | Scenario | Input | Expected |
|----|----------|-------|----------|
| REQ-03 | A cash expense | Date, amount, category | The operation in its month |
| REQ-03 | An income | Date, amount, no category | Saved |
| REQ-03 | An expense without a category | No category | Refused, nothing saved |
| REQ-03 | Amount zero or negative | `0`, `-5` | Refused |
| REQ-04 | Changing a manual operation | New values | The list shows the new ones |
| REQ-04 | Changing an imported one | Another date and amount | Saved; uploading the statement again does not duplicate it |
| REQ-04 | Expense → income | Change the type | The category is cleared |
| REQ-04 | Income → expense without a category | Change the type | Refused |
| REQ-04 | Changing the date to another month | A new date | The operation moves to that month |
| REQ-04 | A transfer | Trying to change the type | Refused; date, amount and description can be changed |
| REQ-05 | Deleting | Confirm | The operation is gone |
| REQ-05 | Deleting an imported one, uploading again | The same statement | The operation does not come back |
| REQ-05 | The last operation of a page | Delete it | The previous page is shown |
| REQ-07 | A new category | A new name | Appears among the choices |
| REQ-07 | The name exists | The same, ignoring case and spaces | Refused |
| REQ-07 | An empty or too long name | Empty; over 100 characters | Refused |
| REQ-07 | A new category with an icon | A name and a chosen icon | The category with this icon on the categories page and next to operations |
| REQ-07 | A new category without an icon | The name "Тварини" (Pets) with no choice | The icon by name |
| REQ-07 | An unknown icon | A value outside the set (a direct request) | Refused, nothing saved |
| REQ-08 | Deleting an empty category | Confirm | Gone from the choices |
| REQ-09 | Deleting a used one | Without a replacement | Refused; says how many operations it has |
| REQ-09 | Deleting a used one | With another category | The operations and remembered payees move; the category is gone |
| REQ-09 | The replacement is itself or foreign | The same category; a category of another account | Refused |
| REQ-18 | A match | A manual expense and a statement row of the same type and amount, 2 days apart | Asks whether it is the same |
| REQ-18 | "Same" | Confirm | One operation (the manual one) stays; uploading again does not ask again |
| REQ-18 | Deleting the manual one after "same" | Delete it, upload the same statement | The row is new and can be saved |
| REQ-18 | Changing the manual one after "same" | Change the date or amount, upload the same statement | The row stays skipped |
| REQ-18 | "Different" | Confirm | Two stay |
| REQ-18 | Three days apart or another amount | Other values | Does not ask |
| REQ-18 | Two manual ones and one row | Both fit | Asks about one; the other stays free for another row |
| REQ-19 | Cancelling one of two imports | Confirm | Only its operations disappear; manual ones stay |
| REQ-19 | Cancelling, then uploading the same statement again | The same statement | The operations appear again |
| REQ-19 | The list of imports | Open the page | The date and the number of operations of each; a cancelled one disappears |
| REQ-03, REQ-05 | Difference of the month | Income 1000, expenses 400; then 400 and 1000; then equal | "+600,00 ₴" in green; "−600,00 ₴" in red; "0,00 ₴" with no colour |
| REQ-03 | Choosing a month | Pick another month and year from the list | That month opens, with its operations and totals |
| INV-1 | A second account | Changes or deletes an operation, a category or an import by the identifiers of the first | Refused; nothing changed |
| INV-2, INV-3, INV-4 | English on a phone; logs | Go through the paths | Translated, comfortable, the logs have no amounts, descriptions or card numbers |

## Limits and invariants

- Mandatory invariants: `INV-1` (own data only), `INV-2` (two languages), `INV-3` (phone and computer), `INV-4` (no financial data in logs).
- Do not change: the statement import and the month list from story 1, except the places named here.
- Out of scope: renaming categories, their order, batch deletion, restoring the deleted, search and filters (story 3).

## Verification

Verification: on a phone, add a cash expense, change it, delete a used category with a move of its operations, and cancel an import.

## References

- parent — {project-root}/docs/epic-spending-tracking/epic-spending-tracking.md, section Requirements
- story 1 — {project-root}/docs/epic-spending-tracking/tickets/story-a-person-imports-a-bank-statement.md
- API contract — {project-root}/../finora-backend/openapi.json

## Notes

- Purchases paid with withdrawn cash are not added by hand, because the withdrawal is already an expense.
- The amount of a manual operation is entered as a positive number; the sign is stored by the type.
