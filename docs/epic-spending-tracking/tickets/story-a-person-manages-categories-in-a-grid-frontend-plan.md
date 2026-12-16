---
title: 'Фронтенд: людина керує категоріями в сітці'
story: story-a-person-manages-categories-in-a-grid.md
status: done
translated: false
---

# Фронтенд-план (зроблено 2026-12-16)

- `views/categories` — сітка; `views/category-form`; адреси `/categories/new`, `/categories/[id]/edit`.
- `features/manage-category`: `CategoryForm`, `useSaveCategory`, видалення зі сторінки редагування.
- Перевірки: `pnpm typecheck`, `lint`, `test:ci`; e2e на Chrome — 127 пройшли, 24 пропущені, 5 давніх падінь (`sign-in`, `language`, `recovery`).
