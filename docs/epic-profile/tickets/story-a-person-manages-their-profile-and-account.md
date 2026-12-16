---
id: 1
type: story
title: "A person manages their profile and account"
parent: epic-profile
covers: [REQ-01, REQ-02, REQ-04, REQ-05, REQ-06]
invariants: [INV-1, INV-2, INV-3, INV-4]
after: []
refined: false
hitl: true
risk: high
translated: true
status: approved
approved: '2026-12-15'
---

# A person manages their profile and account

## Description

A person opens "My profile", sees their data, changes their name, phone number and password, and, if needed, deletes the account together with all its data. The profile page already exists in the frontend; the backend `/api/v1/users/me` is only stubs so far, so the story brings what exists to a working state and adds the consequences of a password change. The email cannot be changed: the field is shown but disabled.

## What exists (as of 2026-12-15)

- Frontend: the page `account/my-account` with four blocks: personal details, contacts, password, account deletion.
- Backend: `GET`, `PATCH /users/me`, `PUT /users/me/password`, `DELETE /users/me` return `NotImplemented`, with no sign-in check.
- The user model has no first name, last name or avatar; the contacts form sends `email`, which the API request does not have.

## Requirements

The wording is from the epic.

- **REQ-01 — Profile data:** WHEN a signed-in person opens the profile, Finora shall show the person's name, email and phone number.
- **REQ-02 — Changing data:** WHEN a person saves a new name or phone number, Finora shall replace the stored values.
- **REQ-03 — Changing the email:** the requirement was removed from the epic and dropped by the owner's decision (2026-12-15): the email is not changed, the field is disabled.
- **REQ-04 — Changing the password:** WHEN a person gives the current password and a valid new one, Finora shall replace the password and end the person's other sessions.
- **REQ-05 — Password without a password:** IF the account was made with Google and has no password, THEN Finora shall let the person set one without a current password.
- **REQ-06 — Deleting the account:** WHEN a person confirms deleting the account, Finora shall remove the account and all its data and sign the person out.

## Rules

- **Name and phone:** first and last name are optional, up to 100 characters each; the phone number is in international form (`+380…`) or empty. An empty value clears the field.
- **Email:** only shown; the field is disabled and nobody can change it (neither a regular nor a Google account); an explanation sits next to the field.
- **Password:** the rules for the new password are the same as at sign-up; the new one differs from the current one. After the change the current session stays, the rest end.
- **Google account without a password:** the "Password" block asks only for the new password, twice, without the current one.
- **Deletion:** needs a confirmation word and, if there is a password, the current password (for a Google account we do not require signing in again, only the confirmation). The account, sessions, codes, operations, categories, imports, ignored keys and remembered payee categories are deleted. All in one transaction: either everything is deleted or nothing. After that the person is signed out and lands on the home page; the same email can sign up again as a new account.

## Case matrix

| ID | Scenario | Input | Expected |
|----|----------|-------|----------|
| REQ-01 | Open the profile | A signed-in person | Sees name, email, phone; no foreign data |
| REQ-01 | A guest | Opens the page | Is taken to sign-in |
| REQ-02 | Change name and phone | New values | Saved, a toast is shown, the values on the page are new |
| REQ-02 | Invalid phone; name over 100 | `0501234567`; 101 characters | Error next to the field, nothing saved |
| REQ-02 | Clear the phone | Empty field | The phone is removed |
| REQ-03 | Email | Open the profile | The field is disabled, cannot be changed |
| REQ-04 | Change the password | Correct current, valid new | Password replaced; other sessions ended, this one stays |
| REQ-04 | Wrong current; new same as current; passwords do not match | — | Error next to the field, nothing changed |
| REQ-05 | Google account without a password | Only the new password | Password set; later sign-in with the password works too |
| REQ-06 | Deletion | Confirmation (and password) | All data deleted, signed out, home page |
| REQ-06 | Wrong password or no confirmation | — | Refused, nothing deleted |
| REQ-06 | Sign up again with the same email | After deletion | A new empty account, no old data |
| INV-1 | A second account | Changes or deletes a profile by a foreign identifier | Impossible: the profile is always the one whose token it is |
| INV-2, INV-3 | English on a phone | Walk through the paths | Translated, no horizontal scroll |
| INV-4 | Logs at `LOG_LEVEL=debug` | Walk through the paths | No passwords, codes, email, phone, names |

## Limits

- Mandatory invariants: `INV-1`, `INV-2`, `INV-3`, `INV-4`.
- Do not change: sign-in, sign-up, password recovery and Google sign-in; the financial pages.
- Out of scope: changing the email (REQ-03 dropped), the avatar (the field is in the API but unused), choosing currency and language, exporting data before deletion, restoring a deleted account, two-factor sign-in.

## Owner's decisions (2026-12-15)

1. **Avatar:** not built; the field in the API is unused.
2. **Deletion:** immediate and permanent, no grace period.
3. **Export before deletion:** not needed until the Excel export exists.
4. **Other sessions after a password change:** they end, the current one stays.
5. **Changing the email:** not built; the field is disabled.
6. **Deletion confirmation word:** `ВИДАЛИТИ` in Ukrainian, `DELETE` in English, case and spaces ignored; checked by the frontend.

## Verification

On a phone: change the name and phone, check that the email cannot be changed, change the password and sign in with the new one, delete the account and sign up with the same email, now with an empty account.

## References

- parent — {project-root}/docs/epic-profile/epic-profile.md
- source — {project-root}/docs/product.md, "Next steps"
- API contract — {project-root}/../finora-backend/openapi.json
- architecture — story-a-person-manages-their-profile-and-account-architecture.md

## Notes

- Approved by the owner on 2026-12-15 together with the architecture. REQ-03 was removed from the epic; its number is not reused.
