---
title: 'Фронтенд: сторінки у списку перегляду й у списку місяця'
type: feature
ticket: '1'
repo: finora-frontend
after: story-a-person-imports-a-bank-statement-backend-plan.md
created: '2026-12-15'
status: built
translated: false
baseline_revision: 'a8f9e67b30d0db721644fe817876f2a7a04a3810'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
context:
  - docs/epic-spending-tracking/tickets/story-a-person-imports-a-bank-statement.md
  - docs/epic-spending-tracking/tickets/story-a-person-imports-a-bank-statement-architecture.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Намір

**Зачіпає:** REQ-10, REQ-16, REQ-23, INV-2, INV-3.

**Проблема:** список перегляду імпорту й список місяця малюють усі рядки одразу; на сотнях операцій сторінка гальмує.

**Підхід:** обидва списки по 25 рядків на сторінку. Список місяця й категорії читаються на сервері в `page.tsx` і йдуть у view пропсами, без `useQuery` (за зразком Cardbid, див. архітектуру, «Серверне читання»). Місяць ділить API (`?month=&page=`), перегляд ділить сам фронтенд, бо `preview` віддає все цілим. Спершу вимірюється вартість малювання, потім — після змін. Збудований імпорт описано в [story-a-person-imports-a-bank-statement-plan.md](story-a-person-imports-a-bank-statement-plan.md).

## Межі

**Завжди:** розмір сторінки 25 (рішення власника, 2026-12-15). Місяць і сторінка — в адресі. Вибрані категорії зберігаються за номером у повному списку, тож перехід між сторінками їх не губить. «Без категорії: N» рахується по всьому списку. Тексти через react-intl, українська й англійська. Без горизонтальної прокрутки на телефоні (INV-3).

**Ніколи:** `useQuery` для читання цих сторінок; стор; віртуалізація; зміни API; керування категоріями (сторі 2); дашборд (сторі 3).

## Матриця випадків

| ID | Сценарій | Вхід | Очікувано |
|----|----------|------|-----------|
| REQ-10 | Перегляд на 60 операцій | Завантажити виписку | Сторінка 1 із 3, 25 рядків; зверху зведення по всіх 60 |
| REQ-16 | Категорії на різних сторінках | Вибрати категорію на сторінці 1, перейти на 2 і назад | Вибір збережено |
| REQ-16 | Відсутня категорія на іншій сторінці | Зберегти, коли витрата без категорії лише на сторінці 3 | Збереження зупинено, відкрито сторінку 3, рядок позначено |
| REQ-12 | Збереження всього списку | Підтвердити перегляд із 3 сторінок | Збережено всі 60, а не лише видиму сторінку |
| REQ-23 | Місяць на 60 операцій | Відкрити місяць | Сторінка 1 із 3; підсумки по всіх 60 |
| REQ-23 | Адреса | Оновити сторінку, натиснути «назад» | Той самий місяць і та сама сторінка |
| REQ-23 | Перехід між сторінками | Натиснути «наступна» | Попередній список лишається приглушеним, поки сервер віддає нову сторінку; після — нова |
| REQ-23 | Перший вхід і прямий перехід | Відкрити `/operations?month=…&page=2` напряму | Сторінка одразу з даними від сервера (без спінера в самому view) |
| REQ-23 | Сторінка за останньою | Відкрити `page=9` при 3 сторінках | Перенаправлення на сторінку 3 |
| REQ-12 | Після збереження | Підтвердити перегляд | Перехід на місяць зі свіжими даними (без застарілого кешу) |
| INV-2, INV-3 | Англійська на вузькому екрані | Пройти перегляд і місяць | Переклад, без горизонтальної прокрутки |

</frozen-after-approval>

## Code Map

Frontend `../finora-frontend` (гілка `feat/import-statement` або нова від `origin/develop`; `next-env.d.ts` змінений власником — не чіпати):
- `src/shared/services/api/api-types.ts` — лише `pnpm generate:api-types` після нового `openapi.json` бекенду
- `app/[locale]/(app)/(finance)/operations/page.tsx`, `import/page.tsx`, новий `operations/loading.tsx` — серверне читання; зразок: `/home/omoskalenko/projects/cardbid/app-monorepo/apps/web/app/[locale]/(app)/account/listings/page.tsx` і `src/views/account/listings`
- `app/[locale]/(app)/account/my-account/page.tsx` — наявний серверний приклад у цьому проєкті
- `src/shared/hooks/use-pagination.ts`, `use-transition-with-progress.ts`, `src/shared/schemas/search-params` — вже є
- `src/entities/operation/api/api.ts` — `getOperations` для сервера (через `setAuthorization`), без `OPERATIONS_QUERY_KEY`
- `src/views/operations/ui/operations.tsx` — приймає дані пропсами
- `src/features/import-statement/model/use-import-statement.ts` — стан перегляду, вибір категорій за номером рядка
- `src/features/import-statement/ui/import-statement.tsx`, `ui/review-row.tsx`
- `src/shared/components/ui/pagination.tsx`, `src/shared/components/common/pagination-controller.tsx` — перевірити, чи підходять
- `src/application/locales/` — uk і en
- `e2e/tests/import.spec.ts`, `e2e/helpers/statement.ts`; навички `fe-architecture`, `fe-api`, `fe-intl`, `fe-ui-styling`

## Завдання

**Виконання:**
- [x] Виміряти до змін: перегляд зі 500 операцій (час до появи рядків, кількість вузлів DOM, пам'ять); записати числа в Нотатки реалізації
- [x] `api-types.ts` — `pnpm generate:api-types` з нового `openapi.json`
- [x] `entities/operation` — `page` у запиті
- [x] Серверне читання: `operations/page.tsx` (`force-dynamic`, `searchParams`, сесія, запит, пропси), `import/page.tsx` (категорії пропсом), `operations/loading.tsx`; прибрати `useQuery`, ключі, `placeholderData`, інвалідацію
- [x] `views/operations` — дані пропсами; сторінки через `usePagination` + `useTransitionWithProgress`; сторінка за останньою — `redirect` на сервері; «сторінка X з Y»; підсумки з відповіді
- [x] Після збереження імпорту — перехід на місяць, що читається заново
- [x] `features/import-statement` — сторінки по 25 на клієнті; вибір за номером у повному списку; при збереженні відкривається сторінка першого рядка без категорії; зведення по всьому списку
- [x] Вартість малювання: якщо після пагінації рядок усе ще важкий — відкласти наповнення випадного списку до відкриття; записати числа «після»
- [x] `locales` — нові тексти uk і en
- [x] `e2e/tests/import.spec.ts` — підлаштувати під серверне читання (нові рядки матриці: прямий перехід, сторінка за останньою, після збереження); рядки матриці; виписка на 60 операцій (вигадана), обидві мови, телефон

**Критерії приймання:**
- REQ-23: WHEN a person opens a month of 60 operations, the web app shall show 25 on the first page, and the totals of all 60.
- REQ-16: WHEN an expense without a category is on another page, the web app shall stop saving and open that page.
- REQ-12: WHEN a person confirms a review of 3 pages, the month shall show all of its operations.
- INV-3: WHILE the screen is phone-sized, both lists and their page controls shall work without horizontal page scroll.

## Нотатки реалізації

- Вимірювання (Chrome 1280 px, dev-сервер, перегляд 500 операцій, одна категорія на рядок): до — рядки з'явилися за ~4170 мс, 5977 вузлів DOM, ~317 МБ купи JS; після (25 рядків) — ~680 мс, 781 вузол, ~60 МБ. Відкладати наповнення випадного списку не довелося.
- `PaginationController` підійшов; додано react-intl для «Назад/Далі» й підпису навігації, `aria-current` для кнопок, на телефоні тексти кнопок лише для скрінрідерів.
- Список місяця: сторінка в адресі (`&page=N`, перша без параметра), перехід між сторінками через `router.push`, місяць — `replace` зі скиданням сторінки.
- Серверне читання: `operations/page.tsx` і `import/page.tsx` — `force-dynamic`, `getServerSession` + `searchParams`/`params` через `Promise.all`, запит із токеном; категорії беруться там само й ідуть пропсами (`Operations`, `Import` → `ImportStatement`). Розбір адреси й `operationsPath` лежать у `entities/operation/lib/operations-query.ts`. Сторінка за останньою — `redirect` на сервері (з урахуванням мови з `params.locale`); гілка «такої сторінки немає» у view прибрана. Помилку читання показує наявний `app/[locale]/(app)/error.tsx` (власного стану помилки у view більше немає). `operations/loading.tsx` — скелет (`OperationsLoading`).
- `useQuery`, `OPERATIONS_QUERY_KEY`, `placeholderData`, інвалідацію й кеш категорій прибрано; у `use-import-statement` лишилися лише `useMutation`. Після збереження — `router.push` на місяць: сторінка `force-dynamic`, тож читається заново, `router.refresh()` не потрібен.
- Перехід між сторінками й місяцями — `startTransition` із `useTransitionWithProgress`; `isPending` приглушує список і ставить `aria-busy`. Посилання сторінок — `createUrl` з `usePagination`.
- e2e: запит до API робить сервер, тож `page.route` на `/api/v1/operations` більше не діє; затримка тепер на RSC-запит (`/operations?...page=2&_rsc=`). Додано перевірки: браузер не викликає `/api/v1/operations` і `/categories`; пряме відкриття `page=2` віддає рядки в HTML відповіді; після збереження в інший місяць повернення на попередній показує свіжі дані.
- Тести e2e запускалися через тимчасовий конфіг із системним Chrome (браузери Playwright 1.66 не встановлені); конфіг не лишився в репозиторії.
- `'use client'` опущено до листків: `Operations` і `Import` тепер серверні (суми, дати, список, «Сторінка X з Y» форматує `getServerIntl` з мовою зі сторінки), `OperationSummary` без хуків приймає готові рядки; клієнтськими лишилися `MonthSwitcher`, `OperationsPagination`, тонкі `OperationsPending`/`OperationsList` (спільний `isPending` для приглушення списку), `ImportForm`, `ImportStatement`, `ReviewRow`.

## Журнал змін плану

## Журнал рев'ю

Перший прохід (клієнтський `useQuery`) — застарів після переходу на серверне читання; його знахідки (`keepPreviousData` між місяцями, сторінка за останньою) закриті самою зміною: серверна сторінка не підставляє чужий місяць, а `redirect` веде на останню сторінку.

Прохід по серверному читанню:

- відхилено — `getServerSession` нібито обертає refresh-токен без збереження: `renew` у бекенді токен не обертає (оновлює лише `lastUsedAt`), і так само читає `my-account`.
- відкладено — прострочений токен без сесії дає загальний екран помилки, а не перехід на вхід: так само поводиться наявний шаблон; `proxy.ts` ловить випадок без сесії. Окреме завдання для всіх серверних сторінок.
- прийнято — типовий місяць береться за годинником сервера (поблизу півночі 1-го числа на сервері в UTC може показати попередній місяць); у адресі користувач може вказати місяць явно. Виправлення потребує часового поясу користувача.
- прийнято — «назад» після кількох перемикань місяців пропускає їх (`replace`, як заплановано); сторінки в межах місяця працюють із «назад».
- прийнято — помилка читання категорій тепер дає загальну сторінку помилки, а не часткову сторінку (рішення архітектури).
- відхилено — відсутній мапер у `entities/operation` (вигляд відповіді вже придатний для view), порядок імпортів (lint проходить), відмова API для сторінки за останньою (бекенд віддає 200 з порожнім `data`).
