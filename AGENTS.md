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

1. Talk to the user in Ukrainian. Write specs, architecture and plans in Ukrainian while working on them, like `docs/product.md`; they are translated into English before deploy. A document written in Ukrainian carries `translated: false` in its frontmatter until it is translated; the translation replaces the Ukrainian text in the same file and sets `translated: true`; before a deploy, `grep -rl "translated: false" docs/` must find nothing. Documents already written in English stay as they are until they are next edited. Code, commit messages and pull request titles stay in English.
2. Code is written only after the user has approved the spec of the story.
3. Small fixes that change no behaviour need no spec.
4. A spec describes behaviour and acceptance criteria. The API shape belongs to the backend DTOs, not to the spec.
5. A pull request in a code repository names the spec it implements.
6. Commit and push only when asked.

## How a story is specified and built

A story is three kinds of document, kept side by side in the epic's `tickets/` folder and named after the story file:

| Document | File | Holds |
|---|---|---|
| Story | `<story>.md` | Behaviour only: requirements, edge-case matrix, acceptance criteria. No API shape, no code layout. |
| Architecture | `<story>-architecture.md` | One per story, in three parts. Shared: data, endpoints and paging, rules such as duplicates and limits. Backend: modules, transactions, limits on memory, what is kept out of logs. Frontend: server data and its cache, local state and whether a store is needed, what lives in the address, rendering cost of lists, fit with the `fe-architecture` skill. Written by hand; BMad's own architecture documents are per epic. |
| Plans | `<story>-backend-plan.md`, `<story>-frontend-plan.md` | One per repository: Code Map, tasks, verification commands. Backend first; the frontend plan builds from the backend's `openapi.json`. |

- The story and its architecture are approved together, before any plan is built (rule 2).
- A change that adds or alters behaviour, such as paging a list, goes into the story and the architecture first; only then into the plans.
- A pull request names the story and its plan for that repository (rule 5).
- The skill `finora-story` leads a story through all of this and picks up where it stopped.
- Approval is recorded as `approved: '<date>'` in the frontmatter of the story and the architecture, not as `status: approved`, which breaks `tickets.py`.
- A plan lists in `context:` the `AGENTS.md` of its repository; a frontend plan also lists the `SKILL.md` of `fe-architecture`, `fe-coding-standards` and every other `fe-*` skill the story touches, because those skills are not loaded in this repository.
- Anything the owner still has to check by hand, such as an upload of a real statement, stays in the story, not in a plan.
