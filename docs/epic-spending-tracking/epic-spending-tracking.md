---
type: epic
title: "Spending tracking"
invariants: ["INV-1", "INV-2", "INV-3", "INV-4"]
sources: ["{project-root}/docs/product.md"]
companions: ["{project-root}/docs/epic-spending-tracking/privat-statement-format.md"]
after: []
refined: true
risk: high
---

# Spending tracking

## Description

A person records income and expenses by hand or from a PrivatBank statement, corrects them and reads a monthly dashboard. It replaces the owner's Excel file for recording spending ([product](../product.md)).

## Outcome

A person records a month of spending from a statement without retyping each operation, and sees where the money went.

## Invariants

- **INV-1 — Own data only:** Finora shall show and change a person's financial data only for that person.
- **INV-2 — Two languages:** The web app shall show every text of these journeys in Ukrainian and English.
- **INV-3 — Phone and computer:** The web app shall support every journey of this epic on phone and desktop screens.
- **INV-4 — No financial data in logs:** Finora shall keep amounts, descriptions, card numbers and balances out of its logs.

## Requirements

### Access

- **REQ-01 — Guest:** IF a guest opens a finance page, THEN the web app shall redirect the guest to sign-in.
- **REQ-02 — Home:** WHEN a signed-in person opens the home page, the web app shall redirect the person to the dashboard.

### Operations and categories

- **REQ-03 — Manual entry:** WHEN a person submits a date, amount and, for an expense, a category, Finora shall save the operation.
- **REQ-04 — Edit:** WHEN a person saves changes to an operation, Finora shall replace that operation's values.
- **REQ-05 — Delete:** WHEN a person confirms deleting an operation, Finora shall remove the operation.
- **REQ-06 — Starting categories:** WHEN an account first uses finance pages, Finora shall give it the starting categories.
- **REQ-07 — Add category:** WHEN a person submits a new category name, Finora shall add the category to that account.
- **REQ-08 — Delete category:** WHEN a person deletes a category without operations, Finora shall remove the category.
- **REQ-09 — Used category:** IF the deleted category has operations, THEN Finora shall require another category and move them there.

### Statement import

- **REQ-10 — Upload:** WHEN a person uploads a PrivatBank statement with any number of cards, Finora shall list its operations.
- **REQ-11 — Wrong file:** IF the file is not a PrivatBank statement, THEN Finora shall reject it and save nothing.
- **REQ-12 — Confirm:** WHEN a person confirms the review, Finora shall save the listed operations.
- **REQ-13 — No duplicates:** IF an uploaded operation was imported before, THEN Finora shall not save it again.
- **REQ-14 — Own cards:** Finora shall count a transfer between the person's own cards as neither expense nor income.
- **REQ-15 — Suggestion:** WHEN Finora lists an uploaded expense, Finora shall suggest a category where it can.
- **REQ-16 — Missing category:** IF an expense has no category, THEN Finora shall require one before saving.
- **REQ-17 — Memory:** WHEN a person corrects a suggested category, Finora shall suggest the corrected one for that payee next time.
- **REQ-18 — Manual match:** IF an uploaded operation matches a manual one, THEN Finora shall ask whether they are the same.
- **REQ-19 — Cancel import:** WHEN a person cancels an import, Finora shall remove every operation saved by that import.
- **REQ-20 — Cash withdrawal:** Finora shall count a cash withdrawal as an expense.

### Income and refunds

- **REQ-21 — Refund:** WHEN a person marks incoming money as a refund, Finora shall subtract it from expenses, not count income.
- **REQ-22 — Income month:** WHEN a person assigns an income to another month, Finora shall count it in that month.

### List and dashboard

- **REQ-23 — List:** WHEN a person selects a calendar month, Finora shall list that month's operations.
- **REQ-24 — Find:** WHEN a person searches or filters by category, amount or name, Finora shall list only matching operations.
- **REQ-25 — Totals:** The dashboard shall show the selected month's total income and total expenses.
- **REQ-26 — Categories:** The dashboard shall show the month's expenses by category, with a chart.
- **REQ-27 — Free balance:** The dashboard shall show income minus expenses for the month.
- **REQ-28 — Income used:** WHILE the month has income, the dashboard shall show expenses as a percentage of income.
- **REQ-29 — Daily limit:** WHILE viewing the current month, the dashboard shall show free balance divided by the days left.
- **REQ-30 — Comparison:** The dashboard shall show the month's expenses against the previous month's expenses.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants |
| --- | --- | --- | --- |
| **S1** | Import a statement and see the month | REQ-01, REQ-06, REQ-10, REQ-11, REQ-12, REQ-13, REQ-14, REQ-15, REQ-16, REQ-17, REQ-20, REQ-23 | INV-1, INV-2, INV-3, INV-4 |
| **S2** | Add and correct operations and categories | REQ-03, REQ-04, REQ-05, REQ-07, REQ-08, REQ-09, REQ-18, REQ-19 | INV-1, INV-2, INV-3, INV-4 |
| **S3** | Read the month on a dashboard and find operations | REQ-02, REQ-21, REQ-22, REQ-24, REQ-25, REQ-26, REQ-27, REQ-28, REQ-29, REQ-30 | INV-1, INV-2, INV-3, INV-4 |

## Done when

- The owner uploads a real monthly statement with all their cards, sets only the unclear categories and saves it, retyping nothing.
- Uploading the same statement again adds no operation.
- The owner adds, edits and deletes an operation by hand on a phone.
- The dashboard totals of that month equal the sum of its listed operations under the refund and transfer rules.
- A second account sees none of the owner's operations or categories.

## Boundaries

- Non-goal: category limits, recurring payments, savings goals, yearly statistics.
- Non-goal: other banks, a direct bank connection, currencies other than the hryvnia.
- Non-goal: moving history from Excel, export to Excel, family access.
- Touch point: sign-in and accounts — used as they are; owner: epic-sign-in-and-sign-up.

## References

- product — {project-root}/docs/product.md, sections "Who can do what" and "Financial features: what we do first"
- statement layout — {project-root}/docs/epic-spending-tracking/privat-statement-format.md
- API contract — {project-root}/../finora-backend/openapi.json

## Notes

- Decision (2026-12-14): a statement can hold one card or any number of cards.
- Decision (2026-12-14): three stories in one lane, statement import first, because it is the main pain and lays the operation and category data.
- Decision (2026-12-14): sign-up stays open; every account has its own data.
- Decision (2026-12-14): months are calendar months; an income can be assigned to another month.
- Decision (2026-12-14): all amounts are in hryvnias; a currency exchange is ordinary income; currency choice comes later.
- Decision (2026-12-14): a cash withdrawal is an expense, so purchases paid from it are not added by hand.
- Decision (2026-12-14): an income has no category, and a description is optional on every operation.
- Decision (2026-12-14): a refund can name the category whose expenses it reduces.
- Decision (2026-12-14): the starting category «Морська свинка» is named «Тварини».
- Decision (2026-12-14): starting categories are the 17 Ukrainian names of the owner's Excel file, not translated, apart from that rename.
- Decision (2026-12-14): an operation counts as imported before when card, date and time, amount and description all match.
- Decision (2026-12-14): a manual operation matches when the type and amount are equal and the dates differ by two days at most.
- Decision (2026-12-14): Finora keeps neither the uploaded file nor balances, and only the last four digits of a card.
- Decision (2026-12-14): an imported amount is the amount in card currency.
- Decision (2026-12-14): the daily limit counts today among the days left, and is zero when the free balance is negative.
