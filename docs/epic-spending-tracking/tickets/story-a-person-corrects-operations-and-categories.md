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
---

# A person corrects operations and categories

## Description

A person adds, edits and deletes operations by hand, manages categories and undoes an import.

## Requirements

- **REQ-03 — Manual entry:** WHEN a person submits a date, amount and, for an expense, a category, Finora shall save the operation.
- **REQ-04 — Edit:** WHEN a person saves changes to an operation, Finora shall replace that operation's values.
- **REQ-05 — Delete:** WHEN a person confirms deleting an operation, Finora shall remove the operation.
- **REQ-07 — Add category:** WHEN a person submits a new category name, Finora shall add the category to that account.
- **REQ-08 — Delete category:** WHEN a person deletes a category without operations, Finora shall remove the category.
- **REQ-09 — Used category:** IF the deleted category has operations, THEN Finora shall require another category and move them there.
- **REQ-18 — Manual match:** IF an uploaded operation matches a manual one, THEN Finora shall ask whether they are the same.
- **REQ-19 — Cancel import:** WHEN a person cancels an import, Finora shall remove every operation saved by that import.

## Invariants & Boundaries

- Binding invariants: `INV-1` (own data only), `INV-2` (two languages), `INV-3` (phone and computer), `INV-4` (no financial data in logs)
- Must not change: Statement import and the month list from story 1.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-03 | Add a cash expense and an income | Both appear in their month; the income needs no category | Browser test |
| REQ-04, REQ-05 | Edit an operation; delete another after confirming | The list shows the new values and no deleted one | Browser test |
| REQ-07, REQ-08 | Add a category, then delete it while empty | It appears in the choices, then disappears | Browser test |
| REQ-09 | Delete a category that has operations | Another category is asked for; operations move to it | API test |
| REQ-18 | Upload an operation with the amount of a manual one, 2 days apart | Finora asks; «same» keeps one operation, «different» keeps two | API test |
| REQ-19 | Cancel one of two imports | Only that import's operations disappear; manual ones stay | API test |
| INV-1 | A second account edits or deletes by the first account's identifiers | Refused; nothing changes | API test |
| INV-2, INV-3, INV-4 | Repeat in English on a phone-sized screen; read the logs | Translated, usable, no financial data in logs | Browser test |

Verify: On a phone, add a cash expense, edit it, delete a used category by moving its operations, and cancel an import.

## References

- parent — {project-root}/docs/epic-spending-tracking/epic-spending-tracking.md, section Requirements
- API contract — {project-root}/../finora-backend/openapi.json

## Notes

- Purchases paid from withdrawn cash are not added by hand, because the withdrawal is already an expense.
