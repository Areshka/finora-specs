---
id: 1
type: story
title: "A new person signs up and confirms their email"
parent: "epic-sign-in-and-sign-up"
covers: [REQ-01, REQ-02, REQ-03, REQ-04, REQ-05, REQ-06, REQ-07, REQ-08, REQ-09, REQ-10]
invariants: [INV-1, INV-2]
context: []
after: []
refined: true
hitl: true
risk: high
---

# A new person signs up and confirms their email

## Description

A person creates an account through the real API, confirms it with an emailed code and reaches the app; this lays the user model, sessions and email sending that later stories use. The owner approves the terms text.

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

## Invariants & Boundaries

- Binding invariants: `INV-1` (no secrets in logs), `INV-2` (two languages)
- Must not change: Password rules; account screens stay as they are.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-01, REQ-02 | New email, valid password, consent, no phone | Account created, code arrives in the mail catcher | Browser test |
| REQ-03 | Email that is already registered | "Already registered" message, no second account | API test |
| REQ-04, REQ-05 | Open account page before and after the correct code | Redirect to confirmation before; app opens after | Browser test |
| REQ-06 | Open the consent link in Ukrainian and English | Approved terms text in that language | Browser test |
| REQ-07, REQ-08 | Code older than 15 minutes; code replaced by a resend | Both codes rejected | API test |
| REQ-09 | Second resend within 60 seconds | No new email | API test |
| REQ-10 | 5 wrong codes, then the right one | Right code rejected until a new one is sent | API test |
| INV-1 | Read API logs after the journey | No password, code or token | API test |
| INV-2 | Switch the screen language | Every text and the email follow it | Browser test |

Verify: Sign up with a new email and no phone, read the code in the mail catcher, enter it and land in the app; the consent link opens the terms.

## References

- parent — {project-root}/docs/epic-sign-in-and-sign-up/epic-sign-in-and-sign-up.md, section Requirements
- API contract — {project-root}/../finora-backend/openapi.json, `/api/v1/auth/*`
- web screens — {project-root}/../finora-frontend/app/[locale]/(app)/(auth)

## Notes

- The phone number becomes optional in the screen, the contract and the profile data.
- The owner approves the terms text before the story is done.
- Extra check for high risk: a second person reads how passwords and codes are stored.
