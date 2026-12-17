---
title: 'Architecture: a guest reads what Finora does'
story: story-a-guest-reads-what-finora-does.md
translated: true
---

# Architecture: a guest reads what Finora does

Behaviour is in the [story](story-a-guest-reads-what-finora-does.md).

## 1. Shared

- `GET /api/v1/stats/public`, without sign-in: two counts — all operations and imported ones (`importId` not empty). Nothing else. No new tables or migrations.
- The frontend server asks for them no more than once a minute per language; a guest's browser does not call the backend.

## 2. Backend

- A separate stats controller and use case with two `count`s; no operation field is read.
- The endpoint is under the existing rate limiter. No cache of its own: two counts over hundreds or thousands of records are cheap; revisit if records grow by orders of magnitude.
- Regenerate `openapi.json`.

## 3. Frontend

- `app/[locale]/(app)/(main)/page.tsx` stays a server one, `revalidate = 60`. The page reads no cookies, headers, session or query parameters, or it becomes dynamic.
- A server `fetch` gets the numbers with the same interval and a timeout, without a token: the existing `sessionClient` (types from `openapi.json`, without the sign-out middleware). React Query and a store are not needed.
- **Fetch error:** during the build it is caught and the page is generated without the block. During regeneration the error is not caught: Next keeps the previous page and tries again. A page without the block, generated during the build, gets the numbers with the first successful regeneration.
- Numbers and time are formatted on the server in the page's language, time in `Europe/Kyiv`, so the browser reformats nothing.
- `views/home` — a composition of server components; the only client one is the existing language switcher. Slices per `fe-architecture`.
- Buttons in the page body are in the HTML at once. The header menu waits for the session in the browser.
- Menu items (`DesktopNavigation`, `MobileNavigation` in `widgets/layouts/main`) render only for `status === 'authenticated'` from `useSession`. They are not in the server HTML, so a guest does not see them even for a moment; for a signed-in person they appear as soon as the session is read. `proxy.ts` and the list of links do not change.
- Tests: e2e — a guest has no private links (desktop and phone), a signed-in person has them.
- `proxy.ts`: only an unconfirmed email is redirected from `/`. A signed-in person is now led from the sign-in and sign-up pages (including `/authorize`, where sign-in goes) to `/dashboard`, not `/`.
- The page is static, so only the browser sees the session: the buttons of the first screen are a client component with `useSession`. The server HTML has the guest buttons; a signed-in person sees them for a moment while the session is read.
- Tests: unit for the numbers block (data, no data); e2e of a guest — content and navigation. ISR is checked by hand on a production build.

### Metadata (SEO)

- The home page gets metadata through the existing `createPageMetadata`; its title is set in full, without the "- Finora" suffix. The language is taken from the address, so the page stays static.
- `createPageMetadata` itself adds the language prefix to the path (`uk` without a prefix, `en` with `/en`) for `canonical` and `og:url`. This fixes every page that already uses it.
- `hreflang` (`uk`, `en`, `x-default` → `uk`) is turned on only for the home page and terms. The sitemap gives the same pairs; the list of languages and the prefix rule are in one place.
- `localizeSitemap` takes a path, not a full address (the domain is doubled now).
- Preview pictures — two static 1200×630 PNGs in `public/static/og/`, one per language: `public/static` does not pass through `proxy.ts`. `og:image` and `twitter:card: summary_large_image`.
- `noindex` — an option of `createPageMetadata` on service pages. `robots.txt` does not forbid them, or a search engine would not see the mark.
- Tests: unit for building addresses (both languages); e2e of a guest — title, `canonical` and `hreflang` of the home page.

## Assumptions

- One frontend instance: the ISR cache is local. With several instances their numbers could differ, and a shared cache would be needed.
