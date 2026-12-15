---
title: 'A person imports a bank statement'
type: feature
ticket: '1'
created: '2026-12-14'
status: built
baseline_revision: 'finora-backend:e34d55ccc91392c335ef8e762acbaf0b11951cff finora-frontend:3a0daf066c363e271e377cf9e4c136c8a14732da finora-specs:ce78e6a2f03804104a69542cfb08177dffc50ccc'
route: full
route_source: auto
risk: high
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
  - docs/epic-spending-tracking/privat-statement-format.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** REQ-01, REQ-06, REQ-10, REQ-11, REQ-12, REQ-13, REQ-14, REQ-15, REQ-16, REQ-17, REQ-20, REQ-23, INV-1, INV-2, INV-3, INV-4

**Problem:** Spending is retyped from the bank app into Excel one operation at a time.

**Approach:** A person uploads a PrivatBank statement, reviews the listed operations, sets the missing categories and confirms. The saved operations are listed by calendar month.

## Boundaries & Constraints

**Always:** INV-1 (own data only), INV-2 (two languages; category names stay as stored), INV-3 (phone and computer), INV-4 (no amounts, descriptions, card numbers or balances in logs or Sentry). The uploaded file and balances are not kept; only the last four digits of a card are. Sign-up, sign-in, recovery and Google sign-in stay as they are. Tests use made-up statements.

**Decisions (owner, 2026-12-14):** The month list shows the month's total income and total expenses above it, without transfers. Rows of a card not in hryvnias are skipped and the review says how many. The payee is the description up to `. Коментар:`, or the whole description without it, ignoring case and outer spaces.

**Starting categories (owner, in this order):** Продукти, Комунальні, Автомобіль, Дитина, Оренда / Іпотека, Інтернет та зв'язок, Підписки, Кредити / Борги, Здоров'я та аптека, Одяг та взуття, Розваги та відпочинок, Краса та догляд, Дім та побут, Подарунки, Накопичення, Непередбачені витрати, Тварини.

Bank categories map to them as in the format companion; `Комуналка та Інтернет` suggests `Інтернет та зв'язок`, and no bank category suggests `Комунальні`.

**Never:** Manual entry, editing, deleting, category management, manual-match, cancel import (story 2). Dashboard (beyond the two totals above the list), refunds, income month, search, filters, home redirect (story 3). Other banks.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| REQ-01 | Guest | Opens import or month list | Sign-in page | API answers 401 |
| INV-1 | Unconfirmed email | Calls a finance route | Nothing read or saved | 403; web shows email confirmation |
| REQ-06 | First use | Account without categories | The 17 starting categories, once, even for parallel requests | No error expected |
| REQ-10 | One or several cards | Valid file | Every operation listed, nothing saved | No error expected |
| REQ-11 | Wrong file | Other spreadsheet, text, damaged, too large (over 5 MB) or a row that cannot be read | Nothing listed or saved | Translated message |
| REQ-12 | Confirm | Reviewed list | All new operations saved, or none | No error expected |
| REQ-13 | Same or overlapping file, double confirm | Operations already saved | Shown as already imported; not saved again | No error expected |
| REQ-13 | Identical rows in one file | Two equal purchases, same second | Both saved the first time, neither again | No error expected |
| REQ-14 | Own-card transfer | One or both sides in the file | Listed as transfer; neither expense nor income | No error expected |
| REQ-15 | Suggestion | Remembered payee, else mapped bank category | That category, remembered first; otherwise empty | No error expected |
| REQ-16 | Missing category | An expense has none | Saving is blocked and the row is marked | API answers 422 |
| REQ-17 | Memory | Confirmed category for a payee | Suggested at the next upload of that payee | No error expected |
| REQ-10 | Card not in hryvnias | Rows with another card currency | Other rows listed; number of skipped rows shown | No error expected |
| REQ-17 | Utility payee | `Постачальник. Коментар: …` with a different comment next month | Same payee, same suggestion | No error expected |
| REQ-20 | Cash withdrawal | `Зняття готівки` | An expense needing a category | No error expected |
| REQ-23 | Month | Operations in two months | Only the selected month, newest first | Empty month says so |
| REQ-23 | Month totals | Income, expenses and transfers | Total income and total expenses; transfers in neither | No error expected |
| INV-1 | Foreign category | Confirm with another account's category id | Nothing saved | 422 |

</frozen-after-approval>

## Code Map

Backend `../finora-backend` (branch from `origin/develop`):
- `docs/ADDING_A_FEATURE.md` -- module, DTO, controller and use-case layout; `PrismaModule` is not global
- `src/infrastructure/common/guards/access-token.guard.ts` -- reuse; `request.user.id` and `.confirmed` come from the token
- `src/infrastructure/common/interceptors/rest-logging.interceptor.ts` -- logs `request.body` and errors, including Prisma `meta`
- `src/infrastructure/configs/logger.config.ts` -- `redact` list
- `src/infrastructure/bootstrap/application.bootstrap.ts` -- Sentry already drops request bodies
- `prisma/schema/user.prisma`, `src/app.module.ts`
- `test/helpers.ts` -- `startApp` collects logs

Frontend `../finora-frontend` (branch from `origin/develop`; `next-env.d.ts` is already modified, leave it):
- `proxy.ts` -- `PROTECTED_PAGES`
- `src/shared/services/api/{api.ts,middleware.ts}` -- shared client, 401 handling
- `app/[locale]/(app)/account/layout.tsx` -- pattern for a signed-in layout
- `src/widgets/layouts/main/config/navigation.ts` -- `mainLinks` is empty
- `src/shared/components/ui/` -- table, select, card, empty, button, loader
- `e2e/helpers/auth.ts`; skills `fe-architecture`, `fe-api`, `fe-forms`, `fe-intl`, `fe-ui-styling`

## Tasks & Acceptance

**Execution:**
- [x] backend `prisma/schema/` + migration -- `Category`, `Operation` (type expense/income/transfer, signed decimal amount, wall-clock time, card last four, description, bank category, `sourceKey`, `importId`), `PayeeCategory`
- [x] backend `use-cases/finance/` -- thinnest path first: parse, preview, confirm, list by month; then duplicates, transfers, suggestions, memory, seeding
- [x] backend DTOs and controllers -- `GET /categories`, `POST /imports/preview` (multipart), `POST /imports`, `GET /operations?month=`; confirmed-email check; `openapi.json`
- [x] backend `logger.config.ts`, interceptor -- keep financial data out of logs
- [x] backend `test/finance.spec.ts` + fixture builder -- every matrix row, INV-4 log check
- [x] frontend `api-types.ts`, `entities/{category,operation}`, `features/import-statement`, `views/{import,operations}`, routes -- upload, review, confirm, month list
- [x] frontend `proxy.ts`, navigation, locales -- protection, link, uk and en
- [x] frontend `e2e/tests/import.spec.ts` -- REQ-01, 10, 12, 15, 16, both languages, phone viewport

**Acceptance Criteria:**
- REQ-12: WHEN a person confirms, the month list shall show the saved operations.
- REQ-13: WHEN the same file is confirmed twice, the month list shall not grow.
- INV-3: WHILE the screen is phone-sized, upload, review and list shall work without horizontal page scroll.
- INV-4: WHEN the journeys run at `LOG_LEVEL=debug`, the logs shall contain no amount, description or card number.

## Implementation Notes

- Categories apply to expenses only; income and transfers are saved without one.
- A statement of more than 10,000 rows is refused as too large. The sheet must be named `Виписки`.
- The upload component is `shared/components/ui/upload-file.tsx`. It shows errors under the drop area instead of a toast and has no success tick.
- New dependencies: `read-excel-file` and `unzipper-esm` (backend), `react-dropzone` (frontend).
- Controllers with financial data carry `@SensitiveData()`, which keeps bodies and error messages out of the request log.
- Verified: backend 102 API tests; frontend 33 unit tests; browser tests on chromium and mobile-chrome, where all import tests pass. Three older tests fail on mobile-chrome, also without this change.
- Still open: the owner's check with a real statement.

## Plan Change Log

- 2026-12-14 (owner, relayed by the parent session): the statement upload uses the upload-file component ported from the old frontend's Storybook. Source: `../finora-frontend-backup-20261211-160449.tar.gz`, under `packages/app/src/shared/`: `components/ui/upload-file.web.tsx`, `components/common/dropzone/` (web part), `components/stories/upload-file.stories.tsx`, `services/upload-file/`. Target: a shared component with a story, per the frontend `AGENTS.md` (web only, no `.web` suffix, react-intl, uk and en). Proposed scope (not the owner's words): one `.xlsx` up to 5 MB, drag and drop or click; no images, avatar, list sorting or bucket upload. Adds the `react-dropzone` dependency; the owner is told.
- 2026-12-14 (owner): limit what a statement may take once unpacked. A sheet is read in a worker thread with a 256 MB heap and a 30 s limit, after a count that stops at 30 MB unpacked; past any of these the answer is 413 `File too large`. Adds `unzipper-esm` (already a dependency of `read-excel-file`) as a direct one. KEEP: the worker, since the table size depends on cell addresses, not on bytes.

## Review Triage Log

- medium / patch -- long payee: `payeeOf` can return 5000 characters, which the primary-key index of `payee_categories` cannot hold, so confirm fails with 500 and saves nothing. Checked in the schema and `operation-rules.ts`.
- low / patch -- a statement near 20,000 rows previews but can exceed the 10 MB JSON limit on confirm (`application.bootstrap.ts`); the fix is one constant.
- medium / bad_plan, fixed on the owner's word without a loopback -- the 5 MB limit bounded only the compressed file, and a 1.3 KB file with one cell at the far corner ran the parser out of memory. Now bounded; see the change log.
- low / patch -- a rejected drop gives the previous good file's card the error border (`upload-file.tsx`).
- low / patch -- `finora-backend/docs/PROJECT_STRUCTURE.md` still says `src/core/` does not exist.
- low / patch -- no browser test confirms a three-card statement, which the story's verification asks for.

## Design Notes

- Preview is stateless: the web app keeps the list and sends it back on confirm, so the API stores nothing until then. The API re-derives type and `sourceKey` itself.
- `sourceKey` hashes card, date and time, amount and description and is stored once, so a later edit (story 2) cannot bring a duplicate back. Duplicates are matched by count: N equal rows against M saved adds N−M. Confirms of one account are serialised.
- `importId` is stored now so story 2 can cancel an import.
- Own-card transfers are recognised by the two bank categories in the format companion.
- Parser: `read-excel-file`; check early that it reads a workbook without a default cell style.

## Verification

**Commands:**
- backend `pnpm docker:deps && pnpm db:migrate && pnpm typecheck && pnpm lint && pnpm build && pnpm test && pnpm generate:openapi` -- expected: pass
- frontend `pnpm typecheck && pnpm lint && pnpm test:ci && pnpm build && pnpm e2e --project=chromium --project=mobile-chrome` -- expected: pass

**Manual checks:**
- The owner uploads a real monthly statement and compares the month with the bank.
