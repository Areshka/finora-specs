---
title: 'A returning person signs in, stays signed in and signs out'
type: feature
ticket: '2'
created: '2026-12-12'
status: built
baseline_revision: 'finora-backend 389313de202e47c28e68f73799a930955586f143, finora-frontend 3158e1b81f0578fb45ad8e52f7a9f7ffedd36f3f'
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

**Traces:** REQ-11, REQ-12, REQ-13, REQ-14, REQ-15, REQ-16, INV-1, INV-2

**Problem:** Sign-in runs on mocks, the web app cannot renew an access token and sign-out leaves the session alive on the server.

**Approach:** Implement `sign-in` and `refresh`, add `sign-out`, and connect the web app to them.

## Boundaries & Constraints

**Always:** INV-1 (passwords, codes and tokens stay out of logs), INV-2 (every text in uk and en). The sign-up and confirmation journey of story 1 keeps working.

**Decisions (owner, 2026-12-12):**
- Signing in with an unconfirmed email sends a new code at once, within the 60-second pace.
- An account gets at most 10 emailed codes in 24 hours, so at most 50 guesses.

**Never:** password recovery (story 3), Google sign-in (story 4), account screens.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| REQ-11 | Sign-in | Correct email (any case) and password | 200, tokens with the current `confirmed`; the web app opens, or email confirmation when unconfirmed | No error expected |
| REQ-12 | Wrong credentials | Wrong password, or unknown email | 401 "Wrong email or password", identical for both | Stays on sign-in |
| REQ-13 | Pause | 5 wrong passwords for one email, then any password | 429 for 15 minutes, also for an unknown email | Refused tries do not extend the pause |
| REQ-14 | Renewal | Access token expired, session live | New access token; no sign-in prompt | No error expected |
| REQ-15 | Idle session | No renewal for 30 days | 401 | The web app asks to sign in |
| REQ-16 | Sign-out | Sign out, then reuse the refresh token | 204, then 401 | Signing out twice is 204 |
| D-1 | Unconfirmed sign-in | Correct password, email unconfirmed | 200, a code is emailed, confirmation screen | A mail failure does not block sign-in |
| D-2 | Daily code limit | An 11th code within 24 hours | No email; resend answers 429 | Sign-in still succeeds; a code that could not be sent is not counted |

</frozen-after-approval>

## Code Map

Backend `../finora-backend`:
- `src/presentation/controllers/auth.controller.ts`, `dto/auth.dto.ts` -- `sign-in`, `refresh` answer 501; `sign-out` is missing
- `src/use-cases/auth/session.service.ts` -- `start` reusable; add renew and revoke
- `src/infrastructure/security/{password,hashing}.ts` -- `verifyPassword`, `hashRefreshToken` exist
- `src/infrastructure/redis/` -- `RedisService`; home of the failure counter
- `prisma/schema/session.prisma` -- `lastUsedAt` exists; no migration needed
- `test/auth.spec.ts` -- app helpers to reuse

Frontend `../finora-frontend`:
- `auth.ts` -- `refreshJWTToken` always rejects; no `events.signOut`
- `proxy.ts` -- sends an expired access token to `/session-is-over`; reads the cookie without renewing
- `src/entities/auth/api/api.ts` -- `login`, `refreshToken` are mocks (`login` logs the password); forgot/reset mocks stay
- `src/shared/services/api/middleware.ts` -- any 401 signs the person out, a wrong password included
- `src/application/providers/next-auth-provider.tsx`, `src/features/refresh-session.tsx` -- session polling, expiry redirect

## Tasks & Acceptance

**Execution:**
- [x] backend `use-cases/auth/` -- sign-in (dummy hash for unknown email, Redis failure counter), refresh (30-day idle check), sign-out
- [x] backend `use-cases/auth/{email-code,verification-email}.service.ts` -- Redis count of codes per account and day; sign-in sends a code to an unconfirmed account
- [x] backend DTO, controller, `openapi.json` -- wire the three routes
- [x] backend `test/auth.spec.ts` -- every matrix row and INV-1
- [x] frontend `api-types.ts`, `entities/auth/api` -- real `login`, `refresh`, `sign-out`; drop the password log
- [x] frontend `auth.ts`, `next-auth-provider.tsx` -- renew 5 minutes before expiry, poll every 4 minutes, revoke in `events.signOut`
- [x] frontend `proxy.ts`, `refresh-session.tsx`, `middleware.ts` -- only a failed renewal ends the session; renew before an authorized call with a stale token; 401 signs out only authorized calls
- [x] frontend validation messages, locales, page titles -- uk and en
- [x] frontend `e2e/tests/sign-in.spec.ts` -- sign-in, sign-out, both languages

**Acceptance Criteria:**
- REQ-11: WHEN a confirmed person signs in, the web app shall open with a session.
- REQ-16: WHEN a person signs out in the web app, the API shall reject that session's refresh token.
- INV-1: WHEN these journeys run at `LOG_LEVEL=debug`, the API logs shall contain no password or token.

## Implementation Notes

- Implemented directly, without a coding subagent.
- `SessionService` renews and revokes; `PasswordPauseService` and `CodeQuotaService` hold the two Redis limits. A code is counted only after it was delivered.
- The web server calls the API for renewal and sign-out through its own client (`entities/auth/api/session.ts`), without the 401 sign-out middleware.
- An unreachable API or a rate limit does not end a session; only a 401 from `refresh` does.

## Plan Change Log

## Review Triage Log

- medium · patch · A renewal that failed without a refusal left an expired token, and the API's 401 to it signed the person out and revoked the session. Verified in `middleware.ts`; a 401 now ends the session only for a current token (unit test `middleware.test.ts`).
- low · patch · `endSession` ignored a non-2xx answer: `openapi-fetch` does not throw on it. It is now logged.
- medium · patch · The English sign-out button read "Home" (`en.json` `auth.logout`); it reads "Log out".
- medium · patch · The new 429s were plain `HttpException`, which Sentry's `beforeSend` does not drop. They are `TooManyRequestsException` now.
- low · rejected · `verify-email` replaces the refresh token, so a renewal between its answer and `session.update` would get 401. Real but the window is a moment; the fix changes the token design of story 1.
- low · patch · Controller called `SessionService` directly, against backend rule 4: added `RenewSessionUseCase` and `SignOutUseCase`.
- low · patch · `shared` imported from `entities`, and `auth.ts` bypassed the slice's `index.ts`: both fixed.
- low · patch · The web server's session calls built their own API client: they use `sessionClient` from `shared/services/api`.
- low · defer · `finora-frontend/.agents/skills/fe-api/references/auth.md` still describes `refreshJWTToken` as TODO (agent-context file).

## Design Notes

- The refresh token is not replaced on renewal. next-auth renews from several places at once and server rendering cannot save the cookie, so rotation would sign people out at random. The token stays in the encrypted httpOnly cookie; sign-out or 30 idle days end it.
- The pause is a Redis counter keyed by a hash of the email, incremented before the password check so parallel tries cannot pass it. A Redis restart clears it.
- Anyone who knows an email can pause its sign-in; REQ-13 accepts that.
- An open tab keeps polling, so it counts as activity.
- An ended session's access token works until it expires (epic decision).

## Verification

**Commands:**
- backend `pnpm typecheck && pnpm exec eslint "src/**/*.ts" "test/**/*.ts" && pnpm build && pnpm test` -- expected: pass
- backend `pnpm generate:openapi` -- expected: contract current
- frontend `pnpm typecheck && pnpm lint && pnpm test:ci && pnpm build` -- expected: pass
- frontend `pnpm e2e --project=chromium` with API and web running -- expected: pass
