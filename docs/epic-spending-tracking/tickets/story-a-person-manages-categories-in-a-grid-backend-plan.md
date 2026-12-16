---
title: 'Бекенд: людина керує категоріями в сітці'
story: story-a-person-manages-categories-in-a-grid.md
status: done
translated: false
---

# Бекенд-план (зроблено 2026-12-16)

- Міграція `20261216140000_category_key`: `categories.key`, наявним стартовим за назвою.
- `category.service`: `update`, `listWithKeys`; `preview-import` шукає за ключем, потім за назвою.
- `PATCH /api/v1/categories/{id}`; `openapi.json` перегенеровано.
- Перевірки: `pnpm typecheck`, `lint`, `build`, `test` (189/189).
