---
title: 'Architecture: a person manages categories in a grid'
story: story-a-person-manages-categories-in-a-grid.md
translated: true
---

# Architecture: a person manages categories in a grid

Behaviour is in the [story](story-a-person-manages-categories-in-a-grid.md). Only what changes is here.

## 1. Shared

- `categories.key` — an optional stable key of a starting category. A migration sets it on existing ones by the exact name; new starting ones get it at once. The import suggestion looks up by `key`, not by name. `key` is not exposed.
- `PATCH /api/v1/categories/{id}`: `name`, `icon` (`null` — by name), `color`; all three are sent. 404 — another's or missing, 409 — the name is taken, 422 — wrong values.
- There is no separate `GET` of one category: the list is enough (tens of records, no pages).

## 2. Backend

- `category.service`: `update`; name uniqueness is the existing index (P2002 → 409). Names are not written to logs.

## 3. Frontend

- Addresses: `/categories` (grid), `/categories/new`, `/categories/[id]/edit`. Server pages; an unknown `id` — `notFound()`.
- `views/categories` — the grid; `views/category-form` — both forms; `features/manage-category` — the shared form of name, icon and colour, deletion.
- After saving or deleting — navigation to `/categories` and `router.refresh()`. No store is needed.
