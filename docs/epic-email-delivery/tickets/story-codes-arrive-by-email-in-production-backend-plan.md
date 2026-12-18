---
type: plan
story: story-codes-arrive-by-email-in-production
repo: finora-backend
translated: false
---

# План бекенду: відправка листів через Brevo

Історія: [story-codes-arrive-by-email-in-production.md](story-codes-arrive-by-email-in-production.md). Архітектура: [story-codes-arrive-by-email-in-production-architecture.md](story-codes-arrive-by-email-in-production-architecture.md).

## Карта коду

| Що | Де |
|---|---|
| Налаштування оточення | `src/infrastructure/configs/env.config.ts` |
| Інтерфейс транспорту | `src/infrastructure/mail/mail-transport.ts` |
| SMTP (як було) | `src/infrastructure/mail/smtp-mail.transport.ts` |
| Brevo | `src/infrastructure/mail/brevo-mail.transport.ts` |
| Вибір транспорту | `src/infrastructure/mail/mail.module.ts` |
| Складання листа | `src/infrastructure/mail/mail.service.ts` |
| Обробка невдачі (без змін) | `src/use-cases/auth/verification-email.service.ts` |
| Тести | `test/brevo-mail.spec.ts` |
| Документація | `.env.example`, `docs/CONFIGURATION.md` |

## Завдання

1. `MAIL_PROVIDER`, `BREVO_API_KEY`, `BREVO_API_URL` у схемі env; без ключа при `brevo` бекенд не стартує.
2. Абстрактний `MailTransport`; `SmtpMailTransport` переносить наявний nodemailer без змін налаштувань.
3. `BrevoMailTransport`: `fetch` на `/v3/smtp/email`, таймаут 10 с, помилка зі статусом або мережевим кодом без тіла відповіді.
4. `MailModule` вибирає транспорт за `MAIL_PROVIDER`; `MailService` лише складає лист.
5. Тести з підробним Brevo: успіх обома мовами, відновлення пароля, 400/401/429/500, таймаут, недоступний сервіс, старт без ключа, відсутність секретів у логах.
6. Документація змінних.

## Перевірка

```bash
pnpm typecheck && pnpm lint && pnpm build
pnpm generate:openapi   # openapi.json не змінюється
pnpm test               # потрібні docker:deps і db:migrate; 204 тести
```

Результат: типи, лінт і збірка проходять; 8 наборів, 204 тести проходять, у них 10 нових у `test/brevo-mail.spec.ts`.
