---
title: 'Фронтенд: ручні операції, категорії, питання про збіг і список імпортів'
type: feature
ticket: '2'
repo: finora-frontend
after: story-a-person-corrects-operations-and-categories-backend-plan.md
created: '2026-12-15'
status: built
baseline_revision: cb9e0ea8b7c014ea6dcec987ce42e3a80498cd99
translated: false
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
context:
  - docs/epic-spending-tracking/tickets/story-a-person-corrects-operations-and-categories.md
  - docs/epic-spending-tracking/tickets/story-a-person-corrects-operations-and-categories-architecture.md
  - docs/epic-spending-tracking/tickets/story-a-person-imports-a-bank-statement-frontend-plan.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Намір

**Зачіпає:** REQ-03, REQ-04, REQ-05, REQ-07, REQ-08, REQ-09, REQ-18, REQ-19, INV-2, INV-3.

**Проблема:** у вебзастосунку немає ні додавання, зміни й видалення операцій, ні керування категоріями, ні питання про збіг із ручною операцією, ні скасування імпорту.

**Підхід:** за затвердженою архітектурою. Читання лишається серверним у `page.tsx` без `useQuery`; дії — `useMutation` і `router.refresh()`. Нові сторінки «Категорії» й «Імпорти», форма й меню в рядках списку місяця, питання про збіг у перегляді імпорту. Будується від `openapi.json` бекенду.

## Межі

**Завжди:** серверне читання, дані пропсами; `'use client'` якомога нижче; `FormattedMessage` за замовчуванням. Тексти uk і en; назви категорій не перекладаються. Без горизонтальної прокрутки на телефоні (INV-3). Видалення й скасування — лише після підтвердження. Відповідь на збіг обов'язкова до збереження.

**Ніколи:** `useQuery` для читання; стор; зміни API; перейменування й порядок категорій; пошук і фільтри.

## Матриця випадків

| ID | Сценарій | Очікувано |
|----|----------|-----------|
| REQ-03 | «Додати операцію»: витрата з категорією; дохід без категорії | Операція в списку свого місяця |
| REQ-03 | Витрата без категорії; сума `0` | Помилка біля поля, нічого не збережено |
| REQ-04 | «Змінити» ручну й імпортовану | Список показує нові значення |
| REQ-04 | Переказ | Тип недоступний для зміни; дата, сума, опис — доступні |
| REQ-05 | «Видалити» → підтвердити; скасувати діалог | Операція зникає; без підтвердження нічого |
| REQ-05 | Видалити останню операцію сторінки | Показано попередню сторінку |
| REQ-07 | Додати категорію; дубль | З'являється; повідомлення про дубль |
| REQ-08, REQ-09 | Видалити порожню; видалити використану | Зникає; діалог просить іншу категорію й показує кількість операцій |
| REQ-18 | Перегляд з рядком-збігом | Показано ручну операцію й питання «Так / Ні»; без відповіді збереження зупинено, відкрито сторінку першого такого рядка |
| REQ-18 | «Так» / «Ні» | Лишається одна / дві операції |
| REQ-19 | Сторінка імпортів: скасувати | Підтвердження; імпорт зникає зі списку, його операцій немає в місяці |
| INV-2, INV-3 | Англійська на вузькому екрані | Переклад, без горизонтальної прокрутки |

</frozen-after-approval>

## Code Map

Frontend `../finora-frontend` (нова гілка від `origin/develop`; `next-env.d.ts` змінений власником — не чіпати):
- `src/shared/services/api/api-types.ts` — лише `pnpm generate:api-types` із нового `openapi.json`
- `app/[locale]/(app)/(finance)/` — нові `categories/page.tsx` (+`loading.tsx`) і `imports/page.tsx` (+`loading.tsx`); зразок — `operations/page.tsx`
- `src/entities/{operation,category}` — типи й виклики API; новий `entities/import`
- `src/features/` — нові `manage-operation` (форма, меню, видалення), `manage-category`, `cancel-import`; змінюється `import-statement` (питання про збіг, `sameAsOperationId`, відповіді за номером у повному списку)
- `src/views/operations`, нові `views/categories`, `views/imports`
- `src/widgets/layouts/main/config/navigation.ts` — «Категорії», «Імпорти»
- `src/shared/components/ui/` — перевірити наявні шторку/діалог, форму, меню; `sheet.tsx`
- `src/application/locales/` — uk і en; `e2e/tests/` — нові сценарії поряд із `import.spec.ts`, `e2e/helpers/statement.ts`; навички `fe-architecture`, `fe-api`, `fe-intl`, `fe-ui-styling`

## Завдання

- [x] `api-types.ts` — `pnpm generate:api-types`
- [x] `entities` — типи й виклики API (операції, категорії, імпорти)
- [x] `features/manage-operation` — форма додавання й зміни (шторка на телефоні, діалог на комп'ютері), меню «Змінити» / «Видалити», діалог підтвердження; `useMutation` і `router.refresh()`
- [x] `views/operations` — кнопка «Додати операцію» й меню в рядках
- [x] `categories/page.tsx` і `views/categories` — список, додавання, видалення; діалог вибору іншої категорії з кількістю операцій
- [x] `imports/page.tsx` і `views/imports` — список і «Скасувати» з підтвердженням
- [x] `features/import-statement` — `possibleMatch`, питання «Так / Ні», відповіді за номером у повному списку, зупинка збереження з переходом на сторінку першого рядка без відповіді, `sameAsOperationId`
- [x] Навігація, `locales` (uk і en), помилки API (409, 422) біля поля або діалогом
- [x] e2e: рядки матриці; виписка з рядком-збігом (вигадана); обидві мови, телефон; наявні тести сторі 1 проходять

**Критерії приймання:**
- REQ-03: WHEN a person submits a valid expense, the web app shall show it in the list of its month.
- REQ-09: WHEN a person deletes a category that has operations, the web app shall ask for another category and show how many operations move.
- REQ-18: WHEN an uploaded row matches a manual operation, the web app shall ask whether they are the same and stop saving until it is answered.
- REQ-19: WHEN a person confirms cancelling an import, the web app shall remove it from the list and its operations from the month.
- INV-3: WHILE the screen is phone-sized, every new page, form and dialog shall work without horizontal page scroll.

## Нотатки реалізації

Після рев'ю додано за проханням власника (поза початковим планом; поведінка записана в сторі й архітектурі):
- Поле дати в формі операції — `shared/components/ui/date-picker.tsx` (Popover + shared Calendar) зі story, замість `type="date"`.
- Успішні тостери: додати/змінити/видалити операцію, додати/видалити категорію, скасувати імпорт.
- Картка «Різниця» місяця в `views/operations`.
- Вибір місяця й року в `month-switcher.tsx` (попап із двома `Select`).
- Іконка категорії (зміни в сторі й архітектурі схвалено): вибір у формі додавання (`ToggleGroup`), `getCategoryIcon` бере `icon` з API або підбирає за назвою; іконки на сторінці категорій і в бейджі операції; `api-types.ts` перегенеровано; e2e на іконку.
- Сесія з сервера в `SessionProvider`, кольори карток, списку й категорій, оновлені скелетони — за проханням власника.

## Журнал змін плану

## Журнал рев'ю

## Review Triage Log

| Знахідка | Вердикт | Маршрут | Доказ |
|---|---|---|---|
| Усі «Так» → кнопка збереження вимкнена | high | patch (виправлено) | `disabled={!added}` не враховував рядки зі «Так»; тепер `toSave` |
| Фокус на «Так» після «Ні» без категорії | medium | patch (виправлено) | фокус на `match-yes` лише без відповіді |
| `maxLength` 600 проти 500 | low | patch (виправлено) | змінено на 500 |
| Відповідь стирає позначку рядка | low | відхилено | `save()` позначає знову; лише UX |
| Помилки видалення/скасування не перекладені, 404 лишає застарілий список | medium | defer | дефолтний `handleApiError`; окрема зміна |
| Розбір кількості з англійського тексту 409; порожній вибір при єдиній категорії | medium | defer | працює з поточним бекендом; потрібен код помилки в API |
| Дата імпорту без `timeZone` на сервері | low | defer | перевірити потребу |
| Remount форми через `useBreakpoint` | maybe-false | відхилено | форма монтується лише відкритою; e2e проходить |
| `MonthSwitcher` перенесено | low | відхилено | косметика |

## Перевірка

**Команди:**
- frontend `pnpm typecheck && pnpm lint && pnpm test && pnpm build && pnpm e2e` — очікувано: проходить (три відомі старі падіння mobile-chrome: language, recovery, sign-in; на чистому `develop` вони теж падають)

**Ручні перевірки:**
- Немає; перевірка на справжній виписці лишається в сторі 1. Порти 3000, 3001, 5432, 6379 зайняті іншим: збірку й e2e робити в копії репозиторіїв на тимчасових контейнерах.
