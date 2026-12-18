---
id: 1
type: story
title: "A person learns how to use Finora"
parent: epic-user-guide
invariants: [INV-1, INV-2]
after: []
refined: false
hitl: true
risk: low
translated: true
---

# A person learns how to use Finora

## Description

There is a separate guide page: step by step, with screenshots of the real screens, from sign-up to reading the dashboard. Both a guest and a person with an account can see it. There is no new data and no request to the server: it is a static page.

## Rules

- **Who sees it:** a guest and a person with a confirmed email. A person with an unconfirmed email, as on the other pages, is sent to email confirmation.
- **Where the links are:**
  - the header has a "Guide" item for everyone (in the menu on a phone too);
  - the footer, next to the terms of use;
  - the home page, in the "How it works" block, a "More in the guide" link.
- **Page content** (each section has a heading, 2–5 sentences and, where there is a screen, a screenshot):
  1. Getting started: sign-up, the code from the email, signing in.
  2. Importing a statement: how to get a statement in the PrivatBank app (Excel), how to upload it, how to check the categories, what will be saved.
  3. What Finora does on its own: it does not add what was already uploaded twice; a transfer between your own cards counts as neither income nor expense; it suggests a category and remembers corrections.
  4. Operations by hand: add an expense or income, change it, delete it; search and filters.
  5. Categories: add, change, delete (with moving the operations).
  6. The dashboard: what each number means — income, expenses, free balance, income used, daily limit, comparison with the previous month.
  7. Special cases: refunds (money for a purchase, a debt, someone's share) reduce expenses and are not income; a cash withdrawal is an expense, and purchases made with the withdrawn cash are not added by hand; income can be assigned to another month.
  8. Cancel an import: the whole statement is removed at once.
  9. Profile: change the password, delete the account.
- **Screenshots:** real screens of the app in the light theme, separate for Ukrainian and English; each has alt text that describes what is on the screen. The data in the screenshots is made up.
- **Navigation on the page:** a table of contents with anchors to the sections at the top; on a phone it is collapsed and expands. The heading of the current section does not hide under the header after jumping to an anchor.
- **Bottom of the page:** one button by state: "Create an account" for a guest, "Import a statement" for a person with an account.
- **Languages:** all text in Ukrainian and English; the language is the same as in the rest of the app.
- **Search engines:** the page is indexed, has a title and description in its own language, a canonical for itself and the address in the other language; it is in the sitemap in both languages.
- **Look:** reading width up to about 75 characters per line; the same visual style as the other pages (a banner at the top).

## Case matrix

| ID | Scenario | Action | Expected |
|----|----------|--------|----------|
| GUIDE-1 | A guest opens the guide | A link in the header, the footer or the home page | A page with all the sections, without a redirect to sign-in |
| GUIDE-2 | A person with an account opens it | The same | The same page; at the bottom the "Import a statement" button |
| GUIDE-3 | A guest reached the end | The button at the bottom | "Create an account" leads to sign-up |
| GUIDE-4 | Jump to an anchor from the contents | Press a section | The page scrolls to the section, the heading is visible |
| GUIDE-5 | A phone | Open the page | The contents are collapsed, the screenshots fit the width, there is no horizontal scroll |
| GUIDE-6 | English | Switch the language | All text and screenshots in English |
| GUIDE-7 | Unconfirmed email | Open the page | Email confirmation, as on the other pages |
| GUIDE-8 | Search | Check the metadata | Title, description, canonical, sitemap — in both languages |
| GUIDE-9 | Keyboard and screen reader | Go through the page | The contents and sections are reachable; the screenshots have alt |

## Acceptance criteria

- All five entries in the header, footer and home page lead to the page (GUIDE-1, GUIDE-2).
- Each of the nine sections exists and matches how the app works now; the rules about refunds, cash and transfers between cards match [product.md](../../product.md).
- The screenshots exist for both languages and show no one else's or real data.
- Types, lint, tests and build pass; checked on a phone and on a computer, in the light and dark theme.

## Checked by the owner by hand

Read the text of section 2 against the PrivatBank statement: whether the description of "where to get a statement" matches how it is in the bank's app now. We cannot check this from the code.

## References: the screens that will be in the screenshots

The current look (income and expenses in the screenshots will be filled with made-up data):

| Section | Screen |
|---|---|
| Importing a statement (2) | ![Import](screens/import.jpg) |
| Operations by hand (4) | ![Operations](screens/operations.jpg) |
| Categories (5) | ![Categories](screens/categories.jpg) |
| Dashboard (6) | ![Dashboard](screens/dashboard.jpg) |
| Cancel an import (8) | ![Imports](screens/imports.jpg) |

The footer after the reduction; the link to the guide will appear in it next to the terms of use (it is not in the picture yet):

![New footer](screens/footer-new.jpg)

## Page layout

```
┌──────────────────────────────────────────┐
│ Header: Finora · Dashboard … · Guide     │
├──────────────────────────────────────────┤
│ [Banner] How to use Finora   (illustration)│
├──────────────────────────────────────────┤
│ Contents ▾ (collapsed on a phone)         │
│  1 Start · 2 Import · 3 … · 9 Profile     │
├──────────────────────────────────────────┤
│ 1. Getting started                        │
│   text…                                   │
│ 2. Importing a statement                  │
│   text…        [screenshot]               │
│ …                                         │
├──────────────────────────────────────────┤
│        [Create an account / Import]       │
└──────────────────────────────────────────┘
```

## Out of scope

A video guide, search on the page, hints inside the screens, an interactive tour, a help page with questions and answers.
