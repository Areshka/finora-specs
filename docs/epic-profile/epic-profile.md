---
type: epic
title: "Profile and account"
sources: ["{project-root}/docs/product.md"]
companions: []
invariants: ["INV-1", "INV-2", "INV-3", "INV-4"]
after: ["epic-sign-in-and-sign-up"]
refined: false
risk: high
translated: true
---

# Profile and account

## Description

A person sees and changes the data of their account, changes the password and can delete the account together with all its data. Sign-in, sign-up and password recovery stay with the "Sign-in and sign-up" epic; finances belong to the spending epic. The email of an account cannot be changed.

## Requirements

- **REQ-01 — Profile data:** WHEN a signed-in person opens the profile, Finora shall show the person's name, email and phone number.
- **REQ-02 — Changing data:** WHEN a person saves a new name or phone number, Finora shall replace the stored values.
- **REQ-04 — Changing the password:** WHEN a person gives the current password and a valid new one, Finora shall replace the password and end the person's other sessions.
- **REQ-05 — Password without a password:** IF the account was made with Google and has no password, THEN Finora shall let the person set one without a current password.
- **REQ-06 — Deleting the account:** WHEN a person confirms deleting the account, Finora shall remove the account and all its data and sign the person out.

## Invariants

- **INV-1 — Only one's own data:** Finora shall show and change only the signed-in person's profile.
- **INV-2 — Two languages:** every text of the journeys in Ukrainian and English.
- **INV-3 — Phone and computer:** every journey on screens of both sizes.
- **INV-4 — No sensitive data in logs:** passwords, codes, email, phone numbers and names never reach the logs.

## Story coverage

| Story | Slice | Requirements | Invariants |
|---|---|---|---|
| **S1** | A person manages their profile and account | REQ-01, REQ-02, REQ-04 … REQ-06 | INV-1 … INV-4 |
