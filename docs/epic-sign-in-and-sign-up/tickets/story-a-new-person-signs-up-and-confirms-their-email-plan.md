---
title: 'A new person signs up and confirms their email'
type: feature
ticket: '1'
created: '2026-12-12'
status: built
baseline_revision: 'finora-backend e42f908cced00ed1c84fc1d6921653a36938120d, finora-frontend 05c9b99f869ee3d576c3be7dc16672cbcb2b7a8a'
route: full
route_source: auto
risk: high
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context: []
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** REQ-01, REQ-02, REQ-03, REQ-04, REQ-05, REQ-06, REQ-07, REQ-08, REQ-09, REQ-10, INV-1, INV-2

**Problem:** Sign-up, email confirmation and resend run on frontend mocks; the API answers `501` and has no user model, sessions or email sending. There is no terms page.

**Approach:** Build the three routes in the API (users, sessions, hashed codes, SMTP), connect the existing screens to them, make the phone optional and add a terms page in Ukrainian and English for the owner to approve.

## Boundaries & Constraints

**Always:**
- INV-1: The API shall keep passwords, codes and tokens out of its logs.
- INV-2: The web app shall show every text of these journeys in Ukrainian and English.
- Email costs nothing: SMTP set by env vars, Mailpit locally.
- Password rules stay as they are.

**Never:** sign-in, refresh, sign-out, password pause (story 2); recovery (story 3); Google (story 4); account screens beyond the nullable phone type. No auth logic in the web app beyond calling the API.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| REQ-01, REQ-02 | Sign-up | New email, valid password, `terms: true`, no phone | 201 tokens; user unconfirmed; code emailed | If SMTP fails, account is still created; person can resend |
| REQ-01 | No consent | `terms` not true | No account | 422 `errors.terms` |
| REQ-03 | Taken email, any letter case | Registered email | No second account | 409 `errors.email` "This email is already registered" |
| REQ-04 | Confirm | Valid code, access token | Email confirmed; new tokens with `confirmed: true`; app opens | 401 without valid token |
| REQ-07, REQ-08 | Old or replaced code | Older than 15 min, or superseded | Rejected | 422 `errors.code` "The code is wrong or no longer valid" |
| REQ-09 | Early resend | < 60 s since last code | 204, no email | SMTP failure on a due resend: 503 `error` |
| REQ-10 | Guessing | 5 wrong codes, then right one | Rejected until a new code is sent | same 422 |

</frozen-after-approval>

## Code Map

Backend `../finora-backend`:
- `src/presentation/controllers/auth.controller.ts` -- implement `sign-up`, `verify-email`, `resend-verification-code`; other routes stay 501
- `src/presentation/dto/{auth,common,user}.dto.ts` -- `SignUpRequest`, `PhoneNumberSchema`, `UserSchema.phoneNumber`
- `prisma/schema/` -- only `base.prisma`; no migrations yet
- `src/infrastructure/configs/{env,logger}.config.ts` -- env; redact list already covers `body.password/confirmPassword/code`
- `src/infrastructure/common/utils/code-generator.ts` -- reuse `generateNumericCode`
- `src/infrastructure/common/filters/` -- error shape; throw `HttpException`
- `src/infrastructure/database/prisma.module.ts` -- not global, import per module
- `src/scripts/generate-openapi.ts`, `.github/workflows/ci.yml` -- need the new required env
- `docs/ADDING_A_FEATURE.md` -- module layout

Frontend `../finora-frontend`:
- `src/entities/auth/api/api.ts` -- mocks; replace only `createAccount`, `verifyEmail`, `resendVerificationCode`
- `src/shared/services/api/api.ts` -- `client` uses `APP_URL` as base; must be `API_URL`
- `src/features/auth-customer/{sign-up,verify-email,resend-verification-email}/` -- forms
- `proxy.ts`, `auth.ts` -- already redirect by `accessTokenData.confirmed` (REQ-05); token payload must be `{id,email,confirmed,type,exp}`; do not change
- `src/shared/services/intl/validation-messages.ts` -- translates English API/zod texts
- `src/shared/services/error/` -- toast titles and messages are untranslated
- `src/entities/user/api/api.ts`, `src/features/account/contact-details/` -- `phoneNumber` type

## Tasks & Acceptance

**Execution** (backend first, `test/` paths are backend):
- [x] `package.json`, `docker-compose.yml` -- add `nodemailer`, `@nestjs/jwt`, `mailpit` service (1025/8025)
- [x] `env.config.ts`, `.env.example`, `docs/CONFIGURATION.md` -- `AUTH_SECRET` (required, ≥32), `SMTP_HOST/PORT/SECURE/USER/PASSWORD`, `MAIL_FROM`
- [x] `prisma/schema/{user,session,email-code}.prisma` + first migration
- [x] `src/infrastructure/security/`, `mail/`, `common/guards/` -- password hashing, code HMAC, SMTP with uk/en template, bearer guard
- [x] `src/use-cases/auth/` -- sign-up, verify-email, resend; reusable code and session services
- [x] DTOs, controller, `app.module.ts`, `openapi.json` -- `terms`, optional phone, `Accept-Language`
- [x] `test/auth.spec.ts`, `tsconfig.build.json`, `ci.yml` -- API tests for the matrix and INV-1 against the built app, Postgres and Mailpit; CI gets those services
- [x] frontend `api-types.ts` (generated), `entities/auth/api`, `shared/services/api` -- real calls with screen locale
- [x] frontend sign-up/verify/resend features -- optional phone, send `terms`, map `code`→`verifyCode`, consent link opens in a new tab, honest resend toast
- [x] frontend `views/terms`, `app/[locale]/(app)/terms-and-conditions/page.tsx` -- draft terms, uk/en
- [x] frontend error toasts, validation messages, page titles of these journeys, locale files -- INV-2
- [x] frontend `e2e/tests/sign-up.spec.ts` -- browser cases

**Acceptance Criteria:**
- REQ-01/02: WHEN a person signs up without a phone, the web app shall show email confirmation and Mailpit shall hold a 6-digit code.
- REQ-04/05: WHILE unconfirmed, opening `/account/my-account` or `/sign-in` shall redirect to confirmation; WHEN the right code is entered, the account page shall open.
- REQ-06: WHEN the consent link is opened under `uk` or `en`, the web app shall show the terms in that language; the story is done only after the owner approves the text.
- INV-1: WHEN the journey runs at `LOG_LEVEL=debug`, the API logs shall contain no password, code or token.
- INV-2: WHEN the screen language is switched, every text of the journey and the email shall follow it.

## Implementation Notes

- Implemented directly, without a coding subagent.
- Found by the INV-1 test: the JSON parser quoted a broken body, password included, into the logs. `common/middlewares/body-parse-error.ts` replaces that message; Sentry `beforeSend` also drops request bodies.
- `Accept-Language` is read by a `ScreenLocale` decorator, because `@Headers` added a required header to the contract.
- The code input now takes digits only; the phone field's country list and search are translated.
- Browser tests ran with the cached Chromium 1228 and video off (a temporary config), because Playwright's own build is not downloaded.
- Added `src/use-cases/auth/verification-email.service.ts`, shared by sign-up and resend.

## Review Triage Log

Pass 1, `quick` lens: high 0, medium 3, low 2, false 1.

| Finding | Verdict | Route | Evidence / action |
|---|---|---|---|
| A failed SMTP send counted as a sent code | medium | patch | `issue()` set `sentAt` before sending, so a retry answered 204. Added `release()`; the test retries at once and gets 503. The earlier code stays replaced. |
| Request bodies reach Sentry through traces | medium | patch | SDK default `httpBodies` includes `incomingRequest`. Set `dataCollection.httpBodies: []`; not exercised against a real Sentry. |
| `Unauthorized`, `Internal server error` shown in English | low | patch | Added both to validation messages with translations. |
| Unconfirmed account is stuck after 15 minutes until sign-in exists | medium | defer | Sign-in and refresh are excluded by the frozen Boundaries (story 2). Deferred-work entry and a note on story 2. |
| `CONFIGURATION.md` said all routes use the guard | low | patch | Sentence corrected. |
| Terms text not approved, second reader not done | false | - | Not a code defect: both stay open as manual checks and the story is not presented as done. |

## Design Notes

- Passwords: Node `scrypt` (N=2^17, r=8, p=1, per-user salt), constant-time compare; no native dependency.
- Codes: a 6-digit space makes a plain hash reversible, so store HMAC-SHA256 keyed by `AUTH_SECRET`. One row per (user, purpose); attempts and resend pace are conditional updates, so parallel requests cannot exceed them.
- Sessions: 15-minute JWT (`id,email,confirmed,type,sid`); random refresh token stored as SHA-256 with `lastUsedAt`. Refresh is story 2, so until then an expired session ends at `/session-is-over`.
- Language: the web app sets `Accept-Language`; `en` gives English, anything else Ukrainian.
- Toast after resend: "A new code is sent at most once a minute. Please check your email." (an early request sends nothing).

## Verification

**Commands:**
- backend `pnpm docker:deps && pnpm db:migrate && pnpm typecheck && pnpm exec eslint "src/**/*.ts" "test/**/*.ts" && pnpm build && pnpm test` -- expected: all pass
- backend `pnpm generate:openapi` -- expected: committed contract is current
- frontend `pnpm typecheck && pnpm lint && pnpm test:ci && pnpm build` -- expected: pass
- frontend `pnpm e2e sign-up --project=chromium` with API and web running -- expected: pass

**Manual checks:**
- Owner approves the terms text.
- A second person reads how passwords and codes are stored (high risk).
