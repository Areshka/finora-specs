---
title: 'Frontend: dashboard, refunds, the month of an income and operation search'
type: feature
ticket: '3'
repo: finora-frontend
after: story-a-person-reads-the-month-on-a-dashboard-backend-plan.md
created: '2026-12-16'
status: built
translated: true
baseline_revision: '79a84ec'
risk: medium
context:
  - docs/epic-spending-tracking/tickets/story-a-person-reads-the-month-on-a-dashboard.md
  - docs/epic-spending-tracking/tickets/story-a-person-reads-the-month-on-a-dashboard-architecture.md
  - docs/epic-spending-tracking/tickets/story-a-person-corrects-operations-and-categories-frontend-plan.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** REQ-02, REQ-21, REQ-22, REQ-24–REQ-30, INV-2, INV-3.

**Problem:** there is no dashboard, refund mark, moving of an income or search; the home page does not lead a signed-in person further.

**Approach:** per the approved architecture, from the backend's `openapi.json`. Reading on the server in `page.tsx` without `useQuery`; changes through `useMutation` and `router.refresh()`.

## Boundaries

**Always:** `'use client'` as low as possible; every text in uk and en, category names are not translated; no horizontal scroll on a phone; a sign and a bar are never the only carrier of meaning — the amount is visible as text.

**Never:** a store; `useQuery` for reading; API changes; `recharts` for the chart; home page content for a guest; a refund mark on the import review.

## Case matrix

| ID | Scenario | Expected |
|----|----------|-----------|
| REQ-02 | `/` and sign-in — signed in; guest; unconfirmed email; `/en` | Dashboard; home page; email confirmation; English dashboard |
| INV-1 | A guest on `/dashboard` | Sign-in |
| REQ-21 | "This is a refund" in the income form, with a category / without; remove it | Mark in the list; the dashboard changes |
| REQ-21 | Refunds exceed expenses | Amounts with a "−" sign on both pages; a row without a bar |
| REQ-22 | "Count in month" | Navigation to the chosen month; the mark and the real date |
| REQ-24 | Category, amount, part of the name; reload; "back"; page 2 | Conditions kept, the list matches |
| REQ-24 | Nothing found; "Reset"; "from" > "to"; change of month | A message; all operations; an explanation by the field; conditions removed |
| REQ-25–28 | A month with known sums; without income | Totals, bars and percentage; no percentage |
| REQ-29 | The current and a past month | There is a limit / there is none |
| REQ-30 | Two months with expenses | Both amounts and the difference |
| — | An empty month | Zeros, a hint leading to import and manual entry |
| INV-2, INV-3 | English, a narrow screen | Translated, no horizontal scroll |

</frozen-after-approval>

## Code Map

Frontend `../finora-frontend`, a new branch from `origin/develop` (`next-env.d.ts` is changed by the owner — do not touch):

- `src/shared/services/api/api-types.ts` — `pnpm generate:api-types` only
- `app/[locale]/(app)/(finance)/dashboard/{page,loading}.tsx`; `operations/page.tsx` — filters from the address
- `proxy.ts`; `src/widgets/layouts/main/config/navigation.ts`
- `src/entities/dashboard` (new); `src/entities/operation` — `operations-query.ts`, `api.ts`
- `src/features/` — `switch-month` (from `views/operations/ui/month-switcher.tsx`), `filter-operations` (new); `manage-operation`
- `src/shared/components/common/` — a shared pending state of a transition (from `operations-pending.tsx`)
- `src/views/{dashboard,operations}`
- `src/application/locales/`; `e2e/tests/dashboard.spec.ts`; existing e2e that expect `/` after sign-in
- skills `fe-architecture`, `fe-api`, `fe-forms`, `fe-intl`, `fe-ui-styling`

## Tasks

- [x] `pnpm generate:api-types`; types and calls in `entities`
- [x] The current month in Kyiv instead of server time in `parseOperationsSearchParams`
- [x] The month switcher and pending state below `views`; the path is a string prop (a function cannot be passed from a server component)
- [x] `views/dashboard`: totals, percentage, daily limit, comparison, category bars, empty state
- [x] `proxy.ts` and navigation: `/` → `/dashboard`, `/dashboard` protected, "Dashboard" first
- [x] `features/manage-operation`: "This is a refund", category, "Count in month"; request body with the new fields; navigation to the month the operation counts in; a description over 500 characters does not block saving if unchanged
- [x] `views/operations`: marks "Refund", "Counted in …"; remove `Math.abs` of expenses
- [x] `features/filter-operations`: fields, delay for text, address, "Reset", number found, empty result
- [x] `locales` (uk and en)
- [x] e2e: the matrix rows, two languages, phone; existing scenarios pass

**Acceptance criteria:**
- REQ-02: WHEN a signed-in person opens the home page, the web app shall show the dashboard.
- REQ-24: WHEN a person searches or filters, the web app shall list only matching operations and keep the conditions after a reload.
- REQ-26: The web app shall show the month's expenses by category with a bar and the amount as text.
- INV-3: WHILE the screen is phone-sized, the dashboard, filters and form shall work without horizontal page scroll.

## Verification

- `pnpm typecheck && pnpm lint && pnpm test:ci && pnpm build && pnpm e2e` — passes, except the known old failures on mobile-chrome (language, recovery, sign-in). If the ports are taken, run in a copy of the repositories on temporary containers.

## Implementation Notes (2026-12-16)

- Branch `feat/month-dashboard` from `develop` `79a84ec`, not committed.
- `LogoutButton` and the profile link between `md` and `lg` show icons only: with a fifth menu item the label "My profile" wrapped onto two lines (the name stays for screen readers).
- The design system's `Link` does not render in a server component, so the dashboard uses `LinkBase` with `linkStyles`.
- Empty search conditions are not sent to the API: `querySerializer` writes every key it gets, and the backend answered 422.
- Fixed on the way: an unchanged description over 500 characters no longer blocks saving.
- e2e: a new `dashboard.spec.ts`; in existing tests sign-in leads to `/dashboard`, and checks of choice lists are narrowed to the right one (the operations page now has its own category choice).

**Checks:** typecheck, lint (0 errors, 2 old warnings), test:ci (33/33), build — pass. e2e on system Chrome (chromium, mobile-chrome) against the branch backend on temporary containers: `dashboard.spec.ts` passes; in the full run 115 passed, 24 skipped, 5 failed:

- mobile-chrome `language`, `recovery`, `sign-in` (REQ-11, 16) — known old ones;
- `sign-in` (REQ-14, 15) on chromium and mobile-chrome — fails the same way on a clean `origin/develop`.

After the full run two tests were added to `dashboard.spec.ts` (second page and "back", removing a refund); only that file was run.

**Not checked:** firefox, webkit, mobile-safari (browsers of the needed version are not installed); skipped tests, including the changed expectations in `google.spec.ts`; there was no independent code review.

## Code Review

### 2026-12-16

Both repositories together: 3 need a decision, 5 patches, 0 deferred, 7 rejected.

- [x] [Review][Decision] A wrong amount in a field silently blocks search and category. Options: (a) apply the valid conditions without the wrong bound; (b) leave as is. Decided: (a), done; a wrong bound keeps the previous value, as the story requires.
- [ ] [Review][Decision] Decision 9: the production proxy log settings are in neither repository — the owner's action before release.
- [x] [Review][Patch] The search timer is not cancelled by "Reset" or a change of month or page and brings back the old conditions or month [src/features/filter-operations/model/use-filters.ts]
- [x] [Review][Patch] An address edited by hand (a wrong UUID, `%00`) gives an error page [src/entities/operation/lib/operations-query.ts]
- [x] [Review][Patch] An error message with `response.url` can write the search text into the web server log (INV-4) [src/shared/services/api/middleware.ts]
- [x] [Review][Patch] Missing checks: `/` with an unconfirmed email, the difference with negative expenses, the form body, a long description, a wrong address and the Kyiv month, redirect past the last page with filters, switching the month on the dashboard, actions while typing [e2e, vitest]
- [x] [Review][Patch] Minor: a comma in the amount field is replaced with a dot; `toContainText('3')` proves nothing; a needless export `toMonth`

**Rejected:**
- An empty date breaks the month choice — not true: the calendar is `required`, there is always a date.
- `logging.fetches.fullUrl` writes the search to logs — not true: dev server only; the web app has no Sentry or analytics.
- A month with transfers only has no hint — not true: the story speaks of a month without operations.
- "Count in month" is not tied to the fields — minor; fixing it changes the API of a shared component.
- "Add an operation" on an empty dashboard does not open the form for that month — minor; the story requires only the navigation.
- A category deleted between two reads is labelled "Refunds without a category" — minor, a race only.

**After the patches:** typecheck, lint, test:ci (41/41), build — pass; e2e on Chrome (chromium, mobile-chrome) — 124 passed, 24 skipped, 5 old failures.

**Colours and charts (2026-12-16, at the owner's request):** coloured cards, a pie chart, bars in category colours; `getCategoryColor` takes the number from the API on the dashboard, in operations and categories. e2e on Chrome: 125 passed, 24 skipped, 5 old failures.
The add-category form has a colour choice (18 circles, optional).
The month switcher is replaced with two lists, month and year (the owner's choice).
