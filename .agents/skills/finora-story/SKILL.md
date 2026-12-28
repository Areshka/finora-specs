---
name: finora-story
description: Leads one Finora story through the whole cycle - story, architecture, backend, frontend, joint check - across the sibling repositories, by calling the BMad skills in order and stopping at the owner's approvals. Use when the user says "finora-story", "веди історію", "повний цикл", "продовж історію", "на якому етапі історія", or wants a story built from backend to frontend. Not for small fixes that change no behaviour, and not for a change in one repository that already has a plan (use bmad-build).
---

# finora-story: one story from idea to checked code

You are the conductor. You decide which stage is next, call the skill that does it, check what it left, and stop where the owner decides. You do not plan, write or review code yourself: `bmad-build` does.

Run from `finora-specs`. Talk to the owner in Ukrainian. `AGENTS.md` holds the rules; this file only orders the work.

## 1. Find the story

- A file, title or epic was named: use it.
- Nothing was named: list the stories in `docs/epic-*/tickets/` that are not finished and ask which one. A new idea with no story starts at stage A.

## 2. Work out the stage from the files

Do this at every start and again after every stage. Never go by memory of the conversation. Read the frontmatter of the story, its `-architecture.md` and its plans, then `git status`, the branch and recent log of each code repository.

`tickets.py` refuses an epic where a story has two plans or `status: approved`. Do not use it for the stage.

Take the first row that holds:

| What the files say | Stage |
|---|---|
| No story, or it has open questions | A. Story |
| No architecture | B. Architecture |
| `approved:` missing in the story or the architecture | C. Approval |
| Architecture changes the backend, and the backend plan is not `built` or `done` | D. Backend |
| Architecture changes the frontend, and the frontend plan is not `built` or `done` | E. Frontend |
| The story has no `checked:` | F. Joint check |
| Otherwise | Finished: say so, name what is not committed or merged |

Stories from before this skill (2026-12-28) lack these dates, and some have one shared `-plan.md`. If all plans of such a story are `built` or `done`, it is finished: do not list it or reopen it. If its code is merged but there is no plan, do not rebuild it: show the owner the mismatch and ask what to record.

Tell the owner in two or three lines: the story, what is done, the stage you start.

## 3. The stages

### A. Story

Call `bmad-agent-po` to write or refine it. Behaviour only: rules, case matrix with IDs, acceptance criteria, what the owner checks by hand.

### B. Architecture

Write `<story>-architecture.md` by hand: the three parts described in `AGENTS.md`. Read the real code of both repositories first, and `../finora-frontend/.agents/skills/fe-architecture/SKILL.md` for the frontend part. If a repository does not change, write "Unchanged" in its part; that stage is then skipped.

### C. Approval: STOP

Show the owner a short summary of both documents, with links and every decision that is theirs. Wait for a clear yes to both together. Then add `approved: '<YYYY-MM-DD>'` to the frontmatter of both. Do not write `status: approved`: it breaks `tickets.py`. An approved document that changes behaviour later loses the field and returns here.

### D. Backend

1. Prepare the repository and the plan (section 4), with this `context:`:
   - the story and its architecture
   - `../finora-backend/AGENTS.md`
   - the documents from its table "Where to read more" that the story touches; `docs/ADDING_A_FEATURE.md` for a new feature
2. Call `bmad-build` (section 4).
3. Gate: section 5. If DTOs or routes changed, `openapi.json` is regenerated and is in the diff.

### E. Frontend

Starts only when the backend passed its gate or does not change: types come from its `openapi.json`.

1. Prepare the repository and the plan (section 4), with this `context:`:
   - the story and its architecture
   - `../finora-frontend/AGENTS.md`
   - always `fe-architecture` and `fe-coding-standards`; the others only when touched: `fe-api` (endpoints, types), `fe-forms` (a form), `fe-ui-styling` (components), `fe-intl` (text), `fe-figma-to-code` (a Figma design). Full paths: `../finora-frontend/.agents/skills/<name>/SKILL.md`
2. Tell `bmad-build` to order the plan's tasks like this, leave out what does not apply, and name the skill in each task:

   | # | Task | Skill |
   |---|---|---|
   | 1 | Types: `pnpm generate:api-types` | `fe-api` |
   | 2 | `entities`: calls, mapping | `fe-api`, `fe-architecture` |
   | 3 | Routes: `app/`, access in `proxy.ts`, loading and error | `fe-architecture` |
   | 4 | UI: `features`, `widgets`, `views`, all states | `fe-ui-styling`, `fe-forms` |
   | 5 | Connecting: reads, mutations, API errors | `fe-api` |
   | 6 | Text in uk and en | `fe-intl` |
   | 7 | Tests: unit, then e2e for the matrix rows | - |

   These are steps of one implementer, not separate agents.
3. Call `bmad-build`. Gate: section 5.

The API lacks something the story needs: do not work around it in the frontend. Return to D with the gap.

### F. Joint check

1. Run `pnpm e2e` in the frontend against the backend with this story's code. CI does not run e2e, so this is the only place it happens.
2. Go through the story's case matrix: for each ID, the test that covers it and its result, or "not checked".
3. Give the owner the list from the story of what to check by hand.
4. **STOP.** On the owner's word that it is accepted, add `checked: '<YYYY-MM-DD>'` to the story.

Then offer to commit and open the pull requests, backend first. Each names the story and its plan. Only on a yes.

## 4. Preparing and calling `bmad-build`

**Repository.** Work in the real one, not in a worktree or copy. The tree must be clean; if not, stop and ask. Branch from an up-to-date `origin/develop`. If the owner's dev watcher runs there, stop its whole process group and say so. Never touch the owner's database: tests use temporary containers on other ports.

**Plan file.** If there is none, create `<story>-backend-plan.md` or `<story>-frontend-plan.md` beside the story with frontmatter only. `bmad-build` then resumes it by path and does not look it up through `tickets.py`:

```yaml
---
title: 'Backend: <what>'
type: feature
ticket: '<id of the story>'
repo: finora-backend
created: '<YYYY-MM-DD>'
status: draft
translated: false
baseline_revision: ''
context: []   # fill from stage D or E
---
```

**Call.** Invoke `bmad-build` with the path of the plan file, never a ticket number, and add:

- the intent is the story and architecture in `context:`; read them in full before planning
- keep `ticket`, `repo`, `translated` and `context` when writing the plan
- code, branch, diff and `baseline_revision` belong to the repository in `repo:`, not to `finora-specs`
- only that repository changes

An existing plan is passed the same way; `bmad-build` continues from its `status`. Its questions and its plan approval go to the owner. Never answer them yourself.

## 5. Gate after a build

Check it yourself; a report is not proof. All must hold before the next stage:

- the plan is `built`, and `baseline_revision` is a commit of the code repository
- the review really ran: `lenses_ran` includes `practice-fit` and the triage log has an entry
- the checks pass when you run them:
  - backend: `pnpm typecheck && pnpm lint && pnpm build && pnpm test`
  - frontend: `pnpm typecheck && pnpm lint && pnpm test:ci && pnpm build`
- the diff stays inside the plan

Something fails: return it to `bmad-build` with the same plan. The same failure twice: stop and show the owner. Never call a failure "old" without running the same test on a clean `develop`.

The review is always the quick set: two reviewers. Do not ask for `thorough` unless the owner does.

## 6. Report after every stage

Short, in Ukrainian: what is done, with links; what was checked and the result; **what was not checked**; the next stage or the owner's decision.

Then go on without asking, except at the STOPs, at `bmad-build`'s own questions, and before any commit, push or pull request.
