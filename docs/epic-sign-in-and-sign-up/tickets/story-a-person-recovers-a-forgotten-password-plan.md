---
title: 'A person recovers a forgotten password'
type: feature
ticket: '3'
created: '2026-12-12'
status: built
baseline_revision: 'finora-backend 9a2aea78b85a1a0b7b1362e2bc388d529d122816, finora-frontend 3b1cfc81543d240cd7dad40baa452b59337ac346'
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

**Traces:** REQ-07, REQ-08, REQ-09, REQ-10, REQ-17, REQ-18, REQ-19, REQ-20, INV-1, INV-2

**Problem:** A person who forgot their password cannot get back in: the three recovery routes answer `501` and the screens run on mocks.

**Approach:** Implement recovery request, code check and new password with the code rules of story 1, end the account's sessions, and connect the existing screens.

## Boundaries & Constraints

**Always:** INV-1 (passwords, codes and tokens stay out of logs), INV-2 (every text in uk and en, emails and page titles included). Sign-in, session and sign-out behaviour of story 2 stays as it is. Recovery codes count in the existing limit of 10 emailed codes per account per 24 hours. Password rules stay as they are.

**Decisions (owner, 2026-12-12):**
- After the new password the person signs in again: the API creates no session and answers 204, the web app shows the success screen.
- A finished recovery confirms an unconfirmed email.
- A finished recovery lifts the sign-in pause of that email.

**Never:** Google sign-in and accounts without a password (story 4), account screens, a change-password screen.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| REQ-17 | Request | Registered and unknown email, any case | 204 with no body for both, without waiting for the email | Mail failure or spent daily limit look the same |
| REQ-18 | Recovery code | Email of an account | A 6-digit code is emailed in the screen's language | Failed send: the code is void, a new request works at once |
| REQ-09 | Early request | < 60 s since the last recovery code | 204, no email | No error expected |
| REQ-07, 08, 10 | Old, replaced, 5 times wrong | Such a code, or an unknown email | 422 `errors.code` "The code is wrong or no longer valid" | Same answer in every case |
| REQ-19 | New password | Right code, then a valid password | Password replaced; the old one fails | Invalid password: 422 per field, the person can correct it |
| REQ-19 | Stale reset | Token used, older than 15 min or for another email | 422 `error` asking to request a new code | The screen returns to the request step |
| REQ-19 | Unconfirmed account | Recovery of an unconfirmed email | Email confirmed; sign-in opens the app | No error expected |
| REQ-19 | Paused sign-in | 5 wrong passwords, then recovery | The new password signs in at once | No error expected |
| REQ-20 | Sessions | Open sessions of the account | All ended; renewal answers 401 | An access token works until it expires (epic) |

</frozen-after-approval>

## Code Map

Backend `../finora-backend`:
- `src/presentation/controllers/auth.controller.ts` -- `forgot-password`, `forgot-password/verify`, `reset-password` throw 501; `dto/auth.dto.ts` has their requests
- `src/use-cases/auth/email-code.service.ts` -- `issue`/`release`/`consume` take a purpose; reuse unchanged
- `src/use-cases/auth/verification-email.service.ts` -- quota + issue + send + release for `EMAIL_VERIFICATION` only; take a purpose
- `src/use-cases/auth/{code-quota,password-pause}.service.ts` -- quota is per user, shared by purposes; `clear(email)` exists
- `src/use-cases/auth/session.service.ts` -- `start` creates a session; `renew`/`reissue` already fail for a deleted one
- `src/infrastructure/mail/` -- one template, confirmation only
- `src/infrastructure/redis/redis.service.ts` -- `set` with TTL, `get`, `del` (returns nothing today)
- `prisma/schema/email-code.prisma` -- enum `EmailCodePurpose` needs `PASSWORD_RECOVERY`
- `src/infrastructure/configs/logger.config.ts` -- already redacts `body.token`, `body.code`, `body.newPassword`
- `test/auth.spec.ts` -- app, Mailpit and Postgres helpers
- `AGENTS.md` -- says recovery answers 501

Frontend `../finora-frontend`:
- `src/entities/auth/api/{api.ts,mock-data.ts,mock-jwt.ts}` -- mocks, they log passwords; `jsonwebtoken` is used only here
- `src/views/auth/{forgot-password,forgot-password-verify-code,reset-password}/` -- the token travels in the URL
- `src/features/auth/{forgot-password,reset-password,verify-code}/model/form.ts` -- the first two call async work inside `startTransition` with a `try` that cannot catch it
- `src/features/auth/resend-verification-password/` -- reuses message id `auth.code.sent` with another text
- `app/[locale]/(app)/(auth)/(customer)/{forgot-password,reset-password}/**/page.tsx` -- static English metadata; follow `sign-in/page.tsx` (`createPageMetadata`)
- `src/shared/services/intl/validation-messages.ts` -- translates API texts
- `e2e/helpers/auth.ts`, `e2e/tests/sign-in.spec.ts` -- cookie helpers to move into helpers
- `proxy.ts`, `auth.ts` -- already end a session whose renewal is refused; do not change

## Tasks & Acceptance

**Execution:**
- [x] backend `prisma/schema/email-code.prisma` + migration -- `PASSWORD_RECOVERY`
- [x] backend `infrastructure/mail/`, `use-cases/auth/verification-email.service.ts` -- uk/en recovery email, send by purpose
- [x] backend `use-cases/auth/` -- request, verify (one-time reset token) and reset use cases
- [x] backend `use-cases/auth/{session,sign-in}` -- no session from a password that was just replaced
- [x] backend controller, DTO, `openapi.json`, `AGENTS.md` -- wire the routes; `reset-password` answers 204
- [x] backend `test/auth.spec.ts` -- every matrix row and INV-1
- [x] frontend `api-types.ts`, `entities/auth/api` -- real calls; delete the mocks and `jsonwebtoken`
- [x] frontend recovery views and forms -- token in `sessionStorage`, errors reach the form, texts say "code", not "link"
- [x] frontend page titles, validation messages, locales -- uk and en
- [x] frontend `e2e/tests/recovery.spec.ts` -- REQ-18/19/20 and both languages

**Acceptance Criteria:**
- REQ-19: WHEN a person finishes recovery in the web app, the new password shall sign them in and the old one shall fail.
- REQ-20: WHILE a second browser is signed in, WHEN recovery finishes, that browser shall require sign-in at its next renewal.
- INV-1: WHEN recovery runs at `LOG_LEVEL=debug`, the API logs shall contain no password, code or token.
- INV-2: WHEN the screen language is switched, every recovery text and the email shall follow it.

## Implementation Notes

- Implemented directly, without a coding subagent.
- `RequestPasswordRecoveryUseCase`, `VerifyRecoveryCodeUseCase`, `ResetPasswordUseCase` and `PasswordResetTokenService` are new; `VerificationEmailService` sends by purpose.
- `SessionService.start` takes `SELECT ... FOR SHARE` on the user row. A test holds an uncommitted password change to prove the sign-in waits and is refused.
- The web app keeps the email and reset token in `sessionStorage` until the new password is saved.
- Browser tests ran with the cached Chromium 1228 (temporary config, video off) on ports 3100 and 3101, since 3000 and 3001 were taken. One first run against a cold dev server failed two sign-ups; the two full runs' second one passed 15 of 15.

## Plan Change Log

## Review Triage Log

Pass 1, `quick` lens: high 0, medium 0, low 4, false 0.

| Finding | Verdict | Route | Evidence / action |
|---|---|---|---|
| New password over 50 characters blocks submit with no message | low | defer | `reset-password-form.tsx` has no `FormMessage` and the schema no message; the sign-up form and schema are the same, both older than this story. |
| `README.md` still says recovery answers 501 | low | patch | Sentence corrected. |
| Locale files differ from what the script writes | low | patch | Ran `pnpm translations`; the added newline is gone. Ukrainian texts and two changed English ones are filled by hand, which the script cannot do. |
| `/forgot-password/verify-code` without `?email=` does not go back | low | rejected | A reload keeps the query, so only a hand-typed address gets there; the fix adds a guard. |

## Design Notes

- The request answers before the email is sent, so that neither timing nor a mail failure tells whether the account exists.
- The reset token is random, kept hashed in Redis (one per account, 15 minutes), used once. A Redis restart means starting over.
- Sign-in creates its session in a transaction that first locks the user row where the password hash is still the one it checked. Otherwise a sign-in with the old password, running beside the reset, could leave a live session behind.
- Verification and recovery codes are separate (one per purpose), each with its own 60-second pace, and share the daily limit. So anyone who knows an email can use up its 10 codes for a day.

## Verification

**Commands:**
- backend `pnpm docker:deps && pnpm db:migrate && pnpm typecheck && pnpm exec eslint "src/**/*.ts" "test/**/*.ts" && pnpm build && pnpm test` -- expected: pass
- backend `pnpm generate:openapi` -- expected: contract current
- frontend `pnpm typecheck && pnpm lint && pnpm test:ci && pnpm build` -- expected: pass
- frontend `pnpm e2e --project=chromium` with API and web running -- expected: pass
