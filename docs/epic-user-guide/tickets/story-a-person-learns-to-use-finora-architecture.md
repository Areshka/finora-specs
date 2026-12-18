---
type: architecture
story: story-a-person-learns-to-use-finora
translated: true
---

# Architecture: the user guide

## Shared

- Data: none. No request to the backend, no change to the database or `openapi.json`.
- The page is public and static: it is prepared at build time for both languages (SSG), without ISR, because the content changes only together with the code.
- Address: `/guide` (with the language prefix, like the other pages).
- The screenshots are files in `src/shared/assets/guide/<language>/<name>.jpg`, added to the frontend repository and imported statically, so their names are hashed and their size is read from the file.

## Backend

Unchanged.

## Frontend

- **View:** a new slice `views/guide` with the sections; the route `app/[locale]/(app)/(main)/guide/page.tsx` only returns this view and the metadata.
- **Server data and cache:** none, neither react-query nor fetch.
- **Local state:** only expanding the contents on a phone; no store. The state is a plain `useState` in a small client component; the rest of the page is on the server.
- **Address:** a section anchor (`#import`), no query.
- **Rendering cost:** more than 9 sections of static text; images through `next/image` with sizes and `loading="lazy"` below the first screen so that CLS does not grow.
- **Texts:** all through react-intl, keys `guide.*`; long paragraphs are separate messages, not built from pieces.
- **Fit with `fe-architecture`:** the `views` layer; the header and footer change in `widgets/layouts/main`; the link from the home page goes in `views/home`.
- **Metadata:** title, description, canonical, alternates — the same way as on the home page; an entry in the sitemap.
- **A11y:** sections are a `section` with `aria-labelledby`; the contents are a `nav` with `aria-label`; every image has alt.
