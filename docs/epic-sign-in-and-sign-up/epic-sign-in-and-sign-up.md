---
type: epic
title: "Sign-in and sign-up"
sources: ["{project-root}/docs/product.md"]
companions: []
invariants: ["INV-1", "INV-2"]
after: []
refined: true
risk: high
---

# Sign-in and sign-up

## Description

People can create a Finora account with email and password or with Google, confirm their email, sign in, stay signed in, sign out and recover a forgotten password. The web screens exist and run on mocks; the API has a contract that answers `501` ([product](../product.md)).

## Outcome

A person can get into their own Finora account through the real API instead of mocks, in Ukrainian or English.

## Invariants

- **INV-1 — No secrets in logs:** The API shall keep passwords, codes and tokens out of its logs.
- **INV-2 — Two languages:** The web app shall show every text of these journeys in Ukrainian and English.

## Requirements

- **REQ-01 — Sign-up:** WHEN a person submits a valid email, password and consent, Finora shall create an account and send a confirmation code.
- **REQ-02 — Optional phone:** Finora shall accept a sign-up without a phone number.
- **REQ-03 — Taken email:** IF the sign-up email is already registered, THEN Finora shall say that the email is already registered.
- **REQ-04 — Confirm email:** WHEN a person submits the valid confirmation code, Finora shall mark the email confirmed and open the app.
- **REQ-05 — Unconfirmed account:** WHILE an email is unconfirmed, the web app shall redirect sign-in and account pages to email confirmation.
- **REQ-06 — Terms page:** WHEN a person opens the consent link, the web app shall show the terms text approved by the owner.
- **REQ-07 — Code lifetime:** IF an emailed code is older than 15 minutes, THEN Finora shall reject the code.
- **REQ-08 — Replaced code:** WHEN Finora sends a new code, Finora shall invalidate the previous code.
- **REQ-09 — Resend pace:** IF a resend request arrives within 60 seconds of the previous code, THEN Finora shall send nothing.
- **REQ-10 — Wrong codes:** IF a person enters 5 wrong values for one code, THEN Finora shall invalidate that code.
- **REQ-11 — Sign-in:** WHEN a person submits a correct email and password, Finora shall start a session.
- **REQ-12 — Wrong credentials:** IF the email or password is wrong, THEN Finora shall report both as one error without naming which.
- **REQ-13 — Password pause:** IF 5 wrong passwords are entered for one email, THEN Finora shall refuse sign-in for that email for 15 minutes.
- **REQ-14 — Access renewal:** WHEN a 15-minute access token expires during a live session, Finora shall renew it without asking the person.
- **REQ-15 — Session expiry:** IF a session has had no activity for 30 days, THEN Finora shall require a new sign-in.
- **REQ-16 — Sign-out:** WHEN a person signs out, Finora shall revoke that session on the server.
- **REQ-17 — Recovery request:** WHEN a person requests password recovery, Finora shall answer identically whether or not the account exists.
- **REQ-18 — Recovery code:** WHEN the recovery email belongs to an account, Finora shall send a recovery code to that email.
- **REQ-19 — New password:** WHEN a person submits a valid recovery code and a valid new password, Finora shall replace the password.
- **REQ-20 — Other sessions:** WHEN a password is replaced through recovery, Finora shall end every other session of that account.
- **REQ-21 — Google button:** The web app shall offer Google sign-in on the sign-in and sign-up pages.
- **REQ-22 — Existing account:** WHEN Google returns the email of an existing account, Finora shall sign the person into that account.
- **REQ-23 — Unconfirmed account takeover:** WHEN Google sign-in matches an unconfirmed account, Finora shall confirm the email and remove the old password.
- **REQ-24 — Old sessions:** WHEN Google sign-in matches an unconfirmed account, Finora shall end the earlier sessions of that account.
- **REQ-25 — New person:** WHEN a new person uses Google sign-in, Finora shall create the account only after the person accepts the terms.
- **REQ-26 — No code:** WHEN Finora creates an account from Google, Finora shall mark the email confirmed without sending a code.
- **REQ-27 — Password later:** WHEN a Google account holder completes password recovery, Finora shall set a password for that account.
- **REQ-28 — Google failure:** IF the person cancels Google sign-in or Google reports the email unverified, THEN Finora shall sign nobody in.

## Story Coverage Matrix

| Story | Slice | Requirements Covered | Binding Invariants |
| --- | --- | --- | --- |
| **S1** | Sign up and confirm email | REQ-01, REQ-02, REQ-03, REQ-04, REQ-05, REQ-06, REQ-07, REQ-08, REQ-09, REQ-10 | INV-1, INV-2 |
| **S2** | Sign in, stay signed in, sign out | REQ-11, REQ-12, REQ-13, REQ-14, REQ-15, REQ-16 | INV-1, INV-2 |
| **S3** | Recover a forgotten password | REQ-07, REQ-08, REQ-09, REQ-10, REQ-17, REQ-18, REQ-19, REQ-20 | INV-1, INV-2 |
| **S4** | Sign in with Google | REQ-21, REQ-22, REQ-23, REQ-24, REQ-25, REQ-26, REQ-27, REQ-28 | INV-1, INV-2 |

## Done when

- A new person signs up, confirms their email with a code received by email, and reaches the app.
- A returning person signs in, stays signed in when the access token expires, and signs out.
- A person who forgot their password sets a new one with an emailed code and signs in with it.
- The sign-up consent link opens a terms page in Ukrainian and English.
- A person creates an account and signs in with Google.
- No screen in these journeys uses mock data, and the API answers none of the authentication routes with `501`.

## Boundaries

- Non-goal: financial features (accounts, transactions, categories, budgets).
- Touch point: account screens (profile, change password, delete account) — not part of this epic; owner: a later epic.

## References

- product — {project-root}/docs/product.md, section "Що вже є"
- API contract — {project-root}/../finora-backend/openapi.json, `/api/v1/auth/*`
- web screens — {project-root}/../finora-frontend/app/[locale]/(app)/(auth)

## Notes

- Decision (2026-12-12): at launch Finora is for the owner only.
- Decision (2026-12-12): the phone number is optional at sign-up; the screen and the contract require it today and must change.
- Decision (2026-12-12): a person with an unconfirmed email is redirected to confirmation from sign-in and account pages, as today.
- Decision (2026-12-12): sign-up keeps the consent to terms; we write the terms text ourselves, in this epic.
- Assumption: account screens are out of scope, because the epic title names only sign-in and sign-up.
- Assumption: password rules stay as the current contract defines them.
- Decision (2026-12-12): Sign-in error names neither email nor password; sign-up says the email is registered; recovery answers identically for any email.
- Decision (2026-12-12): Session lasts 30 days from last activity; access token lasts 15 minutes; recovery through password ends other sessions.
- Decision (2026-12-12): Emailed code lasts 15 minutes; a new code replaces the old; resend once per 60 seconds; 5 wrong values void the code.
- Decision (2026-12-12): 5 wrong passwords pause sign-in for that email for 15 minutes.
- Decision (2026-12-12): Sign-out revokes the session on the server; the contract gains a sign-out route.
- Decision (2026-12-12): No epic PRD: the product owner answered the open questions and the stakes are personal.
- Assumption: Sign-up stays open to anyone who reaches the app; the owner did not ask to restrict it.
- Assumption: The API sends email over SMTP set by environment variables; local runs use a mail catcher; the provider is chosen at deployment.
- Assumption: An email is written in the language of the screen that requested it.
- Decision (2026-12-12): sign-in with Google is in scope, beside email and password.
- Decision (2026-12-12): email confirmation by code and password recovery stay; email must cost nothing, and a Gmail mailbox is enough while the owner is the only user.
- Decision (2026-12-12): Google sign-in: same email opens the existing account; an unconfirmed one becomes confirmed and loses its password; a new person accepts terms and gets no code; password is set through recovery.
- Decision (2026-12-12): Google sign-in into an unconfirmed account also ends its earlier sessions, since someone else may have opened them.
- Decision (2026-12-12): An ended session stops working at the latest when its 15-minute access token expires.
- Decision (2026-12-12): Finora accepts only an email that Google reports as verified.
