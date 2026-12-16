---
title: 'Architecture: a person manages their profile and account'
type: architecture
ticket: '1'
epic: epic-profile
story: story-a-person-manages-their-profile-and-account.md
status: approved
approved: '2026-12-15'
translated: true
created: '2026-12-15'
---

# Architecture: a person manages their profile and account

Decisions that both repositories depend on. The behaviour is described in the [story](story-a-person-manages-their-profile-and-account.md), not here. The shape of requests and responses belongs to the backend DTOs (`openapi.json`); only the substance is here. The base is the architecture of stories 1–2 of the spending epic (`../../epic-spending-tracking/tickets/`) and the sign-in code (`finora-backend/src/use-cases/auth`). Only what changes is described.

Status: **approved by the owner on 2026-12-15** together with the story. The owner's decisions are in: no email change (the field is disabled), the deletion confirmation word is `ВИДАЛИТИ` / `DELETE`, changes to logging outside the profile are allowed. The open items of section 4 are taken as proposed.

## What the code actually has (checked 2026-12-15)

| Place | State |
|---|---|
| Backend `user.controller.ts` | `GET`/`PATCH /api/v1/users/me`, `PUT …/password`, `DELETE /users/me` — `NotImplementedException`, no `AccessTokenGuard` |
| Backend `user.dto.ts` | `UserSchema` has `firstName`, `lastName`, `avatar`; `UpdateUserRequest` has no `email`, and `phoneNumber` does not allow `null` (cannot be cleared); `ChangePasswordRequest.currentPassword` is required |
| `prisma/schema/user.prisma` | No `firstName`, `lastName`; `passwordHash` is empty for a Google account; there is no "Google account" mark (not needed now that the email cannot change) |
| Related tables | `Session`, `EmailCode`, `Category`, `Operation`, `PayeeCategory`, `IgnoredSourceKey` all have `onDelete: Cascade` to `User` (`Operation → Category` is `SetNull`, which does not matter when the user is deleted) |
| Sign-in | `SessionService.revoke`, `PasswordPauseService` (5 wrong passwords → a 15-minute pause per email), `VerificationEmailService` (a mail failure logs `error.message`) |
| Access token | A 15-minute JWT with `id`, `email`, `confirmed`, `sid`; `AccessTokenGuard` checks only the signature, not that the session exists in the database |
| Logs | `RestLoggingInterceptor` writes `userEmail` from the token on every request; it writes `body` if the controller lacks `@SensitiveData()`; `redact` has no `email`, `phoneNumber`, `firstName`, `lastName` |
| Frontend | `entities/user/api/api.ts` is mocks with a 2 s delay; the contacts form sends `email`, which the API does not accept (the field stays, disabled, and is not sent); the name form requires both fields up to 200 characters; the password form checks the strength of the *current* password and has an error path bug (`newPasswordConfirmation`); deletion has no word and no password; the token is passed into client forms as a prop |

## 1. Shared

### Data

| Change | Why |
|---|---|
| `User.firstName`, `User.lastName`: optional strings | REQ-01/02; the fields are already in the DTO, but not in the model |

There are no new tables and no changes to the confirmation codes. Deleting the account adds nothing: everything related is already held by `ON DELETE CASCADE`.

### Endpoints

All behind `AccessTokenGuard` and `ConfirmedEmailGuard`; the profile is always the one whose token it is, there is no identifier in the path or body (INV-1).

| Method and path | Purpose |
|---|---|
| `GET /api/v1/users/me` | the profile: `email`, `firstName`, `lastName`, `phoneNumber`, and `hasPassword` (for the "Password" block); `avatar` is always `null` |
| `PATCH /api/v1/users/me` | first name, last name, phone; an absent field is unchanged; `null` or an empty string clears (REQ-02) |
| `PUT /api/v1/users/me/password` | `currentPassword` (optional), `newPassword`, `confirmPassword` (REQ-04, REQ-05) |
| `DELETE /api/v1/users/me` | body `{ currentPassword? }`; deletes the account (REQ-06) |

Errors. An error next to a field is `422` with `errors` (as everywhere): a wrong current password, a new password equal to the current one. A pause after wrong passwords is `429`. A parallel password change is `409` "try again". A wrong password is not `401`: the frontend answers `401` by ending the session.

### Rules

- **Name and phone.** First and last name are trimmed, 0–100 characters; an empty one is stored as `NULL`. The phone is `PhoneNumberSchema` (`+380…`) or empty.
- **Email.** Read only. `PATCH` does not accept `email` (the field in the body is rejected as unknown, not silently ignored).
- **Password.** The rules for the new password are `PasswordSchema` (the same as sign-up). If a password exists, `currentPassword` is required and checked; if there is none (a Google account without a password) it is not needed, and one that is sent is ignored. The new one differs from the current (checked by hash). Wrong current passwords count in the same `PasswordPauseService` counter as sign-in: this stops a stolen token from guessing the password. After the change the current session (the token's `sid`) stays, the others are deleted.
- **Deletion.** If a password exists, `currentPassword` is required; without it, `422`. The confirmation word (`ВИДАЛИТИ` / `DELETE`) is checked by the frontend only; the password is the real protection. Everything is deleted by one atomic database operation (section 2). After deletion the same email signs up as a new account.
- **Changes only from a live session (decision).** The access token lives 15 minutes and `AccessTokenGuard` does not ask the database, so the token of an ended session can still read data. We accept this; but changing the password and deleting check that the token's session exists (`401` if not), so such a token cannot change anything. The guard is not changed: a database query on every call would touch the whole API.
- **INV-4.** No password, code, email, phone or name reaches the logs, neither in a request body, nor in an error text, nor in the field `userEmail` (section 2). The owner's decision allows changing the shared logging code for this.

## 2. Backend

- **Module.** A new folder `use-cases/user` (`UserModule`, imports `PrismaModule` and `AuthModule`): `get-profile`, `update-profile`, `change-password`, `delete-account`. `PasswordPauseService` is exported from `AuthModule`; the sign-in, sign-up and Google logic does not change, except for the logs below.
- **Migration.** `ALTER TABLE users ADD firstName, lastName`. Existing data does not change.
- **Changing the password.** The hash is checked outside a transaction (scrypt takes 128 MB and hundreds of milliseconds, and cannot be held under a row lock). Then a short interactive transaction: `updateMany` with the condition `passwordHash IS NOT DISTINCT FROM <old>` (locks the row against a sign-in with the old password, like `sessions.start`; `count = 0` → `409` "try again"), `session.deleteMany` for the other sessions, a check that the current session is live. After the commit — `pause.clear`.
- **Deletion.** The password hash is checked outside a transaction, then one statement `user.deleteMany({ where: { id, passwordHash: <the same> } })`: Postgres runs it as one transaction, the cascade removes operations, categories, imports (`importId` is a column of operations, not a table), `IgnoredSourceKey`, `PayeeCategory`, sessions and codes. A parallel import waits on the row lock and leaves no orphans; `count = 0` → `409`. After the commit: `pause.clear(email)`. A test lists the foreign keys on `users` from `information_schema` and requires `CASCADE`, so that a new table cannot silently fall out of deletion.
- **Logs (INV-4).** `UserController` has `@SensitiveData()` (the body and error texts are not logged). Also: `redact` gets `body.email`, `body.phoneNumber`, `body.firstName`, `body.lastName` (signing in otherwise writes the address into the body); the interceptor stops writing `userEmail`; `VerificationEmailService` on failure writes only the name and code of the error, not `error.message` (an SMTP message quotes the recipient's address). The log test walks through all the paths at `LOG_LEVEL=debug`. These are changes outside our files, which the owner allowed.
- **Contract.** `UpdateUserRequest`: without `avatar`, strict (unknown fields, `email` among them, are rejected), `phoneNumber` allows `null`, names are trimmed; `ChangePasswordRequest.currentPassword` is optional; `UserResponse` gets `hasPassword`. A new DTO: the deletion body. Then `pnpm generate:openapi`.
- **Dependency.** `IgnoredSourceKey` exists only in the branch `feat/correct-operations-and-categories` (story 2 of the spending epic), which is not in `develop` yet. The backend plan is built from `develop` **after** it is merged; otherwise the cascade test would not see that table.

## 3. Frontend

- **Structure (FSD).** `entities/user` — real calls instead of mocks (`getUserData`, `updateUser`, `changePassword`, `deleteAccount`) and types from `openapi.json`; `features/account/{personal-details,contact-details,change-password,delete-account}`; `views/account/my-account`. There are no new features; `contact-details` shows the email as a disabled field and edits the phone.
- **Reading stays on the server** (the decision of stories 1–2). `account/my-account/page.tsx` is `async`, `force-dynamic`, with the session and `GET /users/me` on the server and the data as props. Actions are `useMutation`; after success — `router.refresh()`. There is no `useQuery` and no store. The token in forms comes from `useSession()`, as in `manage-category`, not as a prop.
- **Blocks of the page.** First and last name; email (a disabled field with an explanation) and phone; password; deletion. Name and phone are saved by separate forms, because `PATCH` is partial.
- **Email.** An `Input` with `disabled`, the value from the API, a short explanation that the email cannot be changed; it is not sent in `PATCH`.
- **Password.** If `hasPassword = false`, the block has the title "Set a password" and no current-password field. The current-password field does not check strength (only "required"). The "passwords do not match" error goes on `confirmPassword`. After success the form is cleared and `router.refresh()` runs, so that `hasPassword` updates.
- **Deletion.** A dialog with a warning "permanent, together with all data", a field for the confirmation word (`ВИДАЛИТИ` / `DELETE` by the screen language, case and spaces ignored) and, if `hasPassword`, the current password; the button is active only with the right word. On success: `signOut({ callbackUrl: '/' })` without `router.refresh()` (it would wake a page that no longer has a session).
- **Texts.** react-intl, Ukrainian and English; remove the outdated messages; no horizontal scroll on a phone (INV-3); dialogs are the existing `Dialog`/`AlertDialog`, fields the existing `Input`, `PasswordInput`, `PhoneInput`.
- **Forms and errors.** By the skills `fe-forms`, `fe-api`, `fe-intl`, `fe-ui-styling`: `handleFormError` puts `422` next to the field; `409`/`429` go to a toast or the text in a dialog.
- **Order.** The frontend plan is built from the backend's new `openapi.json`.

## 4. Open questions

The owner's decisions of 2026-12-15 are in the story and above: no email change, no Google mark needed, log changes allowed, the deletion word defined. One question the owner left to the architect is settled in section 1 (tokens of ended sessions: accepted; changing the password and deleting check for a live session).

Not decided, taken as proposed (approved together with the story):

1. `avatar` is removed from the `PATCH` body (it is not in the model); the response keeps `null`, so as not to break types.
2. `DELETE /users/me` with a body `{ currentPassword? }`. Risk: some proxies drop the body of `DELETE`; the plans check this on the real chain, and on failure the path becomes `POST /users/me/delete`.
3. Wrong current passwords when changing the password and deleting go into the sign-in counter: five wrong in a row pause both sign-in and these actions for 15 minutes.
4. The profile page, like the finances, needs a confirmed email (`ConfirmedEmailGuard`); an unconfirmed account goes to the confirmation screen, as now.
5. A list of active sessions, two-factor sign-in, export and restoring a deleted account are out of scope.
6. REQ-03 is removed from the epic `epic-profile.md`; its number is not reused.
