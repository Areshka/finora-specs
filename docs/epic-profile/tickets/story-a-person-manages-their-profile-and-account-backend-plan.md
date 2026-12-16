---
title: 'Backend: profile, password change and account deletion'
type: feature
ticket: '1'
epic: epic-profile
repo: finora-backend
created: '2026-12-15'
status: built
translated: true
risk: high
context:
  - docs/epic-profile/tickets/story-a-person-manages-their-profile-and-account.md
  - docs/epic-profile/tickets/story-a-person-manages-their-profile-and-account-architecture.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Touches:** REQ-01, REQ-02, REQ-04, REQ-05, REQ-06, INV-1, INV-4.

**Problem:** the `/api/v1/users/me` routes are stubs without a sign-in check; the model has no first and last name; the password change and deletion do not work.

**Approach:** by the approved architecture: new columns, the module `use-cases/user`, reuse of the sign-in services (the wrong-password counter), deletion as one atomic operation through the cascade.

## Limits

**Always:** the profile is always the one whose token it is, there is no identifier in the path (INV-1). Passwords, codes, email, phone and names never reach the logs, neither in a body, nor in an error text, nor in `userEmail` (INV-4). The password hash is checked outside a transaction. A wrong password is `422`, not `401`.

**Never:** change sign-in, sign-up, password recovery and Google sign-in (except the logs); the avatar; changing the email (dropped); sessions shown to the person; restoring the deleted.

## Case matrix

The rows of the story matrix; the API tests check each one. The browser rows (INV-2, INV-3) are in the frontend plan.

| ID | Scenario | Expected |
|----|----------|-----------|
| REQ-01 | `GET /users/me` with a token | Name, email, phone, `hasPassword`; without a token `401`; unconfirmed `403` |
| REQ-02 | `PATCH` name and phone | Saved; a partial request leaves other fields alone |
| REQ-02 | Phone `0501234567`; a name of 101 characters | `422` next to the field, nothing saved |
| REQ-02 | `phoneNumber: null` / `""`; a name of spaces | The field is cleared (`NULL`) |
| REQ-03 | `PATCH` with `email` | `422`, the email did not change |
| REQ-04 | Correct current, valid new | Password replaced; other sessions deleted, the current one stays (its refresh works, theirs do not) |
| REQ-04 | Wrong current; new = current; passwords do not match; weak new | `422` next to the field; nothing changed; sessions intact |
| REQ-04 | Five wrong current passwords in a row | `429`, sign-in of the same email is paused too; success resets the counter |
| REQ-04, REQ-06 | Token of an ended session | `401` on the password change and deletion |
| REQ-05 | An account without a password, only the new one | Password set, `hasPassword` is true, sign-in with the password works |
| REQ-05 | An account with a password, no `currentPassword` | `422` |
| REQ-06 | Deletion with the right password (an account with data of every kind) | User, sessions, codes, operations, categories, `IgnoredSourceKey`, `PayeeCategory` are gone; foreign data stays |
| REQ-06 | Wrong or missing password | `422`/`429`, nothing deleted |
| REQ-06 | An account without a password (Google) | Deleted without a password |
| REQ-06 | Token of a deleted account; sign-up again with the same email | `401` on `/users/me`; a new empty account without old data |
| REQ-06 | Deletion during an import | Either everything is deleted, or the import finished and is deleted with the account; no orphans |
| REQ-06 | The cascade test | Every foreign key on `users` has `CASCADE` |
| INV-1 | A second account | Sees and changes only its own; there is nowhere to put a foreign identifier |
| INV-4 | All paths at `LOG_LEVEL=debug` | The logs have no passwords, codes, email (also at sign-in), phone, names |

</frozen-after-approval>

## Code Map

Backend `../finora-backend` (a new branch from `develop` **after** `feat/correct-operations-and-categories` is merged; stop `nest start --watch` before working; work in the real repository, not a worktree):
- `prisma/schema/user.prisma` (`firstName`, `lastName`); a new migration
- `src/use-cases/user/` — new `user.module.ts`, `get-profile`, `update-profile`, `change-password`, `delete-account` (`.use-case.ts`); `src/app.module.ts` registers the module
- `src/use-cases/auth/` — `verification-email.service.ts` (log without `error.message`), `auth.module.ts` (export `PasswordPauseService`)
- `src/presentation/controllers/user.controller.ts` (guards, `@SensitiveData()`, use-case calls), `src/presentation/dto/user.dto.ts` (by section 2 of the architecture)
- `src/infrastructure/common/interceptors/rest-logging.interceptor.ts` (no `userEmail`), `src/infrastructure/configs/logger.config.ts` (`redact`)
- `test/profile.spec.ts` (new tests beside `auth.spec.ts`, `helpers.ts`); `openapi.json` — `pnpm generate:openapi`; the backend `docs/` if routes changed

## Tasks

- [x] Schema and migration: `firstName`, `lastName`; `pnpm db:migrate`
- [x] Profile: `GET`, `PATCH` (partial update, trimming, `NULL` for empty, `phoneNumber` allows `null`); DTO without `avatar`, strict (no `email`); `hasPassword`; guards on the controller
- [x] Password: `change-password` (hash checks outside a transaction, conditional update, deleting the other sessions, live-session check, the shared wrong-password counter, `pause.clear`)
- [x] Deletion: `delete-account` (password check, `deleteMany` conditioned on the hash, Redis cleanup after the commit); the cascade test over `information_schema`
- [x] Logs: `@SensitiveData()` on the controller, `redact`, `userEmail`, the SMTP error without the address; check that the existing log tests still pass
- [x] DTOs, controller; `pnpm generate:openapi`
- [x] Tests: every row of the matrix; the log test (INV-4) searches the logs for every value that was used; the existing sign-in, Google and finance tests pass unchanged

**Acceptance criteria:**
- REQ-03 (dropped): WHEN a person sends `email` to the profile route, the API shall refuse and keep the email.
- REQ-04: WHEN a person changes the password, the API shall end every session of the person except the current one.
- REQ-05: IF the account has no password, THEN the API shall set one without a current password.
- REQ-06: WHEN a person confirms deleting the account, the API shall remove the user and everything tied to it in one atomic step or nothing at all.
- INV-1: WHEN another account calls the profile routes, the API shall touch only its own profile.
- INV-4: WHEN the journeys run at `LOG_LEVEL=debug`, the logs shall contain no password, code, email, phone number or name.

## Implementation Notes

Built 2026-12-15 on the branch `feat/profile-and-account` (from `origin/develop`, after story 2 was merged as PR #9). Verification chain passed: `docker:deps`, `db:migrate`, `typecheck`, `lint`, `build`, `test` (166 tests, 24 of them new in `test/profile.spec.ts`), `generate:openapi`.

Deviations and additions:
- `nest start --watch` could not be stopped from the session (the shell refused to kill a process it had not started); it kept running on port 3000 during the work. The tests start their own app on a free port, so they were not affected.
- Beyond the plan's list, `RequestPasswordRecoveryUseCase` also logged `error.message` of an SMTP failure (it quotes the address); it now logs only the error name, like `VerificationEmailService`. Both also log the error `code` when there is one.
- A shared `CurrentPasswordService` (`use-cases/user`) holds the live-session check and the wrong-password counter for `change-password` and `delete-account`; the plan named only the four use cases.
- `DeleteAccountRequest` accepts a missing body (a `DELETE` may carry none, and a Google account sends none); in `openapi.json` its `requestBody` is still marked `required`, so the generated frontend client will send `{}` at least.
- Both password routes keep the stubs' response `SuccessResponse` (`200`), not `204`.
- The method names of `UserController` are unchanged, so the `operationId`s in `openapi.json` did not change.
- A token of a deleted account gets `401` on `/users/me`, but finance reads (for example `GET /operations`) still answer `200` with an empty list until the token expires: that is the accepted 15-minute gap, the guard is not changed.
- `PATCH` with an unknown field such as `email` answers `422` with `error` (a message), not `errors` next to a field, because the strict-object issue has no field path.
- The "deletion during an import" test accepts either outcome (import finished and deleted with the account, or the import found no account) and checks that no rows are left.

## Plan Change Log

## Review Log

## Design Notes

- Deletion is one `deleteMany` statement, not an explicit sequence of deletions: the database cascade is atomic by itself and does not lag behind new tables, and the foreign key test guarantees it.
- The frontend plan depends on the new `openapi.json`: this plan is built first.

## Verification

**Commands:**
- backend `pnpm docker:deps && pnpm db:migrate && pnpm typecheck && pnpm lint && pnpm build && pnpm test && pnpm generate:openapi` — expected: passes

**Manual checks:**
- None; the owner's check is in the story.
- Ports 3000, 3001, 5432, 6379 may be taken: if so, check on temporary containers.
