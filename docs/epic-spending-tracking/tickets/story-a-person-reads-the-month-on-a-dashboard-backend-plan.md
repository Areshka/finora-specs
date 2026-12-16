---
title: 'Бекенд: дашборд, повернення, місяць доходу та пошук операцій'
type: feature
ticket: '3'
repo: finora-backend
created: '2026-12-16'
status: built
translated: false
baseline_revision: '65e2b93'
risk: medium
context:
  - docs/epic-spending-tracking/tickets/story-a-person-reads-the-month-on-a-dashboard.md
  - docs/epic-spending-tracking/tickets/story-a-person-reads-the-month-on-a-dashboard-architecture.md
  - docs/epic-spending-tracking/tickets/story-a-person-corrects-operations-and-categories-architecture.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Намір

**Стосується:** REQ-21, REQ-22, REQ-24, REQ-25–REQ-30, INV-1, INV-4.

**Проблема:** API не знає повернень і перенесення доходу, не шукає операції й не рахує дашборд.

**Підхід:** за затвердженою архітектурою. Імпорт, ручне внесення й категорії сторі 1–2 не ламаються.

## Межі

**Завжди:** чужі дані не потрапляють у відповідь і не змінюються (INV-1); у логах немає сум, описів, тексту пошуку (INV-4); `sourceKey` не змінюється; гроші — десяткові числа.

**Ніколи:** ліміти по категоріях; пошук по всіх місяцях; позначка повернення в `preview` / `imports`; перенесення повернення в інший місяць.

## Матриця випадків

| ID | Сценарій | Очікуване |
|----|----------|-----------|
| REQ-21 | Дохід 100 з `isRefund` і категорією / без | Доходи без нього; витрати менші на 100; сума в категорії / без категорії |
| REQ-21 | Повернень більше за витрати | Витрати й сума категорії від’ємні |
| REQ-21 | `isRefund` з витратою чи переказом; чужа категорія | 422, нічого не змінено |
| REQ-21 | Зняти позначку; змінити тип на витрату | Категорія очищена / обов’язкова; позначки немає |
| REQ-21 | Позначити імпортоване й завантажити виписку знову | Позначка є, дубліката немає |
| REQ-21 | Видалити категорію з поверненням через `moveTo` | Повернення переходить |
| REQ-22 | Зарплата 27.11 з `incomeMonth` грудень | Список, підсумки й дашборд грудня її мають, листопада — ні |
| REQ-22 | `incomeMonth` = місяць дати | Зберігається без перенесення |
| REQ-22 | `incomeMonth` у витрати чи повернення; поза 2000–2100 | 422 |
| REQ-24 | `categoryId`; `amountFrom`/`amountTo` по модулю; `search` українською іншим регістром; разом | Лише відповідні; `total` — знайдені, `totals` — за весь місяць |
| REQ-24 | `%`, `_` у `search` | Звичайні символи |
| REQ-24 | `amountFrom` > `amountTo`; не число; `search` довший за 100 | 422 |
| REQ-25–27 | Місяць із відомими сумами й переказом | Підсумки збігаються зі списком; сума категорій = витратам |
| REQ-28 | Без доходу; витрати більші за дохід; витрати від’ємні | `null`; 150; 0 |
| REQ-29 | 3 дні із сьогодні, залишок 300; від’ємний; інший місяць | `100.00`; `0.00`; `null` |
| REQ-29 | Ніч на перше число за Києвом | «Сьогодні» — київське |
| REQ-30 | Два місяці; попередній порожній | Обидві суми й різниця; `0.00` |
| INV-1 | Другий акаунт: дашборд, фільтр за чужою категорією | Лише своє; порожньо |
| INV-4 | Пошук успішний і з помилкою при `LOG_LEVEL=debug` | У логах немає query |
| — | `PUT` імпортованої з незміненим описом понад 500 | Зберігається; новий опис понад 500 — 422 |

</frozen-after-approval>

## Code Map

Бекенд `../finora-backend`, нова гілка від `origin/develop`:

- `prisma/schema/operation.prisma` — `isRefund`, `incomeMonth`, індекс `(userId, incomeMonth)`; нова міграція
- `src/use-cases/finance/operation-rules.ts` (або сусідній файл) — `inMonth`, `monthTotals`, відсоток, денний ліміт, київське «сьогодні»
- `src/use-cases/finance/` — новий `dashboard.use-case.ts`; змінюються `list-operations`, `create-operation`, `update-operation`, `manual-operation`, `listed-operation`, `finance.module`
- `src/presentation/` — новий `controllers/dashboard.controller.ts` і `dto/dashboard.dto.ts`; `dto/operation.dto.ts`, `controllers/operation.controller.ts`
- `src/infrastructure/common/interceptors/rest-logging.interceptor.ts`, `common/filters/base.exception.filter.ts`, `bootstrap/application.bootstrap.ts`
- `test/dashboard.spec.ts` (новий), за зразком `corrections.spec.ts`; `openapi.json`

## Завдання

- [x] Схема й міграція; наявні дані не змінюються
- [x] `inMonth` і `monthTotals`; `list-operations` на них (витрати зі знаком; опис у DTO `totals` виправити)
- [x] `POST` / `PUT`: `isRefund`, `incomeMonth`, категорія повернення, правила 422; відповіді з новими полями
- [x] `PUT`: незмінений опис понад 500 символів приймається
- [x] Фільтри `GET /operations`; перевірити тестом, чи Prisma екранує `%` і `_`, і якщо ні — екранувати
- [x] `GET /api/v1/dashboard` з guard-ами й `@SensitiveData()`
- [x] Логи: `url` і `referer` без query для чутливих контролерів; `path` без query в логах фільтра помилок; Sentry без `query_string`
- [x] `pnpm generate:openapi`; перевірити, що nullable-поля не стали масивами (як було з `categoryId`)
- [x] Тести: кожен рядок матриці; денний ліміт і київське «сьогодні» — на чистих функціях з переданою датою; наявні тести проходять

**Критерії приймання:**
- REQ-21: WHEN a person marks incoming money as a refund, the API shall subtract it from expenses and not count it as income.
- REQ-22: WHEN a person assigns an income to another month, the API shall count and list it in that month only.
- REQ-24: WHEN filters are given, the API shall return only matching operations and totals of the whole month.
- REQ-29: WHEN the current month is requested, the API shall return the free balance divided by the days left in Kyiv time.
- INV-4: WHEN a search runs at `LOG_LEVEL=debug`, the logs shall contain no search text or amount.

## Implementation Notes

- Гілка `feat/month-dashboard` від `origin/develop` (`65e2b93`), не закомічено. Міграція `20261216095510_month_dashboard`; dev-база власника не мігрована.
- Перевірено на тимчасових контейнерах (5433, 6380, 1027/8027): `typecheck`, `lint`, `build`, `generate:openapi`, 185 тестів (нові — `test/dashboard.spec.ts`).
- Понад план: у відповіді дашборда є `operationCount` (потрібен порожньому стану); query прибрано з `path` і в тілі відповіді про помилку, не лише в логах; Sentry не збирає також параметри запитів до бази та локальні змінні.
- `%`, `_` і `\` у пошуку екрануються в `list-operations`; тест це перевіряє.
- Незалежного код-рев’ю не було.

## Перевірка

- `pnpm docker:deps && pnpm db:migrate && pnpm typecheck && pnpm lint && pnpm build && pnpm test && pnpm generate:openapi` — проходить. Якщо порти зайняті — у копії репозиторію на тимчасових контейнерах.

## Design Notes

- Викладати разом з фронтендом: старий фронтенд при `PUT` скинув би позначку повернення й перенесення, бо `PUT` замінює значення повністю.
- План фронтенду спирається на новий `openapi.json`, тому цей будується першим.

## Code Review

### 2026-12-16

Обидва репозиторії разом: 3 потребують рішення, 5 виправлень, 0 відкладено, 7 відхилено.

- [x] [Review][Decision] `PUT` без `isRefund`/`incomeMonth` стирає позначку повернення й перенесений місяць — стара вкладка чи старий фронтенд зроблять це мовчки. Варіанти: (а) без полів лишати збережене; (б) вимагати поля; (в) лишити. Вирішено: (а), зроблено.
- [x] [Review][Patch] Тести: перенесення місяця через `PUT`, значення денного ліміту, `Referer` без умов пошуку в логах [test/dashboard.spec.ts]
- [x] [Review][Patch] Місяць 2100 приймається для доходу, але не читається; зайвий `.refine`; опис поля каже 500 при межі 5000 [src/presentation/dto/operation.dto.ts:24,93-105]

**Відхилено:**
- Порожня дата ламає вибір місяця — неправда: календар `required`, дата завжди є.
- `logging.fetches.fullUrl` пише пошук у логи — неправда: лише dev-сервер; Sentry чи аналітики у веб-застосунку немає.
- Місяць лише з переказами без підказки — неправда: історія говорить про місяць без операцій.
- «Count in month» не прив'язаний до полів — дрібне; виправлення змінює API спільного компонента.
- «Додати операцію» з порожнього дашборда не відкриває форму за той місяць — дрібне; історія вимагає лише переходу.
- Видалена між двома читаннями категорія підписана як «Повернення без категорії» — дрібне, лише гонка.

**Після виправлень:** typecheck, lint, build, generate:openapi, test (186/186) — проходять.

**Колір категорії (2026-12-16, на прохання власника):** `categories.color` (1…18), міграція `20261216120000_category_color` роздає наявним за порядком списку; новій — найменш ужитий; `color` у відповідях API. typecheck, lint, build, test (187/187) проходять.
Вибір кольору: `POST /api/v1/categories` приймає необов’язковий `color`.
