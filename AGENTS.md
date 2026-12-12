# Finora Specs — Agent Guide

Single source of instructions for coding agents. `CLAUDE.md` imports this file.

## What this repo is

Planning for Finora, a personal finance web app: product description, specs and plans, made with BMad Method. No application code lives here.

The product is split over sibling repositories:

| Folder | What |
|---|---|
| `../finora-backend` | NestJS API; `openapi.json` is the API contract |
| `../finora-frontend` | Next.js web app |

Each has its own `AGENTS.md`; follow it when working in that repository.

## Layout

```
docs/product.md   what Finora is; read it before planning anything
docs/             BMad output: one folder per initiative or epic
_bmad/            BMad configuration
```

## Rules

1. Talk to the user in Ukrainian. Write specs and plans in English; `docs/product.md` is in Ukrainian.
2. Code is written only after the user has approved the spec of the story.
3. Small fixes that change no behaviour need no spec.
4. A spec describes behaviour and acceptance criteria. The API shape belongs to the backend DTOs, not to the spec.
5. A pull request in a code repository names the spec it implements.
6. Commit and push only when asked.
