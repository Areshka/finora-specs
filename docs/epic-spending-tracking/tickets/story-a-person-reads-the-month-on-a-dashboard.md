---
id: 3
type: story
title: "A person reads the month on a dashboard"
parent: epic-spending-tracking
covers: [REQ-02, REQ-21, REQ-22, REQ-24, REQ-25, REQ-26, REQ-27, REQ-28, REQ-29, REQ-30]
invariants: [INV-1, INV-2, INV-3, INV-4]
after: [2]
refined: true
hitl: false
risk: medium
translated: true
---

# A person reads the month on a dashboard

## Description

A person sees the month's totals, expenses by category and a comparison with the previous month on a dashboard, marks refunds, assigns an income to another month and finds operations. Import, manual entry and categories of stories 1 and 2 stay as they are, except what is named here.

## Requirements

The wording of the requirements comes from the epic.

- **REQ-02 — Home:** WHEN a signed-in person opens the home page, the web app shall redirect the person to the dashboard.
- **REQ-21 — Refund:** WHEN a person marks incoming money as a refund, Finora shall subtract it from expenses, not count income.
- **REQ-22 — Income month:** WHEN a person assigns an income to another month, Finora shall count it in that month.
- **REQ-24 — Find:** WHEN a person searches or filters by category, amount or name, Finora shall list only matching operations.
- **REQ-25 — Totals:** The dashboard shall show the selected month's total income and total expenses.
- **REQ-26 — Categories:** The dashboard shall show the month's expenses by category, with a chart.
- **REQ-27 — Free balance:** The dashboard shall show income minus expenses for the month.
- **REQ-28 — Income used:** WHILE the month has income, the dashboard shall show expenses as a percentage of income.
- **REQ-29 — Daily limit:** WHILE viewing the current month, the dashboard shall show free balance divided by the days left.
- **REQ-30 — Comparison:** The dashboard shall show the month's expenses against the previous month's expenses.

## Rules

### Dashboard

- A separate page with a choice of month, the same as on the operations page: two separate lists, month and year. Without a choice — the current month. The item "Dashboard" is first in the menu.
- The operations page keeps its three totals; they are calculated by the same rules as on the dashboard and always agree with it.
- **Month totals:** income — incomes that are not refunds; expenses — expenses minus refunds; free balance — income minus expenses. Transfers between own cards are in none of them.
- **Categories:** a list from the largest amount to the smallest with the amount of each; categories without operations are not shown. The sum of the rows equals the month's expenses. Charts: a pie with category shares and horizontal bars in the list; a category's colour is the same as in operations and in the category list; the colour is stored in the category and does not change when other categories are added or deleted; when adding a category, a person can choose a colour from a palette, and if none is chosen it is assigned automatically; names, amounts and shares are visible as text.
- **Percentage of income:** a whole number; can be over 100; not below 0. Not shown without income.
- **Daily limit:** for the current month only; the days left until the end of the month include today; the result is rounded down to a kopiyka; if the balance is negative or zero — 0.
- "Today" and "current month" are by Kyiv time.
- **Comparison:** expenses of the chosen month, expenses of the previous one and the difference; both months whole, even when the chosen one is still running.
- A month without operations shows zeros and a hint that there are no operations, leading to import and manual entry.

### Refunds

- A refund is a mark on an income: on a new manual one or on one already saved (an imported one too). There is no mark during the import review.
- Choosing a category for a refund is optional (epic). A refund without a category is shown on the dashboard as a separate row "Refunds without a category" with a negative amount.
- A refund counts in the month of its date; it cannot be moved to another month.
- If refunds exceed expenses, a category amount or all expenses are negative and shown with a "−" sign; such rows have no bar in the chart.
- Removing the mark returns the money to income and removes the category.
- An expense and a transfer cannot be refunds. Changing the type to expense removes the mark.
- Deleting a category moves refunds too, like other operations.

### Month of an income

- Only for an income that is not a refund; any month from 2000 to 2100 can be chosen.
- The date of the operation does not change. A moved income is visible in the list and totals of the chosen month, not the month of the date; the row has a mark "Counted in <month>" and the real date.
- Changing the date does not change the chosen month. If the chosen month equals the month of the date, the income is considered not moved. Changing the type to expense or marking a refund cancels the move.
- Moving does not affect the recognition of duplicates and matches with manual operations.

### Search and filters

- On the operations page, within the chosen month: category (one), amount from and to (without a sign), a part of the description regardless of case. The conditions apply together.
- The number found is shown; pages of 25. The totals stay for the whole month.
- Changing a condition returns to the first page; "Reset" removes all conditions; so does changing the month.
- The search conditions stay after a page reload and "back".

## Case matrix

| ID | Scenario | Condition | Expected |
|----|----------|-------|-----------|
| REQ-02 | Home, signed in | Open `/` or sign in | The dashboard opens |
| REQ-02 | Home, guest | Open `/` | The home page, as now |
| REQ-02 | Unconfirmed email | Open `/` | Email confirmation |
| INV-1 | A guest on the dashboard | Open the dashboard | Sign-in |
| REQ-21 | A refund with a category | Incoming 100 | Income excludes it; the category and expenses are 100 lower |
| REQ-21 | A refund without a category | Incoming 100 | A separate row "−100"; expenses 100 lower |
| REQ-21 | Refunds exceed expenses | Expenses 50, refund 80 | Expenses "−30", the balance is 30 above income |
| REQ-21 | Remove the mark | A refund with a category | An income again, without a category |
| REQ-21 | A refund from a statement | Mark it, upload the statement again | The mark stays, no duplicate |
| REQ-21 | Mark an expense or a transfer | — | Impossible |
| REQ-22 | A salary of 27 November into December | Move it | Counted and visible with the mark in December; not in November |
| REQ-22 | Move it back | Choose November | An ordinary November income, without the mark |
| REQ-24 | Category | Choose one | Only operations and refunds of that category |
| REQ-24 | Amount | From 100 to 100 | Operations of 100: expenses and incomes |
| REQ-24 | Name | A part of a word in another case | Operations with it in the description |
| REQ-24 | Nothing found | — | A message and "Reset" |
| REQ-24 | A wrong amount | "from" above "to", not a number | An explanation by the field; that bound does not change the list, the other conditions apply |
| REQ-25–27 | A month with known sums | Income 1000, expenses 400 | 1000, 400, 600; the sum of categories 400 |
| REQ-28 | A month without income | — | No percentage |
| REQ-28 | Expenses above income | 1000 and 1500 | 150 % |
| REQ-29 | 3 days left including today, balance 300 | Current month | 100 |
| REQ-29 | Negative balance | Current month | 0 |
| REQ-29 | A past or future month | — | No daily limit |
| REQ-30 | Two months with expenses | 400 and 500 last month | Both amounts and the difference "−100" |
| REQ-30 | The previous month is empty | — | Previous month "0", the difference equals the expenses |
| INV-1 | A second account | The same month; another's operation and category | Own numbers only; another's is refused |
| INV-2–4 | English, phone, logs | Go through the paths, search included | Translated, no horizontal scroll; no amounts, descriptions or search text in logs |

## Limits

- Out of scope: category limits, yearly statistics, charts over several months, search across all months, saved filters, the content of the guest home page.

## Verification

Sign in and open the home page, mark a refund, move a salary to the next month and check every total against the list.

The owner by hand: after importing a real statement, checks the month's income, expenses and categories against the bank and their Excel file; checks the dashboard on a phone.

## Owner decisions (2026-12-16)

1. The category of a refund is optional; a refund without one is a separate row on the dashboard.
2. When refunds exceed expenses, amounts are negative.
3. A refund counts in the month of its date and is not moved.
4. A refund is marked only after saving, not during the import review.
5. A moved income is visible in the list of the chosen month with a mark.
6. The comparison is with the whole previous month.
7. Search is within the chosen month, by description; totals stay for the whole month.
8. The chart is horizontal bars. Changed on 2026-12-16 at the owner's request: a pie chart and colours added.
9. Search conditions are in the page address; the API cuts them out of its logs, and the production proxy is set up the same way.
10. "Today" and the current month are by Kyiv time.

## References

- parent — {project-root}/docs/epic-spending-tracking/epic-spending-tracking.md, section Requirements
- architecture — {project-root}/docs/epic-spending-tracking/tickets/story-a-person-reads-the-month-on-a-dashboard-architecture.md
- API contract — {project-root}/../finora-backend/openapi.json
- chart components — {project-root}/../finora-frontend/src/shared/components/ui/chart.tsx
