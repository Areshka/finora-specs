---
id: 5
type: story
title: "A guest reads what Finora does"
parent: epic-spending-tracking
covers: [REQ-02]
invariants: [INV-1, INV-2, INV-3, INV-4]
after: [4]
refined: true
hitl: true
risk: medium
translated: true
---

# A guest reads what Finora does

## Description

Instead of a placeholder, a guest sees a home page: what Finora is, how to start using it and a few live numbers. The page is served fast, generated in advance, and updates the numbers itself without a deploy (ISR).

## Rules

- **Intro:** the name, one sentence on why Finora exists (not copying Privat spending one operation at a time), the buttons "Зареєструватися" (Sign up) and "Увійти" (Sign in).
- **Benefits:** PrivatBank statement import; categories a person checks before saving; a monthly dashboard.
- **How it works:** upload a statement, check the categories, see the month.
- **Finora in numbers:** how many operations are recorded and how many of them were added from statements, without copying by hand. The numbers are totals over all accounts.
- **Time of update:** under the numbers, "Оновлено" (Updated) with the date and time (Kyiv) the page was generated.
- **Freshness:** the numbers and time lag by no more than a minute; the first to open the page after that may still see the old one, the next one sees the new.
- **Numbers unavailable:** the page is shown as usual. If there were numbers before, the previous ones stay with their time; if there were none yet, the block is absent.
- **At the bottom:** a language switcher and a link to the terms of use.
- **A signed-in person** with a confirmed email sees the home page too. Instead of the sign-up and sign-in buttons there is one: "Перейти на дашборд" (Go to the dashboard). This replaces REQ-02 of the epic.
- **Header menu:** the items "Dashboard", "Operations", "Import", "Categories", "Imports" are seen only by a signed-in person. A guest's header has the logo and the buttons "Увійти" and "Зареєструватися"; on a phone the menu holds only these two. The rule holds on every page with this header. While it is unknown whether the person is signed in, there are no items.
- **After sign-in and sign-up** a person still lands on the dashboard, not the home page.
- **Unconfirmed email:** the home page, as now, leads to the confirmation.

## Search engines and link sharing

- **Title and description of the home page** — in the page's language:
  - uk: «Finora — облік витрат із виписки ПриватБанку»; «Finora читає виписку ПриватБанку й пропонує категорії. Перевірте їх і подивіться, куди пішли гроші за місяць.»
  - en: "Finora — track spending from your PrivatBank statement"; "Finora reads your PrivatBank statement and suggests categories. Check them and see where your money went this month."
- **Link preview:** the home page in a messenger or social network shows the title, description and picture in its language.
- **Canonical address:** each language version of a page names itself as canonical, not the Ukrainian one. Public pages (home, terms of use) also name the address of the other language.
- **Sitemap:** the home page and terms of use in both languages, with working addresses.
- **Not indexed:** service steps (password recovery and reset, email confirmation, success screens, finishing sign-up through Google, the Google window, "session is over"). Sign-in and sign-up are indexed.

## Case matrix

| ID | Scenario | Input | Expected |
|----|----------|------|------------|
| HOME-1 | A guest opens the home page | — | Intro, benefits, steps, numbers with time, footer |
| HOME-1 | Buttons | Press | Sign-up or sign-in |
| HOME-5 | A signed-in person opens the home page | Address or logo | The home page with a "Перейти на дашборд" button, without sign-up and sign-in buttons |
| HOME-6 | Sign-in with a password or through Google | From the sign-in page | Dashboard |
| HOME-6 | A signed-in person opens the sign-in or sign-up page | — | Dashboard |
| HOME-7 | An unconfirmed email opens the home page | — | Email confirmation |
| HOME-8 | A guest looks at the header and phone menu | — | No private items, sign-in and sign-up are there |
| HOME-9 | A signed-in person looks at the header and phone menu | — | All five items, as before |
| HOME-2 | Operations added by hand | After a minute, the second reload | The recorded number is higher, from statements the same, a newer time |
| HOME-2 | A statement imported | The same | Both numbers higher |
| HOME-2 | Operations or an account deleted | The same | The numbers are lower |
| HOME-3 | The backend stopped after there were numbers | Regeneration a minute later | The previous numbers and time |
| HOME-3 | The backend is unavailable during the build | — | The build passes, there is no numbers block until the backend answers |
| HOME-4 | No operations | — | Zeros |
| SEO-1 | The home page in both languages | Server HTML | Title and description in its language, canonical address is its own, the other language's address is there |
| SEO-2 | A link to the home page sent in a messenger | `/` or `/en` | A preview with title, description and picture in its language |
| SEO-3 | A search engine reads the sitemap | — | Four addresses (home and terms, two languages), each opens |
| SEO-4 | An English inner page | Server HTML | The canonical address starts with `/en` |
| SEO-5 | A service step | Server HTML | A "do not index" mark |
| INV-1, INV-4 | Numbers | — | Two total counts only: no amounts, descriptions, names or data of individuals |
| INV-2, INV-3 | English, phone | — | Translated, numbers and date by language; no horizontal scrolling |

## Acceptance criteria

- All text, buttons and numbers are in the HTML the server sends, before scripts run.
- In a production build the page for `/uk` and `/en` is static with a revalidation interval of 60 seconds.
- All cases of the matrix hold.

## What the owner checks

On `pnpm build && pnpm start` (ISR is not visible in `pnpm dev`):

1. Open `/uk`, note the numbers and time.
2. Add an operation.
3. A minute later reload: still the old page, header `x-nextjs-cache: STALE`.
4. Reload again: new numbers and time, `HIT`.

The preview (SEO-2) is checked after deploy: a messenger does not see `localhost`. Before deploy set the real site address in `NEXT_PUBLIC_APP_URL`, or canonical addresses and the sitemap will lead to `localhost`.

## Out of scope

- Instant on-demand update after operations change.
- Other numbers (number of people, amounts).
- Registering the site in Google Search Console, structured data, speed optimisation.
- A separate design project: existing styles are used.

## Known consequence

The numbers are public. While there is one user, the "total statistics" are the owner's number of operations.
