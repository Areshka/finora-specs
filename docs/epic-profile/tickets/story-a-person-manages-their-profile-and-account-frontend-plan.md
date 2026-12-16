---
title: 'Frontend: profile, password change and account deletion'
type: feature
ticket: '1'
epic: epic-profile
repo: finora-frontend
after: story-a-person-manages-their-profile-and-account-backend-plan.md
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

**Touches:** REQ-01, REQ-02, REQ-03 (the field is disabled), REQ-04, REQ-05, REQ-06, INV-1, INV-2, INV-3.

**Problem:** the "My profile" page runs on mocks; the contacts form sends `email`, which the API does not accept; there is no "password without a current one" mode and no deletion confirmation word; the field rules do not match the story.

**Approach:** by the approved architecture. Reading on the server in `page.tsx` without `useQuery`; actions are `useMutation` and `router.refresh()`; existing components from `src/shared/components/ui`. Built from the backend's `openapi.json`.

## Limits

**Always:** reading on the server, data as props; `'use client'` as low as possible; `FormattedMessage`/`useIntl` for every text, uk and en; no horizontal scroll on a phone (INV-3); existing components first (`Dialog`, `AlertDialog`, `Input`, `PasswordInput`, `PhoneInput`); the token from `useSession()`.

**Never:** `useQuery` for reading; a store; API changes; the avatar; changing sign-in, sign-up, password recovery.

## Case matrix

The behaviour is not repeated, it is in the story; below is what exactly the screen checks.

| ID | Scenario | Expected |
|----|----------|-----------|
| REQ-01 | Open the profile; a guest | Name, email, phone from the API; a guest goes to sign-in |
| REQ-02 | Save first name, last name, phone; invalid values; clear the phone | A toast and new values; an error next to the field; the field is empty |
| REQ-03 | Email | A disabled field with an explanation, not in the request |
| REQ-04 | Change the password; wrong current; passwords do not match | A toast; an error next to the field; nothing changed |
| REQ-05 | An account without a password | The title "Set a password", no current-password field; after success the block becomes the usual one |
| REQ-06 | Delete: the word (and password) | The button is active only with the right word; after deletion, sign-out and the home page |
| REQ-06 | Wrong password | An error next to the field, the account is intact |
| INV-2, INV-3 | English on a narrow screen | Everything translated, no horizontal scroll |

</frozen-after-approval>

## Code Map

Frontend `../finora-frontend` (a new branch from `develop`; `next-env.d.ts` is changed by the owner — do not touch):
- `src/shared/services/api/api-types.ts` — only `pnpm generate:api-types` from the new `openapi.json`
- `app/[locale]/(app)/account/my-account/page.tsx` — real reading through `client`, `force-dynamic`; `loading.tsx` stays
- `src/entities/user/api/api.ts` — remove the mocks and hand-written types (`'vendor'` against `'admin'`); types from `ApiEndpointType`; calls modelled on `entities/category/api/api.ts`
- `src/features/account/` — `personal-details` (first and last name: optional, 100), `contact-details` (the email as a disabled field, `email` is not sent; the phone is optional), `change-password` (the mode without a current password; no strength check of the current one; the mismatch error on `confirmPassword`), `delete-account` (the word `ВИДАЛИТИ` / `DELETE`, password, `signOut`)
- `src/views/account/my-account/ui/my-account.tsx` — the blocks, a `user` prop; no `accessToken`
- `src/application/locales/` — uk and en (`pnpm translations`); remove outdated messages
- `src/shared/components/ui/` — check the existing `dialog.tsx`, `alert-dialog.tsx`, `phone-input.tsx` (how it returns an empty value), `password-input.tsx`
- `e2e/tests/` — a new `account.spec.ts` beside `sign-in.spec.ts`, helpers `e2e/helpers/auth.ts`; the skills `fe-architecture`, `fe-api`, `fe-forms`, `fe-intl`, `fe-ui-styling`

## Tasks

- [x] `api-types.ts` — `pnpm generate:api-types`
- [x] `entities/user` — real calls (`getUserData`, `updateUser`, `changePassword`, `deleteAccount`)
- [x] `account/my-account/page.tsx` — reading on the server; a guest goes to sign-in (already in `proxy.ts`)
- [x] `personal-details` and `contact-details` — the story's rules, partial `PATCH`, an empty value clears; a toast, `router.refresh()`
- [x] `change-password` — the mode without a password, the schema fixes, `router.refresh()` after success
- [x] `delete-account` — the confirmation word `ВИДАЛИТИ` / `DELETE` (case and spaces ignored), password, `signOut({ callbackUrl: '/' })`
- [x] Texts uk and en, `422`/`409`/`429` errors next to the field or in a dialog
- [x] e2e: the matrix rows; English and a phone; the existing sign-in, sign-up and finance tests pass

**Acceptance criteria:**
- REQ-03 (dropped): the web app shall show the email in a disabled field and never send it.
- REQ-05: IF the account has no password, THEN the web app shall ask only for the new password twice.
- REQ-06: WHEN the person types the confirmation word and confirms, the web app shall delete the account, sign the person out and open the home page.
- INV-3: WHILE the screen is phone-sized, every block and dialog shall work without horizontal page scroll.

## Implementation Notes

Built 2026-12-15 in `finora-frontend`, branch `feat/profile-and-account` (from `origin/develop`), commit `e93f4b4`. Not pushed. Types were generated from `openapi.json` of the backend branch `feat/profile-and-account` (f2d603a).

Checks: `pnpm typecheck`, `pnpm lint` (0 errors, 2 old warnings), `pnpm test:ci` (33 tests), `pnpm build` pass. E2E: the new `e2e/tests/account.spec.ts` (7 tests: guest, data and save, invalid values, password, Google without a password, deletion and sign-up again, English on a phone) passes in `chromium` and `mobile-chrome`.

Deviations and additions:
- **E2E not run in full.** The installed Playwright (1.66) wants browsers that are not in the cache, and ffmpeg is missing, so `pnpm e2e` could not start. I ran the whole suite (134 tests) with a temporary config (not committed) that points at the cached `chromium_headless_shell-1228`, video off, projects `chromium` and `mobile-chrome` only. `firefox`, `webkit` and `mobile-safari` were not run. The run used a backend copy at f2d603a on temporary containers (Postgres 55432, Redis 56379, Mailpit 51025/58025), API on 3100, web app on 3101, `DISABLE_RATE_LIMITING=true`, and the fake Google.
- **Failures that also exist on a clean `develop`** (checked on a `develop` build against the same backend): `sign-in.spec.ts` "renews an expired access token" (REQ-14, 15) in both projects, and in `mobile-chrome` the tests that use the `signOut` helper (it clicks the menu button of a wide screen): `language`, `recovery` REQ-18–20, `google` REQ-22, REQ-25/26, REQ-27, `sign-in` REQ-11/16. My own tests do not use that helper on a phone (they clear cookies).
- A rerun of the Google e2e within 30 seconds of the previous run fails with `GoogleFailed`: the fake Google makes a new signing key at each start and the API refetches an unknown key only after a cooldown. Not a code problem; wait 30 s between runs.
- The build for e2e was made with the test addresses in the environment (`NEXT_PUBLIC_API_URL` and others), not with the owner's `.env`; `next-env.d.ts` was restored to the owner's version and is not in the commit.
- The page title changed to a message (`meta.account.*`, via `createPageMetadata`), like the other pages; the old English-only metadata is gone.
- `validation.maxName` now says 100 (it said 200); removed the unused messages `validation.firstName`, `validation.lastName`, `validation.phoneRequired`, `account.delete.progress`, `account.delete.success`. `account.delete.warning` now lists operations, categories and imports.
- New messages: `account.contact.emailLocked`, `account.password.setTitle/setHint/setSuccess`, `account.delete.typeWord/word`, and the API texts `api.currentPasswordWrong`, `api.currentPasswordRequired`, `api.newPasswordSame`, `api.passwordChanged`, `api.accountChanged` (so a `422` or `409` text of the API shows in the language of the screen). The `429` text is the existing `api.signInPaused`.
- Delete uses its own dialog based on `AlertDialog` with a form inside (not `AlertDialogAction`, which closes the dialog before the request ends). The deletion body is sent as `{}` when there is no password. After success only `signOut({ callbackUrl: '/' })` runs, no `router.refresh()`.
- Owner's later decision: personal and contact details are one block and one form (`features/account/personal-details`: first name, last name, disabled email, phone), one `PATCH` with the three fields; the `contact-details` slice is removed. An empty name or phone is sent as `null`. Names are trimmed; the frontend limit counts the trimmed length, like the API.
- Owner's later additions (outside the approved plan, frontend only): the page is redesigned into cards with a header; a "Preferences" card (language and theme, using the existing `SwitchLanguage` and `next-themes`); three counters under the header (imports, operations the imports still hold, categories) read on the server with two more calls (`GET /categories`, `GET /imports`, imports are capped at 100 by the API). Total operations are not shown: the API has no total for manual ones.
- Google: the header shows "Account created with Google" from `createdWithGoogle`; the name from Google arrives in `firstName`/`lastName` (backend branch `feat/google-profile-hints`, commit 27c9fb8, which sits on top of `feat/profile-and-account`; the frontend types are generated from its `openapi.json`, so merge that backend branch before this one). The fake Google of the e2e does not send names, so the prefill itself is covered by the backend tests only.
- The new-password field of the profile shows the password hints (as at sign-up); the current-password field does not check strength.
- The view `MyAccount` became a server component: the old props `accessToken` and `onSuccess` are gone, forms take the token from `useSession()`.
- Not checked by hand on a real phone; INV-3 is covered by a 375 px test (no horizontal scroll on the page, the dialog inside the screen).

## Plan Change Log

## Review Log

## Design Notes

- After the account is deleted `router.refresh()` is not called: the page is already without a session, the re-request would give `401` and send the person to "session is over" instead of the home page.
- Depends on the new `openapi.json`: the backend plan is built first.

## Verification

**Commands:**
- frontend `pnpm typecheck && pnpm lint && pnpm test:ci && pnpm build && pnpm e2e` — expected: passes; failures that also exist on a clean `develop` are recorded separately

**Manual checks:**
- On a phone: change the name and phone, check that the email cannot be changed, change the password and sign in with the new one, delete the account and sign up with the same email (see "Verification" in the story).
- Ports 3000, 3001, 5432, 6379 may be taken: build and run e2e in a copy of the repositories on temporary containers.
