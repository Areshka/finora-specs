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
---

# A person reads the month on a dashboard

## Description

A person sees the month's totals, categories and comparison, marks refunds, moves an income to another month and finds operations.

## Requirements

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

## Invariants & Boundaries

- Binding invariants: `INV-1` (own data only), `INV-2` (two languages), `INV-3` (phone and computer), `INV-4` (no financial data in logs)
- Must not change: Import, manual entry and categories from stories 1 and 2.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-02 | A signed-in person opens the home page | The dashboard opens | Browser test |
| REQ-21 | Mark an incoming 100 as a refund of a category | Income unchanged; that category and total expenses drop by 100 | API test |
| REQ-22 | Move a salary of 27 November to December | December counts it; November does not | API test |
| REQ-24 | Filter by category, by amount and by part of a name | Only matching operations are listed | Browser test |
| REQ-25, REQ-26, REQ-27 | A month with known income and expenses | Totals, category chart and income minus expenses match the list | Browser test |
| REQ-28 | A month without income | No percentage is shown | Browser test |
| REQ-29 | Current month with 3 days left, today included, free balance 300; then a negative balance | 100, then 0; a past month shows no daily limit | API test |
| REQ-30 | Two months with expenses | Both sums or their difference are shown | Browser test |
| INV-1 | A second account opens the same month | Only its own numbers | API test |
| INV-2, INV-3, INV-4 | Repeat in English on a phone-sized screen; read the logs | Translated, usable, no financial data in logs | Browser test |

Verify: Open the home page signed in, mark a refund, move a salary to the next month and check every total against the list.

## References

- parent — {project-root}/docs/epic-spending-tracking/epic-spending-tracking.md, section Requirements
- API contract — {project-root}/../finora-backend/openapi.json
- chart components — {project-root}/../finora-frontend/src/shared/components/ui/chart.tsx

## Notes

- Own-card transfers stay out of every total.
