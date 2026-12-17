---
translated: true
---

# Finora — product description

## What it is

A web app for personal finance. The default interface language is Ukrainian; English is available.

It will be used on both phones and computers: adding operations (by hand and from a file) and looking at spending must be comfortable on both.

## Who it is for

At the start we design for the owner: one person with two PrivatBank cards and some cash.

Sign-up is open: anyone can register, and everyone sees only their own data. So wherever "owner" appears below, it means the owner of an account.

## The problem it solves

Spending is now kept in Excel. It is recorded later, in batches: every operation from the Privat app has to be copied one by one. Finora is to remove that copying.

Sign of success [ASSUMPTION]: entering a month of spending from a statement does not require copying operations one by one.

## What exists already

Sign-in and sign-up (email with a password or Google, email confirmation, password recovery) work through the real API.

## Who can do what

| | Guest | Signed in |
|---|---|---|
| Home page describing Finora | yes | yes, with a link to the dashboard |
| Sign-up, sign-in, password recovery | yes | no |
| Terms of use | yes | yes |
| Dashboard, operations, import, categories | no, leads to sign-in | yes, own data only |
| Profile and account (later) | no | yes |

A signed-in person with an unconfirmed email sees only the email confirmation.

## Financial features: what we do first

Operations are added in two equal ways:

1. **By hand:** any expense or income — date, amount, category, description.
2. **From a file** — a PrivatBank statement (Excel, one card or several in one file):
   - operations already uploaded are not duplicated;
   - transfers between own cards count as neither expense nor income;
   - Finora suggests a category, the owner checks and confirms;
   - corrections are remembered for later imports;
   - if an operation of the statement was already added by hand, Finora shows the match, and the owner decides whether it is the same operation [ASSUMPTION].

Also:

- **A spending dashboard** for the chosen month:
  - total income and expenses;
  - expenses by category, with a chart;
  - free balance: income minus expenses;
  - the percentage of income used;
  - daily limit: the free balance divided by the number of days left in the month [ASSUMPTION];
  - a comparison of expenses with the previous month.
- **A list of operations** of a month, with search and filtering by category, amount and name.
- **Editing and deleting** operations.
- **Cancelling an import:** all operations of an uploaded file can be removed together.
- **Categories:** the owner can add and delete them. Before a category with operations is deleted, Finora asks where to move them [ASSUMPTION].

Incoming money can be marked as a refund (for a purchase, a debt, someone's share): it does not count as income and reduces expenses.

All amounts are kept in hryvnias. Exchanging currency into hryvnias is ordinary income.

A month is a calendar month. For an income, the month it belongs to can be chosen: for example, a salary received on 27 November can be counted in December.

The starting set of categories is taken from the current Excel file.

A cash withdrawal is an expense: the owner chooses its category during the review. Purchases paid with withdrawn cash are not added by hand, or the money would be counted twice.

## What we do not do

In the first version:

- category limits;
- recurring payments and reminders;
- savings goals;
- yearly statistics;
- other banks and a direct bank connection.

## Next steps

- Profile: changing the password, deleting the account.
- Export to Excel.
- Recurring payments with reminders.
- Savings goals.
- Yearly statistics.
- Moving history from Excel.
- Choosing a currency.

Later: family access, other banks.
