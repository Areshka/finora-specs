---
title: 'Бекенд: гість читає, що вміє Finora'
type: feature
ticket: '5'
repo: finora-backend
created: '2026-12-16'
status: built
translated: false
baseline_revision: '00f470c'
risk: medium
context:
  - docs/epic-spending-tracking/tickets/story-a-guest-reads-what-finora-does.md
  - docs/epic-spending-tracking/tickets/story-a-guest-reads-what-finora-does-architecture.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Намір

**Стосується:** HOME-2, HOME-4, INV-1, INV-4.

**Проблема:** сторінці гостей нема звідки взяти живі числа.

**Підхід:** публічний `GET /api/v1/stats/public` з двома загальними кількостями.

## Межі

**Завжди:** лише два числа; жодне поле операції не читається.

**Ніколи:** суми, описи, кількість людей, дані окремого акаунта; нові таблиці чи міграції.

## Матриця випадків

| ID | Сценарій | Очікуване |
|----|----------|-----------|
| HOME-2 | Запит без токена | 200, два цілі числа |
| HOME-2 | Додано вручну | Записаних +1, з виписок без змін |
| HOME-2 | Імпорт N рядків | Обидва +N |
| HOME-2 | Видалення операції, відміна імпорту | Числа зменшуються |
| HOME-4 | Порожня база | Нулі |
| INV-1 | Операції двох акаунтів | Спільна сума, без поділу |

</frozen-after-approval>

## Code Map

`../finora-backend`, нова гілка від `origin/develop`:

- `src/use-cases/stats/public-stats.use-case.ts`, `stats.module.ts` — нові; два `operation.count` (усі; `importId: { not: null }`)
- `src/presentation/controllers/stats.controller.ts`, `dto/stats.dto.ts` — нові; без guard-ів; поля `recorded`, `imported`
- `src/app.module.ts` — модуль і контролер
- `test/stats.spec.ts` — новий, за зразком `dashboard.spec.ts`
- `openapi.json`

## Завдання

- [x] Use case, модуль, DTO, контролер
- [x] `pnpm generate:openapi`
- [x] Тести за матрицею; спільна тестова база, тому порівнювати приріст, а не абсолютні числа

**Критерії приймання:**
- WHEN anyone requests the public totals, the API shall return the number of operations and the number of imported ones, and nothing else.

## Перевірка

`pnpm docker:deps`, `pnpm db:migrate`, далі `pnpm typecheck`, `pnpm lint`, `pnpm build`, `pnpm test`. Бази власника не чіпати: тести на тимчасових контейнерах на інших портах.

## Implementation Notes

- Гілка `feat/public-stats` від `origin/develop` (2026-12-16), не закомічено.
- `pnpm typecheck`, `eslint`, `generate:openapi`, `build`, `test` (192/192) на тимчасових контейнерах. Міграцій немає.
