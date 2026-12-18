---
type: epic
title: "Email delivery"
invariants: ["INV-1"]
sources: ["{project-root}/docs/product.md"]
after: []
refined: false
risk: medium
translated: true
---

# Email delivery

## Description

Finora emails a person a code: to confirm the email at sign-up and to recover a password. Locally the emails go to Mailpit over SMTP. In production the backend host (Railway, Hobby plan) closes outgoing SMTP, so the code never reaches the person (error `ETIMEDOUT`). Finora needs a way to send that works over HTTPS and does not require its own domain.

## Outcome

In production a person receives the code email at their address, without a domain of our own and without a paid hosting plan; local development does not change.

## Invariants

- **INV-1 — No secrets in logs:** the key to the mail service, the codes and the recipients' addresses do not reach the logs.

## Out of scope

- A domain of our own, SPF/DKIM/DMARC: they come when there is a domain; then only the sender address and the service settings change.
- Handling bounces and complaints (webhooks), email templates in the service dashboard, bulk mailings.
