---
id: 1
type: story
title: "The code from the email reaches the person in production"
parent: epic-email-delivery
invariants: [INV-1]
after: []
refined: false
hitl: true
risk: medium
translated: true
---

# The code from the email reaches the person in production

## Description

When a person signs up or recovers a password, Finora emails them a code through the Brevo mail service (HTTPS API), not through SMTP. The sender of the email is one address of the owner's, confirmed in Brevo (for example a separate Gmail); no domain is needed. The texts and look of the emails do not change. Locally the emails still go to Mailpit.

## Rules

- **How we send:** an environment setting chooses it. The default is SMTP (locally that is Mailpit). In production it is set to Brevo.
- **Which emails:** every email with a code, in both languages: email confirmation and password recovery. The subject, text and language are the same as now.
- **Sender:** the address and name come from the `MAIL_FROM` setting. The address must be confirmed in Brevo as a sender; if it is not, the email is not sent.
- **Service limit:** Brevo's free plan has a daily limit of emails; past the limit an email is not sent.
- **When an email is not sent** (wrong key, sender not confirmed, limit exceeded, the service is down or does not answer within 10 seconds): the person sees the same send-failure message as now; a code that was not delivered does not stay valid; the person can ask for a code again under the usual rules (60-second pace, daily limit of codes).
- **No automatic retries:** the person asks for a new code themselves.
- **Startup:** if Brevo is chosen and the key is missing, the backend does not start and says what is missing.
- **Logs:** when a send fails we log only that it failed and the status code of the service's answer. We do not log the key, the recipient's address, the code from the email, or the body of the service's answer (it may quote the address).
- **Interface and API:** unchanged; `openapi.json` and the frontend stay as they are.

## Case matrix

| # | Condition | What the person sees / what happens |
|---|---|---|
| MAIL-1 | Brevo chosen, key and sender correct, sign-up in Ukrainian | An email with the code in Ukrainian arrives; the code works |
| MAIL-2 | The same in English | An email in English; the code works |
| MAIL-3 | Password recovery | An email with the recovery code arrives the same way |
| MAIL-4 | Wrong or revoked key | A send-failure message; the log has the status code, without the key; the code does not stay valid |
| MAIL-5 | Sender not confirmed in Brevo | The same as MAIL-4 |
| MAIL-6 | Brevo's daily limit exceeded | The same as MAIL-4; the next day sending works again with no change |
| MAIL-7 | Brevo is down or does not answer within 10 seconds | The same as MAIL-4; the request does not hang longer than 10 seconds |
| MAIL-8 | Brevo chosen without a key | The backend does not start, with a message about the missing key |
| MAIL-9 | SMTP (the default), locally | The email arrives in Mailpit as before |
| MAIL-10 | A failed send | The logs have no key, no recipient address, no code from the email and no response body |

## Acceptance criteria

1. Signing up in production with a real address ends with an email holding a code that can be entered to confirm the email (MAIL-1, MAIL-2).
2. The password recovery email arrives too (MAIL-3).
3. Every failure (MAIL-4..7) gives the same error, leaves no valid code and writes no secrets to the logs (MAIL-10).
4. The backend with Brevo and no key does not start (MAIL-8).
5. Locally the email still goes to Mailpit (MAIL-9); the existing tests pass.

## Checked by the owner by hand

This depends on the Brevo account and on production, so it is not checked automatically:

1. Register a Brevo account, confirm the sender address, create an API key.
2. In production (Railway) set: the Brevo provider, the key, and `MAIL_FROM` with the confirmed address; remove the old SMTP variables.
3. Sign up a test account with a real address (it can be `name+1@gmail.com`) and check that the email arrives.
4. **The "Spam" folder.** Emails from a `@gmail.com` address sent through Brevo may land in spam; this is an expected drawback without a domain of our own. If so, look for the email there, and when a domain appears, confirm it in Brevo and change `MAIL_FROM`.
