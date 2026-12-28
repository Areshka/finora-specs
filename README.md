---
translated: true
---

# finora-specs

Specs and plans of Finora, made with [BMad Method](https://docs.bmad-method.org) 7. There is no code here.

| Repository | What is there |
|---|---|
| `finora-specs` (this one) | product description, epics, stories, architecture, plans |
| `../finora-backend` | NestJS API; `openapi.json` is the contract |
| `../finora-frontend` | Next.js web app |

All three repositories sit next to each other in one folder. Rules for agents are in [AGENTS.md](AGENTS.md).

## After cloning

Run once from this folder, so that the code repositories see this BMad install:

```bash
./scripts/link-repos.sh
```

The script commits nothing to the code repositories: it only adds a local git config value and links to the skills.

## How we work with BMad

Planning and builds are started from an agent session in `finora-specs`. `bmad-build` writes code from here into the sibling repositories. BMad is not installed in the code repositories, and there are no submodules.

| Skill | When |
|---|---|
| `/bmad help` | it is unclear what comes next |
| `/bmad-agent-po` | a new epic, slicing into stories, refining a story, status, changed requirements |
| `/finora-story` | the whole cycle of one story, or continuing it: story, architecture, backend, frontend, joint check |
| `/bmad-build` | a plan for a repository, implementation, review |
| `/bmad-code-review` | a separate review of changes |
| `/bmad-qa-generate-e2e-tests` | adding API and e2e tests for something that already works |
| `/bmad-retrospective` | wrapping up a finished epic |

Our settings on top of BMad are in `_bmad/custom/` and survive its updates. `bmad-build.toml` adds a second reviewer that checks the diff against `AGENTS.md` and the skills of the repository.

The active epic is recorded in `_bmad/custom/config.user.toml` (a local file, not in git).

### Where things are

```
docs/product.md                      what Finora is; read before any planning
docs/epic-<name>/
  epic-<name>.md                     the epic's requirements (REQ) and invariants (INV)
  deferred-work.md                   put off for later
  tickets/
    tickets.toml                     the epic's stories and their order
    <story>.md                       behaviour: rules, edge-case matrix, acceptance criteria
    <story>-architecture.md          data, endpoints, decisions for backend and frontend
    <story>-backend-plan.md          Code Map, tasks, verification commands
    <story>-frontend-plan.md         the same for the frontend
```

A story holds neither the API shape nor the code layout. The backend DTOs define the API shape. We write a story's architecture by hand.

## Flow: from task to testing

```mermaid
flowchart TD
    A[Task] --> B{Changes behaviour?}
    B -- no --> F[Fix without a spec]
    B -- yes --> C[Epic and story]
    C --> D[Story architecture]
    D --> E{Owner approved?}
    E -- no --> C
    E -- yes --> G[Backend: plan, code, review]
    G --> H[openapi.json]
    H --> I[Frontend: plan, code, review]
    I --> J[Tests and CI]
    J --> K[Manual check by the owner]
    F --> J
```

### 1. Setting the task

The owner describes what is needed. Fixes that change no behaviour are made right away, without a spec. Everything else goes further.

A large task becomes an epic, which is sliced into stories (`/bmad-agent-po`). A small one becomes a new story in an existing epic.

### 2. Story and architecture

We write the story, then its architecture (parts: shared, backend, frontend). **The owner approves both documents together.** Until then there are no plans and no code.

### 3. Backend

`/bmad-build` for the story:

1. investigates the code and writes `<story>-backend-plan.md`;
2. asks the questions it cannot answer itself;
3. waits for the plan to be approved;
4. implements, runs the checks, has two independent reviewers review the change and fixes what they find.

After a change to DTOs or routes the contract is updated (`pnpm generate:openapi`).

### 4. Frontend

The same, with its own plan `<story>-frontend-plan.md`. API types are generated from the backend's `openapi.json` (`pnpm generate:api-types`), so the backend goes first.

### 5. Testing

| What | Command | In CI |
|---|---|---|
| Backend: types, lint, build | `pnpm typecheck`, `pnpm lint`, `pnpm build` | yes |
| Backend: `openapi.json` is up to date | `pnpm generate:openapi` | yes |
| Backend: API tests (need Postgres, Redis, Mailpit) | `pnpm test` | yes |
| Frontend: types, lint, unit tests, build | `pnpm typecheck`, `pnpm lint`, `pnpm test:ci`, `pnpm build` | yes |
| Frontend: e2e in a browser (Playwright) | `pnpm e2e` | **no** |

e2e tests run locally: frontend on `:3001`, backend on `:3000`, Mailpit for mail. For the Google sign-in tests both apps have `GOOGLE_ISSUER` pointing to the fake Google in `e2e/helpers/fake-google.ts`.

API tests must not touch the owner's database: run them against temporary containers on other ports.

### 6. Manual check

Whatever only the owner can check (for example, a real bank statement) is written in the story itself, in the section on what the owner should check, not in a plan.

## Statuses

| Status in frontmatter | Meaning |
|---|---|
| `draft` | the plan is being written |
| `ready-for-dev` | the plan is approved |
| `in-progress`, `in-review` | implementation or review is under way |
| `built` | implemented and reviewed |
| `done` | finished |
| `blocked`, `dropped` | stopped or cancelled |

Approval of a story and its architecture is a date in their frontmatter, `approved: '<date>'`, not a status. `checked: '<date>'` in the story means the owner accepted the result.

If behaviour changes during the work, we update the story and architecture first, and only then the plans.
