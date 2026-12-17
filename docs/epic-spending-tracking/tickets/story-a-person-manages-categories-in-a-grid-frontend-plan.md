---
title: 'Frontend: a person manages categories in a grid'
story: story-a-person-manages-categories-in-a-grid.md
status: done
translated: true
---

# Frontend plan (done 2026-12-16)

- `views/categories` — the grid; `views/category-form`; addresses `/categories/new`, `/categories/[id]/edit`.
- `features/manage-category`: `CategoryForm`, `useSaveCategory`, deletion from the editing page.
- Checks: `pnpm typecheck`, `lint`, `test:ci`; e2e on Chrome — 127 passed, 24 skipped, 5 old failures (`sign-in`, `language`, `recovery`).
