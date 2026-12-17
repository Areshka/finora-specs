---
title: 'Backend: a person manages categories in a grid'
story: story-a-person-manages-categories-in-a-grid.md
status: done
translated: true
---

# Backend plan (done 2026-12-16)

- Migration `20261216140000_category_key`: `categories.key`, set on existing starting ones by name.
- `category.service`: `update`, `listWithKeys`; `preview-import` looks up by key, then by name.
- `PATCH /api/v1/categories/{id}`; `openapi.json` regenerated.
- Checks: `pnpm typecheck`, `lint`, `build`, `test` (189/189).
