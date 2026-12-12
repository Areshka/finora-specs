---
id: 4
type: story
title: "A person signs in with Google"
parent: "epic-sign-in-and-sign-up"
covers: [REQ-21, REQ-22, REQ-23, REQ-24, REQ-25, REQ-26, REQ-27, REQ-28]
invariants: [INV-1, INV-2]
context: []
after: [3]
refined: true
hitl: true
risk: high
---

# A person signs in with Google

## Description

A person creates an account or signs in with Google, using the accounts, sessions, terms page and password recovery from earlier stories. The owner creates the Google OAuth client.

## Requirements

- **REQ-21 — Google button:** The web app shall offer Google sign-in on the sign-in and sign-up pages.
- **REQ-22 — Existing account:** WHEN Google returns the email of an existing account, Finora shall sign the person into that account.
- **REQ-23 — Unconfirmed account takeover:** WHEN Google sign-in matches an unconfirmed account, Finora shall confirm the email and remove the old password.
- **REQ-24 — Old sessions:** WHEN Google sign-in matches an unconfirmed account, Finora shall end the earlier sessions of that account.
- **REQ-25 — New person:** WHEN a new person uses Google sign-in, Finora shall create the account only after the person accepts the terms.
- **REQ-26 — No code:** WHEN Finora creates an account from Google, Finora shall mark the email confirmed without sending a code.
- **REQ-27 — Password later:** WHEN a Google account holder completes password recovery, Finora shall set a password for that account.
- **REQ-28 — Google failure:** IF the person cancels Google sign-in or Google reports the email unverified, THEN Finora shall sign nobody in.

## Invariants & Boundaries

- Binding invariants: `INV-1` (no secrets in logs), `INV-2` (two languages)
- Must not change: Email and password journeys from stories 1–3.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-21 | Open sign-in and sign-up pages | Google button on both | Browser test |
| REQ-22 | Google email of a confirmed account | That account opens; no duplicate | API test |
| REQ-23, REQ-24 | Google email of an unconfirmed account | Email confirmed; old password and old session fail | API test |
| REQ-25 | New person, leaves without accepting terms | No account exists | Browser test |
| REQ-26 | New person accepts terms | App opens; no email sent | Browser test |
| REQ-27 | Google-only account recovers a password | Password sign-in works | Browser test |
| REQ-28 | Cancel at Google; unverified Google email | Nobody is signed in | API test |
| INV-1, INV-2 | Repeat in the other language, read logs | Translated texts; no secrets in logs | Browser test |

Verify: Sign in with Google as a new person, accept the terms and land in the app without a code; sign out and sign in again.

## References

- parent — {project-root}/docs/epic-sign-in-and-sign-up/epic-sign-in-and-sign-up.md, section Requirements
- API contract — {project-root}/../finora-backend/openapi.json, `/api/v1/auth/*`
- web screens — {project-root}/../finora-frontend/app/[locale]/(app)/(auth)

## Notes

- The owner creates the Google OAuth client and puts its keys in the environment settings, never in the repository or chat.
- Extra check for high risk: try to take over an account by registering someone else's email before they use Google.
- Someone can register another person's address first and leave it unconfirmed: Google sign-in must not keep that password or those sessions.
