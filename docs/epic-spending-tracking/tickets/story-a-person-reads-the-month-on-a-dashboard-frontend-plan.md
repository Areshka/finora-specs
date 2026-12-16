---
title: 'Фронтенд: дашборд, повернення, місяць доходу та пошук операцій'
type: feature
ticket: '3'
repo: finora-frontend
after: story-a-person-reads-the-month-on-a-dashboard-backend-plan.md
created: '2026-12-16'
status: built
translated: false
baseline_revision: '79a84ec'
risk: medium
context:
  - docs/epic-spending-tracking/tickets/story-a-person-reads-the-month-on-a-dashboard.md
  - docs/epic-spending-tracking/tickets/story-a-person-reads-the-month-on-a-dashboard-architecture.md
  - docs/epic-spending-tracking/tickets/story-a-person-corrects-operations-and-categories-frontend-plan.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Намір

**Стосується:** REQ-02, REQ-21, REQ-22, REQ-24–REQ-30, INV-2, INV-3.

**Проблема:** немає дашборда, позначки повернення, перенесення доходу й пошуку; головна сторінка не веде залогіненого далі.

**Підхід:** за затвердженою архітектурою, з `openapi.json` бекенду. Читання на сервері в `page.tsx` без `useQuery`; зміни — `useMutation` і `router.refresh()`.

## Межі

**Завжди:** `'use client'` якомога нижче; усі тексти uk та en, назви категорій не перекладаються; на телефоні без горизонтальної прокрутки; знак і смуга не єдиний носій значення — суму видно текстом.

**Ніколи:** store; `useQuery` для читання; зміни API; `recharts` для діаграми; вміст головної для гостя; позначка повернення на перевірці імпорту.

## Матриця випадків

| ID | Сценарій | Очікуване |
|----|----------|-----------|
| REQ-02 | `/` і вхід — залогінений; гість; непідтверджена пошта; `/en` | Дашборд; головна; підтвердження пошти; англійський дашборд |
| INV-1 | Гість на `/dashboard` | Вхід |
| REQ-21 | У формі доходу «Це повернення» з категорією / без; зняти | Позначка в списку; дашборд змінюється |
| REQ-21 | Повернень більше за витрати | Суми зі знаком «−» на обох сторінках; рядок без смуги |
| REQ-22 | «Зарахувати на місяць» | Перехід у вибраний місяць; позначка й справжня дата |
| REQ-24 | Категорія, сума, частина назви; перезавантаження; «назад»; сторінка 2 | Умови збережені, список відповідає |
| REQ-24 | Нічого не знайдено; «Скинути»; «від» > «до»; зміна місяця | Повідомлення; всі операції; пояснення біля поля; умови прибрані |
| REQ-25–28 | Місяць із відомими сумами; без доходу | Підсумки, смуги й відсоток; відсотка немає |
| REQ-29 | Поточний і минулий місяць | Ліміт є / немає |
| REQ-30 | Два місяці з витратами | Обидві суми й різниця |
| — | Порожній місяць | Нулі, підказка з переходом до імпорту й ручного внесення |
| INV-2, INV-3 | Англійська, вузький екран | Перекладено, без горизонтальної прокрутки |

</frozen-after-approval>

## Code Map

Фронтенд `../finora-frontend`, нова гілка від `origin/develop` (`next-env.d.ts` змінений власником — не чіпати):

- `src/shared/services/api/api-types.ts` — лише `pnpm generate:api-types`
- `app/[locale]/(app)/(finance)/dashboard/{page,loading}.tsx`; `operations/page.tsx` — фільтри з адреси
- `proxy.ts`; `src/widgets/layouts/main/config/navigation.ts`
- `src/entities/dashboard` (нове); `src/entities/operation` — `operations-query.ts`, `api.ts`
- `src/features/` — `switch-month` (з `views/operations/ui/month-switcher.tsx`), `filter-operations` (нові); `manage-operation`
- `src/shared/components/common/` — спільний стан очікування переходу (з `operations-pending.tsx`)
- `src/views/{dashboard,operations}`
- `src/application/locales/`; `e2e/tests/dashboard.spec.ts`; наявні e2e, що чекають `/` після входу
- навички `fe-architecture`, `fe-api`, `fe-forms`, `fe-intl`, `fe-ui-styling`

## Завдання

- [x] `pnpm generate:api-types`; типи й виклики в `entities`
- [x] Київський поточний місяць замість часу сервера в `parseOperationsSearchParams`
- [x] Перемикач місяця й стан очікування нижче `views`; шлях — рядковий проп (функцію із серверного компонента передати не можна)
- [x] `views/dashboard`: підсумки, відсоток, денний ліміт, порівняння, смуги категорій, порожній стан
- [x] `proxy.ts` і навігація: `/` → `/dashboard`, `/dashboard` захищений, «Дашборд» перший
- [x] `features/manage-operation`: «Це повернення», категорія, «Зарахувати на місяць»; тіло запиту з новими полями; перехід у місяць, де операція рахується; опис понад 500 символів не блокує збереження, якщо не змінений
- [x] `views/operations`: позначки «Повернення», «Зараховано на …»; прибрати `Math.abs` від витрат
- [x] `features/filter-operations`: поля, затримка для тексту, адреса, «Скинути», кількість знайдених, порожній результат
- [x] `locales` (uk та en)
- [x] e2e: рядки матриці, дві мови, телефон; наявні сценарії проходять

**Критерії приймання:**
- REQ-02: WHEN a signed-in person opens the home page, the web app shall show the dashboard.
- REQ-24: WHEN a person searches or filters, the web app shall list only matching operations and keep the conditions after a reload.
- REQ-26: The web app shall show the month's expenses by category with a bar and the amount as text.
- INV-3: WHILE the screen is phone-sized, the dashboard, filters and form shall work without horizontal page scroll.

## Перевірка

- `pnpm typecheck && pnpm lint && pnpm test:ci && pnpm build && pnpm e2e` — проходить, крім відомих давніх падінь на mobile-chrome (language, recovery, sign-in). Якщо порти зайняті — у копії репозиторіїв на тимчасових контейнерах.

## Implementation Notes (2026-12-16)

- Гілка `feat/month-dashboard` від `develop` `79a84ec`, не закомічено.
- `LogoutButton` і посилання на профіль між `md` і `lg` лише з іконками: з п'ятим пунктом меню підпис «Мій профіль» переносився на два рядки (назва лишається для екранних читачів).
- `Link` із дизайн-системи не рендериться в серверному компоненті, тож на дашборді `LinkBase` з `linkStyles`.
- Порожні умови пошуку не передаються в API: `querySerializer` пише кожен отриманий ключ, і бекенд відповідав 422.
- Виправлено за дорогою: незмінений опис понад 500 символів більше не блокує збереження.
- e2e: новий `dashboard.spec.ts`; у наявних тестах вхід веде на `/dashboard`, а перевірки списків вибору звужено до потрібного (на сторінці операцій тепер є свій вибір категорії).

**Перевірки:** typecheck, lint (0 помилок, 2 давні попередження), test:ci (33/33), build — проходять. e2e на системному Chrome (chromium, mobile-chrome) проти бекенду гілки на тимчасових контейнерах: `dashboard.spec.ts` проходить; у повному прогоні 115 пройшли, 24 пропущені, 5 впали:

- mobile-chrome `language`, `recovery`, `sign-in` (REQ-11, 16) — відомі давні;
- `sign-in` (REQ-14, 15) на chromium і mobile-chrome — падає так само на чистому `origin/develop`.

Після повного прогону додано два тести в `dashboard.spec.ts` (друга сторінка й «назад», зняття повернення); прогнано лише цей файл.

**Не перевірено:** firefox, webkit, mobile-safari (браузери потрібної версії не встановлені); пропущені тести, зокрема змінені очікування в `google.spec.ts`; незалежного рев'ю коду не було.

## Code Review

### 2026-12-16

Обидва репозиторії разом: 3 потребують рішення, 5 виправлень, 0 відкладено, 7 відхилено.

- [x] [Review][Decision] Хибна сума в полі мовчки блокує пошук і категорію. Варіанти: (а) застосовувати правильні умови без хибної межі; (б) лишити. Вирішено: (а), зроблено; хибна межа лишає попереднє значення, як вимагає історія.
- [ ] [Review][Decision] Рішення 9: налаштування логів прод-проксі немає в жодному репозиторії — це дія власника до релізу.
- [x] [Review][Patch] Таймер пошуку не скасовується «Скинути», зміною місяця чи сторінки й повертає старі умови або місяць [src/features/filter-operations/model/use-filters.ts]
- [x] [Review][Patch] Виправлена вручну адреса (неправильний UUID, `%00`) дає сторінку помилки [src/entities/operation/lib/operations-query.ts]
- [x] [Review][Patch] Повідомлення про помилку з `response.url` може записати текст пошуку в лог веб-сервера (INV-4) [src/shared/services/api/middleware.ts]
- [x] [Review][Patch] Бракує перевірок: `/` з непідтвердженою поштою, різниця при від'ємних витратах, тіло форми, довгий опис, хибна адреса й київський місяць, перенаправлення за останню сторінку з фільтрами, перемикання місяця на дашборді, дії під час набору [e2e, vitest]
- [x] [Review][Patch] Дрібне: кома в полі суми замінюється на крапку; `toContainText('3')` нічого не доводить; зайвий експорт `toMonth`

**Відхилено:**
- Порожня дата ламає вибір місяця — неправда: календар `required`, дата завжди є.
- `logging.fetches.fullUrl` пише пошук у логи — неправда: лише dev-сервер; Sentry чи аналітики у веб-застосунку немає.
- Місяць лише з переказами без підказки — неправда: історія говорить про місяць без операцій.
- «Count in month» не прив'язаний до полів — дрібне; виправлення змінює API спільного компонента.
- «Додати операцію» з порожнього дашборда не відкриває форму за той місяць — дрібне; історія вимагає лише переходу.
- Видалена між двома читаннями категорія підписана як «Повернення без категорії» — дрібне, лише гонка.

**Після виправлень:** typecheck, lint, test:ci (41/41), build — проходять; e2e на Chrome (chromium, mobile-chrome) — 124 пройшли, 24 пропущені, 5 давніх падінь.

**Кольори й діаграми (2026-12-16, на прохання власника):** кольорові картки, кругова діаграма, смуги кольору категорії; `getCategoryColor` бере номер із API на дашборді, в операціях і категоріях. e2e на Chrome: 125 пройшли, 24 пропущені, 5 давніх падінь.
Форма додавання категорії має вибір кольору (18 кружків, необов’язковий).
Перемикач місяця замінено двома списками, місяць і рік (вибір власника).
