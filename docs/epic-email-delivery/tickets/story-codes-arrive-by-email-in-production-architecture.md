---
type: architecture
story: story-codes-arrive-by-email-in-production
translated: true
---

# Architecture: sending emails through Brevo

## Shared

- **Data:** no change to the database or `openapi.json`. The structure of the emails (subject, text) stays in the template `verification-code.template.ts`.
- **Service:** Brevo, `POST https://api.brevo.com/v3/smtp/email`, header `api-key`, body: `sender {email, name}`, `to [{email}]`, `subject`, `textContent`. A 2xx answer is success. Brevo accepts one body type per request (html, text or template); our email templates are plain text, so we send `textContent`.
- **Sender:** the `MAIL_FROM` string, in the form `Name <address>`, is split into `name` and `email`; the address must be confirmed in Brevo.
- **Environment settings:**
  - `MAIL_PROVIDER` — `smtp` (the default) or `brevo`;
  - `BREVO_API_KEY` — required when `MAIL_PROVIDER=brevo`;
  - `BREVO_API_URL` — `https://api.brevo.com` by default; another address is allowed only on this machine (`localhost`), for a fake Brevo in the tests;
  - the existing `SMTP_*` and `MAIL_FROM` stay; `SMTP_*` are needed only for `smtp`.
- **Service limit:** Brevo's free plan has a daily limit; going over it gives a 4xx answer, which is an ordinary send failure.
- **Timeout:** 10 seconds for the whole request (a person is waiting for the answer, as with SMTP now).

## Backend

- **Modules:** `infrastructure/mail`. Until now `MailService` created the SMTP transport itself. We change it: an interface "send an email" with two implementations, `SmtpMailTransport` (the current one, nodemailer) and `BrevoMailTransport` (an HTTPS request). `MailService.sendCode` composes the email from the template and calls the chosen transport; the module's factory chooses by `MAIL_PROVIDER`.
- **HTTP client:** Node's built-in `fetch` (no new dependencies), `AbortSignal.timeout(10_000)`.
- **Env validation:** the `env.config.ts` schema gets `MAIL_PROVIDER` and `BREVO_API_KEY`; the rule "the key is required for brevo" is checked at startup (the backend fails, naming the missing variable).
- **Transactions:** unchanged. The existing logic in `VerificationEmailService`: the code is issued, the email is sent, on failure the code is released and `failed` is returned; none of that is touched.
- **Errors:** any non-2xx answer, network error or timeout becomes a transport error that `VerificationEmailService` already handles. No retries.
- **Logs (INV-1):** only the fact of the failure, `purpose`, `userId` and a numeric status code (or `ETIMEDOUT`/`ECONNREFUSED`) are logged. We do not log the key, the recipient's address, the code from the email or the body of Brevo's answer.
- **Memory:** a request is a few KB; nothing accumulates.
- **Tests:** API tests of the built app with a fake Brevo on this machine (success, 400, 401, 429, 500, timeout, unreachable service, startup without a key; a check that the logs hold no key, address or code); the existing SMTP tests and `VerificationEmailService` pass unchanged.

## Frontend

Unchanged. The send-failure message already exists.

## Deployment

The owner sets up Railway from the list in the story's section "Checked by the owner by hand". `.env.example` in the backend gets the new variables with comments; a local `.env` stays on SMTP/Mailpit.
