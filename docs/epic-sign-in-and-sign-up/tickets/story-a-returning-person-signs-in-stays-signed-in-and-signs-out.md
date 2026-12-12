---
id: 2
type: story
title: "A returning person signs in, stays signed in and signs out"
parent: "epic-sign-in-and-sign-up"
covers: [REQ-11, REQ-12, REQ-13, REQ-14, REQ-15, REQ-16]
invariants: [INV-1, INV-2]
context: []
after: [1]
refined: true
hitl: false
risk: medium
---

# A returning person signs in, stays signed in and signs out

## Description

A person signs in, keeps a session across access token renewal and signs out, using the accounts and sessions from story 1.

## Requirements

- **REQ-11 — Sign-in:** WHEN a person submits a correct email and password, Finora shall start a session.
- **REQ-12 — Wrong credentials:** IF the email or password is wrong, THEN Finora shall report both as one error without naming which.
- **REQ-13 — Password pause:** IF 5 wrong passwords are entered for one email, THEN Finora shall refuse sign-in for that email for 15 minutes.
- **REQ-14 — Access renewal:** WHEN a 15-minute access token expires during a live session, Finora shall renew it without asking the person.
- **REQ-15 — Session expiry:** IF a session has had no activity for 30 days, THEN Finora shall require a new sign-in.
- **REQ-16 — Sign-out:** WHEN a person signs out, Finora shall revoke that session on the server.

## Invariants & Boundaries

- Binding invariants: `INV-1` (no secrets in logs), `INV-2` (two languages)
- Must not change: The sign-up and confirmation journey from story 1.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-11 | Confirmed account, correct password | The app opens with a session | Browser test |
| REQ-12 | Wrong password; unknown email | The same error for both | API test |
| REQ-13 | 5 wrong passwords, then the right one | Refused for 15 minutes | API test |
| REQ-14 | Wait past 15 minutes, then act | No sign-in prompt | API test |
| REQ-15 | Session idle for 30 days (clock moved) | Sign-in required | API test |
| REQ-16 | Sign out, then reuse the old refresh token | Rejected | API test |
| INV-1, INV-2 | Repeat in the other language, read logs | Translated texts; no secrets in logs | Browser test |

Verify: Sign in, stay signed in past 15 minutes, sign out; 5 wrong passwords pause sign-in.

## References

- parent — {project-root}/docs/epic-sign-in-and-sign-up/epic-sign-in-and-sign-up.md, section Requirements
- API contract — {project-root}/../finora-backend/openapi.json, `/api/v1/auth/*`
- web screens — {project-root}/../finora-frontend/app/[locale]/(app)/(auth)

## Notes

- The contract gains a sign-out route.
- Until this story lands, a person with an unconfirmed email whose 15-minute token expired is stuck: sign-in must take them to email confirmation and refresh must keep them there.
- Cap email-code attempts per account and day: with sign-in, 5 guesses per new code every minute gives about 0.8% a day of guessing a 6-digit code.
