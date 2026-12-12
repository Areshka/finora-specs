---
id: 3
type: story
title: "A person recovers a forgotten password"
parent: "epic-sign-in-and-sign-up"
covers: [REQ-07, REQ-08, REQ-09, REQ-10, REQ-17, REQ-18, REQ-19, REQ-20]
invariants: [INV-1, INV-2]
context: []
after: [2]
refined: true
hitl: false
risk: medium
---

# A person recovers a forgotten password

## Description

A person sets a new password with an emailed code, reusing the code rules from story 1; other sessions from story 2 end.

## Requirements

- **REQ-07 — Code lifetime:** IF an emailed code is older than 15 minutes, THEN Finora shall reject the code.
- **REQ-08 — Replaced code:** WHEN Finora sends a new code, Finora shall invalidate the previous code.
- **REQ-09 — Resend pace:** IF a resend request arrives within 60 seconds of the previous code, THEN Finora shall send nothing.
- **REQ-10 — Wrong codes:** IF a person enters 5 wrong values for one code, THEN Finora shall invalidate that code.
- **REQ-17 — Recovery request:** WHEN a person requests password recovery, Finora shall answer identically whether or not the account exists.
- **REQ-18 — Recovery code:** WHEN the recovery email belongs to an account, Finora shall send a recovery code to that email.
- **REQ-19 — New password:** WHEN a person submits a valid recovery code and a valid new password, Finora shall replace the password.
- **REQ-20 — Other sessions:** WHEN a password is replaced through recovery, Finora shall end every other session of that account.

## Invariants & Boundaries

- Binding invariants: `INV-1` (no secrets in logs), `INV-2` (two languages)
- Must not change: Sign-in, session and sign-out behaviour from story 2.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-17 | Registered and unregistered email | Identical answer on screen and from the API | API test |
| REQ-18, REQ-19 | Request, enter the code, set a new password | New password signs in; old one fails | Browser test |
| REQ-20 | A second browser is signed in during recovery | It must sign in again within 15 minutes | Browser test |
| REQ-07, REQ-08, REQ-09, REQ-10 | Old, replaced, too-soon and 5-times-wrong codes | Same behaviour as confirmation codes | API test |
| INV-1, INV-2 | Repeat in the other language, read logs | Translated texts and email; no secrets in logs | Browser test |

Verify: Request recovery, enter the code, set a new password; the old password fails and a second browser is signed out.

## References

- parent — {project-root}/docs/epic-sign-in-and-sign-up/epic-sign-in-and-sign-up.md, section Requirements
- API contract — {project-root}/../finora-backend/openapi.json, `/api/v1/auth/*`
- web screens — {project-root}/../finora-frontend/app/[locale]/(app)/(auth)

## Notes

- Someone can register another person's address first and leave it unconfirmed: recovery must replace the password and end every existing session.
