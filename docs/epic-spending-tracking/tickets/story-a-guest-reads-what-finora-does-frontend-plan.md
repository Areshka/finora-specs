---
title: 'Фронтенд: гість читає, що вміє Finora'
type: feature
ticket: '5'
repo: finora-frontend
after: story-a-guest-reads-what-finora-does-backend-plan.md
created: '2026-12-16'
status: built
translated: false
baseline_revision: '1b748ee'
risk: medium
context:
  - docs/epic-spending-tracking/tickets/story-a-guest-reads-what-finora-does.md
  - docs/epic-spending-tracking/tickets/story-a-guest-reads-what-finora-does-architecture.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Намір

**Стосується:** HOME-1–HOME-4, REQ-02, INV-2, INV-3.

**Проблема:** головна для гостей — заглушка.

**Підхід:** серверна сторінка з ISR (`revalidate = 60`) і числами з `GET /api/v1/stats/public`.

## Межі

**Завжди:** увесь вміст у серверному HTML; тексти через react-intl; стилі з `shared/styles`.

**Ніколи:** читати на сторінці cookies, заголовки, сесію чи параметри запиту; клієнтський запит чисел; зміни `proxy.ts` і шапки.

## Матриця випадків

Рядки HOME-1–HOME-4, REQ-02, INV-2, INV-3 зі сторі.

</frozen-after-approval>

## Code Map

**Залежність:** `develop` читає сесію в кореневому layout, і тоді жодна сторінка не статична. Це прибрано на `feat/errors-and-security-headers`, тому гілку фронтенду брати після її злиття або від неї.

`../finora-frontend`, нова гілка (для ESLint і FSD — скіли `fe-architecture`, `fe-api`, `fe-intl`, `fe-ui-styling`):

- `app/[locale]/(app)/(main)/page.tsx` — `export const revalidate = 60`, передати мову з `params`
- `src/entities/stats/` — новий слайс: `api/` (`sessionClient.GET`, `signal: AbortSignal.timeout(5000)`), `ui/` блок чисел, `index.ts`
- `src/views/home/ui/` — вступ, переваги, кроки, блок чисел, підвал (`SwitchLanguage`, посилання на `/terms-and-conditions`)
- `src/shared/services/api/api-types.ts` — лише `pnpm generate:api-types`
- `src/application/locales/` — `pnpm translations`, український та англійський тексти
- `e2e/tests/home.spec.ts` — новий; `smoke.spec.ts` шукає «Головна», оновити; `language.spec.ts` прогнати

## Завдання

- [x] Типи API
- [x] Слайс `stats`. `openapi-fetch` не кидає на не-2xx: перевіряти `error` і кидати самому
- [x] Помилка: під час збірки (`process.env.NEXT_PHASE === 'phase-production-build'`) повернути «немає даних», інакше кинути далі, щоб лишилася попередня сторінка
- [x] Сторінка: числа через `formatNumber`, час через `formatDate` з мовою сторінки та `timeZone: 'Europe/Kyiv'`
- [x] Тексти й переклади
- [x] Unit: блок із даними й без; e2e гостя: вміст, кнопки, англійська, телефон

**Критерії приймання:**
- WHEN a guest opens the home page, the web app shall serve its whole content in the HTML.
- WHILE the production build runs, the web app shall regenerate the home page at most once a minute.
- IF the totals cannot be read during regeneration, THEN the web app shall keep serving the previous page.

## Перевірка

- `pnpm typecheck`, `pnpm lint`, `pnpm test:ci`
- `pnpm build` із зупиненим бекендом проходить (так збирає CI)
- `pnpm build` з бекендом: у виводі `/uk` і `/en` з Revalidate 1m
- `pnpm start`: `curl -sI localhost:3001/uk` — `x-nextjs-cache`; `STALE`, потім `HIT` після зміни чисел; зупинити бекенд і переконатися, що числа лишаються
- `pnpm e2e` для `home`, `smoke`, `language`

## Implementation Notes

- Гілка `feat/guest-home` від `feat/errors-and-security-headers` (2026-12-16), не закомічено.
- `ui/link` не рендериться на сервері (читає клієнтський контекст), тому посилання на умови — `Button asLink`.
- `typecheck`, `lint` (2 давні попередження), `test:ci` 43/43; збірка з вимкненим API проходить, `/uk` і `/en` мають revalidate 60.
- ISR на тимчасових серверах: `STALE`, потім `HIT` з новими числами; з вимкненим API лишаються попередні.
- e2e `home`, `smoke`, `language` у Chrome: 9 з 10. `language` на desktop падає на лічильнику запитів (>20); стара сторінка на базовій гілці робить 27 запитів. Ймовірна причина — меню, яке тепер видно гостям.

## Зміна: залогінений бачить головну (HOME-5–HOME-7)

Замінює «Ніколи: зміни `proxy.ts`» вище. Бекенду не стосується.

- [x] `proxy.ts`: `/` віддавати залогіненому з підтвердженою поштою; переходи зі сторінок входу й реєстрації — на `/dashboard`
- [x] `views/home`: клієнтський компонент кнопок першого екрана; текст «Перейти на дашборд» двома мовами
- [x] e2e: залогінений бачить головну й кнопку; вхід веде на дашборд; оновити тести, що чекають переходу з `/` (`dashboard`, `google`, `account`, `import`)

Результати (2026-12-16, не закомічено):

- Новий дизайн першого екрана, кроків і блоку чисел; залогінений бачить головну з кнопкою на дашборд.
- `typecheck`, `lint`, `test:ci` 43/43. e2e `home`, `smoke`, `sign-in` у Chrome проходять.
- `account` і вузький телефон у `dashboard` падають так само на базовій гілці `fed11fe`; `language` там теж падає (лічильник запитів).
- На головній більше немає нижнього блоку з перемикачем мови й умовами (прибраний із `home.tsx`), тому `language` тепер зупиняється на пошуку перемикача. Сторі досі його вимагає; чекає рішення власника.
- Рішення власника (2026-12-16): перемикач мови — у загальному підвалі сайту. `language`, `home`, `smoke`, `sign-in`: 21 з 22, desktop `language` лише на лічильнику запитів (22 при порозі 20). Селектор мови в `account.spec.ts` звужено до `main`.

## Зміна: пошуковики й прев’ю посилань (SEO-1–SEO-5)

Погоджено власником 2026-12-16. Попередні зміни вже в `develop` (PR finora-frontend#18), тому гілка нова, від `develop`. Бекенду не стосується. Деталі — в архітектурі, розділ «Метадані (SEO)».

Code Map:

- `src/shared/services/intl/page-metadata.ts` — мовний префікс у `canonical` і `og:url`; опції для `hreflang`, картинки та `noindex`
- `src/shared/lib/sitemap.ts`, `app/common/sitemap.ts` — приймати шлях; записи для головної й умов обома мовами
- `app/[locale]/(app)/(main)/page.tsx` — `generateMetadata`; `revalidate = 60` лишається
- `app/[locale]/(app)/terms-and-conditions/page.tsx` — увімкнути `hreflang`
- `noindex`: `forgot-password`, `forgot-password/verify-code`, `reset-password`, `reset-password/success`, `sign-up/verify-email`, `sign-up/success`, `sign-up/google`, `google-popup`, `session-is-over` (метаданих ще не має)
- `public/static/og/uk.png`, `en.png` — нові, 1200×630
- `src/application/locales/` — `pnpm translations`, заголовок і опис зі сторі
- `e2e/tests/home.spec.ts` — метадані головної

Завдання:

- [x] Одна функція мовної адреси для метаданих і карти сайту, з unit-тестами обох мов
- [x] `createPageMetadata`: `canonical`, `og:url`, `hreflang` (`uk`, `en`, `x-default`), `og:image`, `twitter:card`, `noindex`
- [x] Карта сайту: чотири адреси без подвоєного домену
- [x] Метадані головної та тексти двома мовами
- [x] Картинки прев’ю в стилі першого екрана; показати власнику до коміту (чекають його погляду)
- [x] `noindex` на службових сторінках
- [x] e2e гостя: заголовок, `canonical`, `hreflang` головної

Перевірка: `pnpm typecheck`, `pnpm lint`, `pnpm test:ci`, `pnpm e2e` для `home`; `pnpm build` — `/uk` і `/en` лишаються з Revalidate 1m; у зібраному HTML і `/common/sitemap.xml` перевірити SEO-1, SEO-3, SEO-4, SEO-5.

Результати (2026-12-16, гілка `feat/guest-home-seo`, не закомічено):

- `proxy.ts`: `robots.txt`, `sitemap.xml` і `common/` віддавали 404, бо мовний маршрутизатор їх переписував; тепер виключені з нього.
- `typecheck`, `lint` (2 давні попередження), `test:ci` 46/46; збірка проходить, `/uk` і `/en` мають revalidate 60.
- На зібраних сторінках перевірено SEO-1, SEO-3, SEO-4, SEO-5. SEO-2 — лише після деплою.
- e2e гостя в `home` (Chrome, dev-сервер): 4 з 4. Тест із реєстрацією не запускався: головну для залогіненого ці зміни не чіпають.

## Зміна: меню гостя (HOME-8, HOME-9)

Погоджено власником 2026-12-17. SEO-зміни вже в `develop` (PR finora-frontend#19), гілка `feat/guest-menu` від `develop`. Замінює «Ніколи: зміни шапки» вище.

- [x] `widgets/layouts/main/ui/desktop-navigation.tsx`, `mobile-navigation.tsx`: пункти лише для залогіненого
- [x] Unit: обидва меню в трьох станах сесії
- [x] e2e `home`: у гостя приватних посилань немає, у залогіненого є

Перевірка: `pnpm typecheck`, `pnpm lint`, `pnpm test:ci`, `pnpm e2e` для `home`.

Результати (2026-12-17, не закомічено):

- `typecheck`, `lint` (2 давні попередження), `test:ci` 49/49.
- e2e гостя в `home` на десктопі й телефоні (Chrome, dev-сервер, заглушка статистики замість бекенду): 10 з 10.
- Перевірку меню залогіненого в e2e додано, але не запускали: бекенд Finora не був запущений. HOME-9 покрито unit-тестом.
