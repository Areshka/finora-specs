---
type: plan
story: story-codes-arrive-by-email-in-production
repo: finora-backend
translated: true
---

# Backend plan: sending emails through Brevo

Story: [story-codes-arrive-by-email-in-production.md](story-codes-arrive-by-email-in-production.md). Architecture: [story-codes-arrive-by-email-in-production-architecture.md](story-codes-arrive-by-email-in-production-architecture.md).

## Code map

| What | Where |
|---|---|
| Environment settings | `src/infrastructure/configs/env.config.ts` |
| Transport interface | `src/infrastructure/mail/mail-transport.ts` |
| SMTP (as it was) | `src/infrastructure/mail/smtp-mail.transport.ts` |
| Brevo | `src/infrastructure/mail/brevo-mail.transport.ts` |
| Choosing the transport | `src/infrastructure/mail/mail.module.ts` |
| Composing the email | `src/infrastructure/mail/mail.service.ts` |
| Handling a failure (unchanged) | `src/use-cases/auth/verification-email.service.ts` |
| Tests | `test/brevo-mail.spec.ts` |
| Documentation | `.env.example`, `docs/CONFIGURATION.md` |

## Tasks

1. `MAIL_PROVIDER`, `BREVO_API_KEY`, `BREVO_API_URL` in the env schema; with `brevo` and no key the backend does not start.
2. An abstract `MailTransport`; `SmtpMailTransport` carries over the existing nodemailer with its settings unchanged.
3. `BrevoMailTransport`: `fetch` to `/v3/smtp/email`, a 10 s timeout, an error with a status or network code and without the response body.
4. `MailModule` chooses the transport by `MAIL_PROVIDER`; `MailService` only composes the email.
5. Tests with a fake Brevo: success in both languages, password recovery, 400/401/429/500, timeout, unreachable service, startup without a key, no secrets in the logs.
6. Documentation of the variables.

## Verification

```bash
pnpm typecheck && pnpm lint && pnpm build
pnpm generate:openapi   # openapi.json does not change
pnpm test               # needs docker:deps and db:migrate; 204 tests
```

Result: types, lint and build pass; 8 suites and 204 tests pass, 10 of them new in `test/brevo-mail.spec.ts`.
