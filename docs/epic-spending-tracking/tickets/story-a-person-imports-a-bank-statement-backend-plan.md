---
title: 'Бекенд: сторінки списку операцій місяця'
type: feature
ticket: '1'
repo: finora-backend
created: '2026-12-15'
status: built
translated: false
baseline_revision: 'e6af581e856956a5a2f0551c0858a89a2598d567'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
  - docs/epic-spending-tracking/tickets/story-a-person-imports-a-bank-statement.md
  - docs/epic-spending-tracking/tickets/story-a-person-imports-a-bank-statement-architecture.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Намір

**Зачіпає:** REQ-10, REQ-23, INV-1, INV-4.

**Проблема:** `GET /operations?month=` віддає весь місяць одним списком; на сотнях операцій відповідь і малювання важчі, ніж потрібно.

**Підхід:** список місяця віддається сторінками по 25; підсумки доходу й витрат рахуються по всьому місяцю. Решта імпорту (`preview`, `imports`, дублікати, ліміти) вже збудована за планом [story-a-person-imports-a-bank-statement-plan.md](story-a-person-imports-a-bank-statement-plan.md) і не змінюється.

## Межі

**Завжди:** розмір сторінки 25 (рішення власника, 2026-12-15). Підсумки — по всьому місяцю, без переказів. Порядок `occurredAt` за спаданням, потім `id` (стабільний). Чужі операції ніколи не потрапляють у відповідь (INV-1). У логах немає сум, описів і номерів карток (INV-4).

**Ніколи:** змінювати `preview` та `imports`; пагінація імпорту; фільтри й пошук; нові таблиці.

## Матриця випадків

| ID | Сценарій | Вхід | Очікувано | Помилка |
|----|----------|------|-----------|---------|
| REQ-23 | Місяць із 60 операціями | `page=1`, `2`, `3` | 25, 25 і 10 операцій; `total` 60; порядок без пропусків і повторів | — |
| REQ-23 | Підсумки | Сторінка 2 місяця з доходами й витратами | `totals` рахуються по всіх 60, не по сторінці; перекази ні в чому | — |
| REQ-23 | `page` не вказано | `?month=2026-11` | Сторінка 1 | — |
| REQ-23 | Сторінка за межами | `page=99` | `data` порожній, `total` той самий | — |
| REQ-23 | Некоректна сторінка | `page=0`, `page=abc` | Нічого не читається | 422 |
| REQ-23 | Порожній місяць | Місяць без операцій | `data` порожній, `total` 0, підсумки `0.00` | — |
| INV-1 | Чужий акаунт | Другий акаунт просить той самий місяць | Порожньо, `total` 0 | — |

</frozen-after-approval>

## Code Map

Backend `../finora-backend` (гілка `feat/import-statement` або нова від `origin/develop`, якщо та вже злита):
- `src/use-cases/finance/list-operations.use-case.ts` — зараз `findMany` на весь місяць і підсумки із завантажених рядків
- `src/presentation/dto/operation.dto.ts` — `OperationMonthQuery`, `OperationMonthResponse`
- `src/presentation/controllers/operation.controller.ts`
- `test/finance.spec.ts` — тест місяця («lists one month, newest first, and an empty month»)
- `prisma/schema/operation.prisma` — індекс `(userId, occurredAt)` вже є

## Завдання

- [x] `list-operations.use-case.ts` — `skip/take` для сторінки, `count` для `total`, окремий агрегат (`groupBy type`, сума суми) для підсумків; порядок `occurredAt desc, id asc`
- [x] `operation.dto.ts` — запит: `page` (ціле ≥ 1, за замовчуванням 1); відповідь: `page`, `pageSize`, `total`; `pnpm generate:openapi`
- [x] `test/finance.spec.ts` — кожен рядок матриці; наявний тест місяця підлаштувати; перевірка логів (INV-4) лишається

**Критерії приймання:**
- REQ-23: WHEN a person opens a month of 60 operations, the API shall return them in pages of 25, 25 and 10, with the totals of all 60.
- INV-1: WHEN another account asks for the month, the API shall return nothing.
- INV-4: WHEN the journeys run at `LOG_LEVEL=debug`, the logs shall contain no amount, description or card number.

## Нотатки реалізації

- `page` обмежено 1 000 000, щоб `skip` не переповнювався (у плані не було).
- Відповідь має `page`, `pageSize` (25), `total`; у схемі відповіді задано мінімуми (1, 1, 0).
- Перевірено: backend 107 API-тестів, `typecheck`, `lint`, `build`, `generate:openapi` — усе проходить; запускалося в копії репозиторію на тимчасових контейнерах.
- Лишається: фронтенд-план.

## Журнал змін плану

## Журнал рев'ю

- низьке / patch — пагінований маршрут не входив у перевірку логів (INV-4): у тест логів додано запит `page=2`.
- низьке / patch — тест не доходив до порядку за `id` при однаковому `occurredAt`: додано тест із 30 операціями на одну секунду.
- низьке / patch — у схемі відповіді `page`, `pageSize`, `total` без мінімумів: додано, `openapi.json` оновлено.
- низьке / відхилено — три читання без спільного знімка можуть на мить розійтися при одночасному імпорті: дані одного власника змінюються лише його ж запитами, а виправлення потребує транзакції.
- відхилено — порожні розділи й невідмічені завдання плану: це облік плану, не дефект коду; закрито тут.

## Нотатки до дизайну

- Підсумки не рахуються із завантажених рядків: інакше вони залежали б від сторінки.
- Індекс `(userId, occurredAt)` покриває вибірку місяця; `id` у сортуванні — лише для стабільності порядку.
- Фронтенд-план залежить від нового `openapi.json`: спершу збирається цей план.

## Перевірка

**Команди:**
- backend `pnpm docker:deps && pnpm db:migrate && pnpm typecheck && pnpm lint && pnpm build && pnpm test && pnpm generate:openapi` — очікувано: проходить

**Ручні перевірки:**
- Немає; перевірка на справжній виписці лишається в сторі.
