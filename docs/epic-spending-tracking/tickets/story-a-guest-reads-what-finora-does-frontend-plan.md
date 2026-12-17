---
title: 'Frontend: a guest reads what Finora does'
type: feature
ticket: '5'
repo: finora-frontend
after: story-a-guest-reads-what-finora-does-backend-plan.md
created: '2026-12-16'
status: built
translated: true
baseline_revision: '1b748ee'
risk: medium
context:
  - docs/epic-spending-tracking/tickets/story-a-guest-reads-what-finora-does.md
  - docs/epic-spending-tracking/tickets/story-a-guest-reads-what-finora-does-architecture.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** HOME-1–HOME-4, REQ-02, INV-2, INV-3.

**Problem:** the home page for guests is a placeholder.

**Approach:** a server page with ISR (`revalidate = 60`) and numbers from `GET /api/v1/stats/public`.

## Boundaries

**Always:** all content in the server HTML; texts through react-intl; styles from `shared/styles`.

**Never:** reading cookies, headers, session or query parameters on the page; a client request for the numbers; changes to `proxy.ts` and the header.

## Case matrix

Rows HOME-1–HOME-4, REQ-02, INV-2, INV-3 of the story.

</frozen-after-approval>

## Code Map

**Dependency:** `develop` reads the session in the root layout, and then no page is static. This is removed on `feat/errors-and-security-headers`, so take the frontend branch after it is merged, or from it.

`../finora-frontend`, a new branch (for ESLint and FSD — skills `fe-architecture`, `fe-api`, `fe-intl`, `fe-ui-styling`):

- `app/[locale]/(app)/(main)/page.tsx` — `export const revalidate = 60`, pass the language from `params`
- `src/entities/stats/` — a new slice: `api/` (`sessionClient.GET`, `signal: AbortSignal.timeout(5000)`), `ui/` numbers block, `index.ts`
- `src/views/home/ui/` — intro, benefits, steps, numbers block, footer (`SwitchLanguage`, link to `/terms-and-conditions`)
- `src/shared/services/api/api-types.ts` — `pnpm generate:api-types` only
- `src/application/locales/` — `pnpm translations`, Ukrainian and English texts
- `e2e/tests/home.spec.ts` — new; `smoke.spec.ts` looks for «Головна», update; run `language.spec.ts`

## Tasks

- [x] API types
- [x] The `stats` slice. `openapi-fetch` does not throw on non-2xx: check `error` and throw yourself
- [x] Error: during the build (`process.env.NEXT_PHASE === 'phase-production-build'`) return "no data", otherwise rethrow so the previous page stays
- [x] Page: numbers through `formatNumber`, time through `formatDate` with the page's language and `timeZone: 'Europe/Kyiv'`
- [x] Texts and translations
- [x] Unit: the block with and without data; e2e of a guest: content, buttons, English, phone

**Acceptance criteria:**
- WHEN a guest opens the home page, the web app shall serve its whole content in the HTML.
- WHILE the production build runs, the web app shall regenerate the home page at most once a minute.
- IF the totals cannot be read during regeneration, THEN the web app shall keep serving the previous page.

## Verification

- `pnpm typecheck`, `pnpm lint`, `pnpm test:ci`
- `pnpm build` with the backend stopped passes (this is how CI builds)
- `pnpm build` with the backend: the output shows `/uk` and `/en` with Revalidate 1m
- `pnpm start`: `curl -sI localhost:3001/uk` — `x-nextjs-cache`; `STALE`, then `HIT` after the numbers change; stop the backend and make sure the numbers stay
- `pnpm e2e` for `home`, `smoke`, `language`

## Implementation Notes

- Branch `feat/guest-home` from `feat/errors-and-security-headers` (2026-12-16), not committed.
- `ui/link` does not render on the server (it reads a client context), so the link to the terms is a `Button asLink`.
- `typecheck`, `lint` (2 old warnings), `test:ci` 43/43; the build with the API off passes, `/uk` and `/en` have revalidate 60.
- ISR on temporary servers: `STALE`, then `HIT` with new numbers; with the API off the previous ones stay.
- e2e `home`, `smoke`, `language` on Chrome: 9 of 10. `language` on desktop fails on the request counter (>20); the old page on the base branch makes 27 requests. The likely cause is the menu guests now see.

## Change: a signed-in person sees the home page (HOME-5–HOME-7)

Replaces "Never: changes to `proxy.ts`" above. Does not concern the backend.

- [x] `proxy.ts`: serve `/` to a signed-in person with a confirmed email; navigation from the sign-in and sign-up pages goes to `/dashboard`
- [x] `views/home`: a client component of the first screen's buttons; the text "Go to the dashboard" in two languages
- [x] e2e: a signed-in person sees the home page and the button; sign-in leads to the dashboard; update tests that expect navigation from `/` (`dashboard`, `google`, `account`, `import`)

Results (2026-12-16, not committed):

- A new design of the first screen, steps and numbers block; a signed-in person sees the home page with a button to the dashboard.
- `typecheck`, `lint`, `test:ci` 43/43. e2e `home`, `smoke`, `sign-in` on Chrome pass.
- `account` and the narrow phone in `dashboard` fail the same way on the base branch `fed11fe`; `language` fails there too (request counter).
- The home page no longer has the bottom block with the language switcher and terms (removed from `home.tsx`), so `language` now stops at looking for the switcher. The story still requires it; waiting for the owner's decision.
- Owner decision (2026-12-16): the language switcher goes into the site's common footer. `language`, `home`, `smoke`, `sign-in`: 21 of 22, desktop `language` only on the request counter (22 against a threshold of 20). The language selector in `account.spec.ts` is narrowed to `main`.

## Change: search engines and link previews (SEO-1–SEO-5)

Approved by the owner on 2026-12-16. The earlier changes are already in `develop` (PR finora-frontend#18), so the branch is new, from `develop`. Does not concern the backend. Details are in the architecture, section "Metadata (SEO)".

Code Map:

- `src/shared/services/intl/page-metadata.ts` — language prefix in `canonical` and `og:url`; options for `hreflang`, picture and `noindex`
- `src/shared/lib/sitemap.ts`, `app/common/sitemap.ts` — take a path; entries for the home page and terms in both languages
- `app/[locale]/(app)/(main)/page.tsx` — `generateMetadata`; `revalidate = 60` stays
- `app/[locale]/(app)/terms-and-conditions/page.tsx` — turn on `hreflang`
- `noindex`: `forgot-password`, `forgot-password/verify-code`, `reset-password`, `reset-password/success`, `sign-up/verify-email`, `sign-up/success`, `sign-up/google`, `google-popup`, `session-is-over` (has no metadata yet)
- `public/static/og/uk.png`, `en.png` — new, 1200×630
- `src/application/locales/` — `pnpm translations`, title and description from the story
- `e2e/tests/home.spec.ts` — home page metadata

Tasks:

- [x] One localised-address function for metadata and sitemap, with unit tests of both languages
- [x] `createPageMetadata`: `canonical`, `og:url`, `hreflang` (`uk`, `en`, `x-default`), `og:image`, `twitter:card`, `noindex`
- [x] Sitemap: four addresses without a doubled domain
- [x] Home page metadata and texts in two languages
- [x] Preview pictures in the style of the first screen; show the owner before commit (waiting for their look)
- [x] `noindex` on service pages
- [x] e2e of a guest: title, `canonical`, `hreflang` of the home page

Verification: `pnpm typecheck`, `pnpm lint`, `pnpm test:ci`, `pnpm e2e` for `home`; `pnpm build` — `/uk` and `/en` keep Revalidate 1m; check SEO-1, SEO-3, SEO-4, SEO-5 in the built HTML and `/common/sitemap.xml`.

Results (2026-12-16, branch `feat/guest-home-seo`, not committed):

- `proxy.ts`: `robots.txt`, `sitemap.xml` and `common/` returned 404 because the language router rewrote them; they are now excluded from it.
- `typecheck`, `lint` (2 old warnings), `test:ci` 46/46; the build passes, `/uk` and `/en` have revalidate 60.
- SEO-1, SEO-3, SEO-4, SEO-5 checked on built pages. SEO-2 — only after deploy.
- e2e of a guest in `home` (Chrome, dev server): 4 of 4. The test with sign-up was not run: these changes do not touch the home page of a signed-in person.

## Change: guest menu (HOME-8, HOME-9)

Approved by the owner on 2026-12-17. The SEO changes are already in `develop` (PR finora-frontend#19), branch `feat/guest-menu` from `develop`. Replaces "Never: changes to the header" above.

- [x] `widgets/layouts/main/ui/desktop-navigation.tsx`, `mobile-navigation.tsx`: items only for a signed-in person
- [x] Unit: both menus in three session states
- [x] e2e `home`: a guest has no private links, a signed-in person has them

Verification: `pnpm typecheck`, `pnpm lint`, `pnpm test:ci`, `pnpm e2e` for `home`.

Results (2026-12-17, not committed):

- `typecheck`, `lint` (2 old warnings), `test:ci` 49/49.
- e2e of a guest in `home` on desktop and phone (Chrome, dev server, a statistics stub instead of the backend): 10 of 10.
- The signed-in menu check was added to e2e but not run: the Finora backend was not running. HOME-9 is covered by a unit test.
