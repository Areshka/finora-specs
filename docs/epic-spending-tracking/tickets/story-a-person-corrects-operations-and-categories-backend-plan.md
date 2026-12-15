---
title: 'Бекенд: ручні операції, категорії, збіг із ручною та скасування імпорту'
type: feature
ticket: '2'
repo: finora-backend
created: '2026-12-15'
status: built
translated: false
baseline_revision: '8d34f82996e06c4f82d4a3b9d8189e31960695c7'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
context:
  - docs/epic-spending-tracking/tickets/story-a-person-corrects-operations-and-categories.md
  - docs/epic-spending-tracking/tickets/story-a-person-corrects-operations-and-categories-architecture.md
  - docs/epic-spending-tracking/tickets/story-a-person-imports-a-bank-statement-architecture.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Намір

**Зачіпає:** REQ-03, REQ-04, REQ-05, REQ-07, REQ-08, REQ-09, REQ-18, REQ-19, INV-1, INV-4.

**Проблема:** людина не може додати, змінити чи видалити операцію, керувати категоріями, відповісти на збіг із ручною операцією або скасувати імпорт.

**Підхід:** за затвердженою архітектурою: необов'язкові `sourceKey` і `importId`, таблиця `IgnoredSourceKey`, нові ендпоінти операцій, категорій і імпортів, `possibleMatch` у `preview` і `sameAsOperationId` в `imports`. Збудований імпорт зі сторі 1 не ламається.

## Межі

**Завжди:** чужі дані ніколи не потрапляють у відповідь і не змінюються, чужий `id` — 404 (INV-1). Видалення й скасування — одна транзакція; ті, що торкаються ключів, беруть `FOR NO KEY UPDATE` на рядок акаунта, як підтвердження імпорту. У логах немає сум, описів, назв категорій і номерів карток (INV-4). `sourceKey` ніколи не змінюється.

**Ніколи:** перейменування й порядок категорій; пакетні операції; відновлення видаленого; пошук і фільтри; зміна форми існуючих відповідей `preview`/`imports` понад додані поля.

## Матриця випадків

Рядки матриці сторі, усі з тим самим «очікувано». API-тести перевіряють кожен; браузерні рядки (INV-2, INV-3) — у фронтенд-плані.

| ID | Сценарій | Очікувано |
|----|----------|-----------|
| REQ-03 | Готівкова витрата, дохід без категорії | Збережено в місяці дати |
| REQ-03 | Витрата без категорії; сума `0`, `-5`; сума понад межу; дата поза 2000–2100; опис понад 500 | 422, нічого не збережено |
| REQ-04 | Зміна ручної й імпортованої | Нові значення; імпортовану повторне завантаження не дублює |
| REQ-04 | Витрата ↔ дохід | Категорія очищена / обов'язкова |
| REQ-04 | Дата в інший місяць; час доби імпортованої зберігається | Операція в новому місяці |
| REQ-04 | Переказ: змінити тип | 422; дату, суму, опис змінити можна |
| REQ-05 | Видалення; видалення імпортованої й повторне завантаження | Немає; не повертається |
| REQ-07 | Нова категорія; дубль без урахування регістру й пробілів; порожня; понад 100 | Створено; 409; 422; 422 |
| REQ-08 | Видалення порожньої | Зникає |
| REQ-09 | Використана без `moveTo` | 409 з кількістю операцій |
| REQ-09 | Використана з `moveTo` | Операції й запам'ятані отримувачі переходять |
| REQ-09 | `moveTo` — та сама або чужа категорія | 422 / 404, нічого не змінено |
| REQ-18 | Збіг: той самий тип і сума, ±2 дні | `preview` дає `possibleMatch`; 3 дні або інша сума — ні |
| REQ-18 | Дві ручні й один рядок | Одна пропозиція; друга вільна |
| REQ-18 | `sameAsOperationId` | Рядок не зберігається, ключ ігнорується; повторне завантаження не питає |
| REQ-18 | `sameAsOperationId` невалідний (чужа, не ручна, не збіг, двічі) | 409, нічого не збережено |
| REQ-19 | Скасування одного з двох імпортів | Лише його операції зникають; ручні лишаються |
| REQ-19 | Скасування й повторне завантаження | Операції з'являються знову |
| REQ-19 | Список імпортів | Дата й кількість; скасований зникає; до 100 |
| INV-1 | Другий акаунт: зміна, видалення, скасування за чужими `id` | 404, нічого не змінилося |
| INV-4 | Нові маршрути на `LOG_LEVEL=debug` | У логах немає сум, описів, назв категорій, карток |

</frozen-after-approval>

## Code Map

Backend `../finora-backend` (нова гілка від `origin/develop`):
- `prisma/schema/operation.prisma` — `sourceKey`, `importId` необов'язкові; нова модель `IgnoredSourceKey`; нова міграція (також `CREATE UNIQUE INDEX … (userId, lower(name))` на `categories`)
- `src/use-cases/finance/` — нові `create-operation`, `update-operation`, `delete-operation`, `create-category`, `delete-category`, `list-imports`, `cancel-import`; змінюються `preview-import.use-case.ts` (збіги, ігноровані ключі), `confirm-import.use-case.ts` (`sameAsOperationId`, ігноровані ключі), `operation-rules.ts`, `saved-operations.ts`, `category.service.ts`, `finance.module.ts`
- `src/presentation/controllers/{operation,category,import}.controller.ts`, `src/presentation/dto/` — нові DTO й `@SensitiveData()`
- `test/finance.spec.ts` (або нові файли поряд); `openapi.json` — `pnpm generate:openapi`

## Завдання

- [x] Схема й міграція: `sourceKey`/`importId` необов'язкові, `IgnoredSourceKey`, унікальний індекс `lower(name)`; перевірити, що наявні запити (дублікати, `list-operations`) працюють із `NULL`
- [x] Операції: `POST`, `PUT`, `DELETE`; правила суми, дати, опису, типу, переказу; видалення імпортованої додає ключ в `IgnoredSourceKey` під блокуванням акаунта
- [x] Категорії: `POST` (обрізання, регістр, 1–100), `DELETE` із `moveTo`, перенос операцій і `PayeeCategory`, 409 із кількістю, 409 на гонці зовнішнього ключа
- [x] Іконка категорії (додано після схвалення змін у сторі): `Category.icon` (необов'язкова), міграція, набір ключів у `category-icons.ts`, `icon` у `POST`/відповідях, 422 на невідомий ключ; `pnpm generate:openapi`; тести
- [x] Імпорти: `GET /imports` (групування за `importId`, до 100), `DELETE /imports/{id}` (404 для чужого або вже скасованого)
- [x] `preview-import`: підрахунок дублікатів з урахуванням ігнорованих ключів; `possibleMatch` (тип, сума, ±2 дні за календарною датою, жадібно від найближчої, одна ручна — одному рядку, переказів немає)
- [x] `confirm-import`: `sameAsOperationId` з повторною перевіркою (409), ключ в `IgnoredSourceKey`, рядок не зберігається; дублікати з ігнорованими
- [x] DTO й контролери; `pnpm generate:openapi`
- [x] Тести: кожен рядок матриці; тест логів (INV-4) із новими маршрутами; наявні тести сторі 1 проходять без змін

**Критерії приймання:**
- REQ-03: WHEN a person submits a date, amount and a category for an expense, the API shall save the operation in the month of that date.
- REQ-09: IF the deleted category has operations and no other category is given, THEN the API shall refuse and name how many operations it holds.
- REQ-18: WHEN an uploaded row matches a manual operation and the person says they are the same, the API shall keep only the manual operation and not ask again on the next upload.
- REQ-19: WHEN a person cancels an import, the API shall remove every operation of that import and no manual one.
- INV-1: WHEN another account uses the identifiers of the first account, the API shall refuse and change nothing.
- INV-4: WHEN the journeys run at `LOG_LEVEL=debug`, the logs shall contain no amount, description, category name or card number.

## Нотатки реалізації

- Збудовано в окремому worktree гілки `feat/correct-operations-and-categories` (від `origin/develop`, `8d34f82`); комітів немає.
- Перевірено: backend 140 API-тестів (було 107, нових 33 у `test/corrections.spec.ts`), `typecheck`, `lint` (без попереджень), `build`, `generate:openapi` — усе проходить; запускалося на тимчасових контейнерах.
- Гонка «операція додається, поки категорія видаляється»: зовнішній ключ `operations_categoryId_fkey` має `ON DELETE SET NULL`, тож помилка `P2003` не виникає, а операція мовчки лишилась би без категорії. Замість «409, спробуйте ще раз» категорію беруть блокуванням рядка: запис операції, зміна й підтвердження імпорту — `FOR SHARE`, видалення категорії — `FOR UPDATE`. Видалення чекає запис, а запис у вже видалену категорію отримує 422 «Unknown category». Архітектура про 409 тут уточнюється, поведінка для людини та сама (нічого не губиться).
- `OperationResponse.categoryId` у `openapi.json` генерувався як масив рядків; виправлено через `ApiProperty({ type: String, nullable: true })` — тепер `["string","null"]`, як у списку місяця.
- `alreadyImported` у відповіді `imports` не рахує рядки, названі «та сама» з ручною: вони й не збережені, й не імпортовані раніше.
- `PUT /operations/{id}` бере те саме блокування акаунта, що й підтвердження імпорту, щоб `sameAsOperationId` не перевірявся по операції, яку зараз міняють.
- Тест логів (INV-4): число `7351` шукається лише як окреме слово; раніше воно випадково збігалося всередині випадкових шістнадцяткових ідентифікаторів запитів і тест іноді падав.

## Журнал змін плану

## Журнал рев'ю

- середнє / patch — гонка видалення категорії лишала б операцію без категорії (ключ `ON DELETE SET NULL`), тест її не перевіряв: блокування рядків категорій, тест перевіряє, що в усіх операцій категорія — та, куди переносили.
- середнє / patch — `categoryId` відповіді `POST`/`PUT` у `openapi.json` був масивом: виправлено.
- низьке / patch — у тесті логів лишився відлагоджувальний вивід значень: прибрано.
- низьке / patch — `alreadyImported` рахував рядки «та сама»: виправлено разом із тестом.
- низьке / patch — `PUT` не брав блокування акаунта: взяв.
- низьке / patch — тест «до 100 імпортів» не перевіряв, що це найновіші: перевіряє тепер.
- відхилено — відсутній тест на другу зміну дати імпортованої операції й на перенос категорії без запам'ятаних отримувачів: перша зміна вже перевіряє час доби, другий випадок не змінює жодної гілки коду.

## Нотатки до дизайну

- Список імпортів береться групуванням за `importId`, таблиці імпортів немає: скасований імпорт зникає сам.
- `IgnoredSourceKey` — одна таблиця для двох причин (видалення, «та сама»): для підрахунку дублікатів різниці немає.
- Фронтенд-план залежить від нового `openapi.json`: спершу збирається цей план.

## Перевірка

**Команди:**
- backend `pnpm docker:deps && pnpm db:migrate && pnpm typecheck && pnpm lint && pnpm build && pnpm test && pnpm generate:openapi` — очікувано: проходить

**Ручні перевірки:**
- Немає; перевірка на справжній виписці лишається в сторі 1. Порти 3000, 3001, 5432, 6379 зайняті іншим: перевірку робити в копії репозиторію на тимчасових контейнерах.
