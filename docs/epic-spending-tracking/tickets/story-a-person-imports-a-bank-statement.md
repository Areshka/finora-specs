---
id: 1
type: story
title: "A person imports a bank statement"
parent: epic-spending-tracking
covers: [REQ-01, REQ-06, REQ-10, REQ-11, REQ-12, REQ-13, REQ-14, REQ-15, REQ-16, REQ-17, REQ-20, REQ-23]
invariants: [INV-1, INV-2, INV-3, INV-4]
after: []
refined: true
hitl: true
risk: high
---

# A person imports a bank statement

## Description

A person uploads a PrivatBank statement, sets the categories Finora could not suggest and sees the month's operations. The owner checks the result with a real statement.

## Requirements

- **REQ-01 — Guest:** IF a guest opens a finance page, THEN the web app shall redirect the guest to sign-in.
- **REQ-06 — Starting categories:** WHEN an account first uses finance pages, Finora shall give it the starting categories.
- **REQ-10 — Upload:** WHEN a person uploads a PrivatBank statement with any number of cards, Finora shall list its operations, 25 to a page.
- **REQ-11 — Wrong file:** IF the file is not a PrivatBank statement, THEN Finora shall reject it and save nothing.
- **REQ-12 — Confirm:** WHEN a person confirms the review, Finora shall save the listed operations.
- **REQ-13 — No duplicates:** IF an uploaded operation was imported before, THEN Finora shall not save it again.
- **REQ-14 — Own cards:** Finora shall count a transfer between the person's own cards as neither expense nor income.
- **REQ-15 — Suggestion:** WHEN Finora lists an uploaded expense, Finora shall suggest a category where it can.
- **REQ-16 — Missing category:** IF an expense has no category, THEN Finora shall require one before saving.
- **REQ-17 — Memory:** WHEN a person corrects a suggested category, Finora shall suggest the corrected one for that payee next time.
- **REQ-20 — Cash withdrawal:** Finora shall count a cash withdrawal as an expense.
- **REQ-23 — List:** WHEN a person selects a calendar month, Finora shall list that month's operations, 25 to a page, and show the month's total income and total expenses over all its operations.

## Invariants & Boundaries

- Binding invariants: `INV-1` (own data only), `INV-2` (two languages), `INV-3` (phone and computer), `INV-4` (no financial data in logs)
- Must not change: Sign-up, sign-in, password recovery and Google sign-in.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-01 | A guest opens the import or the month list | Sign-in opens | Browser test |
| REQ-06 | A new account opens finance pages | The 17 starting categories exist, with «Тварини» | API test |
| REQ-10, REQ-12 | Statements with one card and with three cards, confirmed | The review lists its operations; after confirming, the month shows them | Browser test |
| REQ-11 | Another spreadsheet or a text file | An error message; no operation saved | API test |
| REQ-13 | The same file uploaded twice; two overlapping periods | No operation appears twice | API test |
| REQ-14 | Transfer between own cards, with both cards or only one in the file | Neither expense nor income | API test |
| REQ-15, REQ-16 | A shop with a known bank category; a transfer to a person | The first has a category; saving waits for the second | Browser test |
| REQ-17 | Correct a category, then import the same payee again | The corrected category is suggested | API test |
| REQ-20 | Cash withdrawal in the file | Listed as an expense | API test |
| REQ-23 | Operations from two months | Each month lists only its own | API test |
| REQ-10, REQ-23 | A statement, and a month, of 60 operations | Pages of 25, 25 and 10; the month's totals cover all 60; confirming the review still saves all 60 | API test, browser test |
| INV-1 | A second account asks for the first account's operations | Nothing is returned | API test |
| INV-2, INV-3, INV-4 | Repeat in English on a phone-sized screen; read the logs | Translated, usable, no amounts, descriptions or card numbers in logs | Browser test |

Verify: Upload a statement with several cards, set the missing categories, confirm and see the month; uploading it again adds nothing.

## References

- parent — {project-root}/docs/epic-spending-tracking/epic-spending-tracking.md, section Requirements
- statement layout — {project-root}/docs/epic-spending-tracking/privat-statement-format.md
- API contract — {project-root}/../finora-backend/openapi.json

## Notes

- The owner uploads a real monthly statement and compares the month with the bank before the story is accepted.
- Tests use made-up statements with the layout of the companion; a real statement never enters a repository, a log or chat.
- Utility payments carry a long comment that changes between months; remembering the payee must still work for them.
- Extra check for high risk: sum the file's operations by hand, without own-card transfers, and compare with the month's totals.
