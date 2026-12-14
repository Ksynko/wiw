# What I Want (WIW)

A wishlist with collections by occasion, automatic price tiers and circles (Family, Friends, Colleagues). A collection can be opened by link without an account. People reserve gifts, and the list owner never sees what has been reserved.

## Documentation is the source of truth

Before starting a task, read the relevant files in `docs/` (they are written in Ukrainian):

| File | When to read |
|---|---|
| `docs/ROADMAP.md` | Always: tasks and subtasks with checkboxes and "Done when" («Готово, коли») |
| `docs/SPEC.md` | Any feature: acceptance criteria F1–F31, the "who sees what" table |
| `docs/ARCHITECTURE.md` | Any technical decision: ADR-01–ADR-17, data model |
| `docs/HARNESS.md` | How agents work in this repository |
| `docs/OPEN_QUESTIONS.md` | Before deciding anything the spec doesn't cover |

The page `docs/wiw-spec.html` is only for showing others. Edit it only when the owner explicitly asks, and say so in the PR description.

If the code and the docs disagree, stop and ask the owner instead of quietly "fixing" one to match the other.

## Stack

Short version below; the full list of technologies and libraries is in `.claude/agents/builder.md`.

- Backend: Python 3.12, FastAPI, SQLAlchemy 2.0 (async), Alembic, pytest; dependencies managed with uv.
- Frontend and admin: React + Vite + TypeScript, i18next, react-admin (admin), Vitest.
- Local (phases 0–1): Docker Compose with Postgres, MinIO, ElasticMQ, Mailpit; dev sign-in instead of Cognito.
- AWS (from phase 1.5): Lambda + Mangum, API Gateway, Aurora DSQL, S3, SQS, SES, Cognito, CloudFront, CDK in Python.

Current phase: **0 "Local foundation"**. There is no AWS account yet, and phases 0–1 don't need one.

## Terms

- **The owner** — the person who owns the repository (GitHub `Ksynko`). She sets tasks, reviews and merges PRs.
- **List owner** — a role inside the product: a WIW user who keeps their own wishlist.

## Invariants that must never be broken

- **The surprise rule.** The list owner never receives data about reservations or pledges: no fields, no counts. The list owner's response schema has no such fields at all.
- **All visibility rules live in one layer** (`services/permissions.py`). No access checks scattered across routers.
- **The delivery address** is never returned by public endpoints. Guests get it only by email after reserving, and only if the list owner allowed it.
- **Names on reservations and pledges** are visible only to people in the same circle.
- **SQL is compatible with Aurora DSQL:** UUID keys, no foreign keys, one DDL statement per migration. Details in the `dsql-migrations` skill.
- **External services only through adapters** (ADR-16). Dev sign-in works only with `APP_ENV=local`.
- **Languages:** every UI string and every email exists in Ukrainian and English; Ukrainian is the default and the fallback.
- **The currency is stored on every gift**; price tiers are counted only for hryvnia.
- **No secrets (credentials) in code.** Passwords, keys and tokens come only from environment variables: locally from `.env`; in AWS the variable holds only the secret's name or ARN, and the code reads the value from Secrets Manager or SSM at runtime. Every new variable goes into `.env.example`.
- **Plan first, then tests, then code.** Every task starts with a step-by-step plan; every step with code starts with a failing test, then the code. Changes without code (docs, agent configuration) need a plan but no test: they are checked against the owner's request.
- **Short comments, only where needed; a docstring with parameters on every class, method and function** (except descriptively named test functions).
- **Layered code** (ADR-17): routers → services (business logic) → repositories (database queries) → models. Reuse existing code and simplify where you can. Details in the `code-architecture` skill.

## How the main session (orchestrator) works

1. Take the first unfinished task from `docs/ROADMAP.md` (e.g. 0.2), unless the owner named another one. A different roadmap task always gets its own branch and PR; if it depends on an open PR, wait for that PR to be merged (step 10). Create the branch from a fresh `origin/main`.
2. Write a brief: the goal, "Done when", which files and SPEC features it touches, which skills to read. The brief asks `builder` to start with a step-by-step plan (tests → code for each step).
   If `builder` returns the plan because it touches something on the "ask first" list, show the plan to the owner and wait for her approval. Otherwise the plan goes into the PR description.
3. Hand the brief to the `builder` subagent. Don't write feature code yourself.
4. When `builder` is done, hand the task to the `reviewer` subagent: the brief, the branch name, the builder's report (with each step's failing "red" run) and `.git/TASK_PLAN.md`.
5. If the reviewer requests changes, send them back to `builder`. At most 3 rounds, then ask the owner.
6. After APPROVE, **re-run every check yourself** on the final state of the branch. The PR reports only what you actually ran and saw; anything not run is reported as not run.
7. Make sure `CHANGELOG.md` has an entry for the task (see "Changelog"), tick the checkboxes in `docs/ROADMAP.md`, commit and push the branch.
8. **Open the PR yourself:** `scripts/gh-wiw pr create --base main --title "<id> <task name in English>" --body-file .git/PR_BODY.md`. Always write the body to `.git/PR_BODY.md`: that folder never gets committed. **The PR title and description are in English**, following `.github/pull_request_template.md`. Translate any Ukrainian text that goes into the PR into English: the task name and "Done when" from `docs/ROADMAP.md`. Sections:
   - **Summary** — 2–4 plain sentences;
   - **Task** — the task id and name in English;
   - **What was done** — a short list;
   - **Plan** — the steps marked ✅, with any deviations explained;
   - **Checks** — a table with commands and results ✅ / ❌ / ⏭ from step 6;
   - **Review** — the verdict, the number of rounds and the reviewer's "Quick summary for the PR" almost verbatim, plus findings left open;
   - **Done when**, **Changelog**, **Needs the owner's decision**.
   Right after the PR is created, add its number to the `CHANGELOG.md` entry (`(0.2, #3)`) in a separate commit and push.
   If `scripts/gh-wiw` doesn't work (no token), the body is already in `.git/PR_BODY.md`: give the owner the link `https://github.com/Ksynko/wiw/pull/new/<branch>` and the body text.
9. Send the owner a short report **in Ukrainian**: summary, check results, the reviewer's verdict, the PR link.
10. **Then wait.** The owner reviews and merges every PR herself. Start a task that depends on this PR only after it is merged. If another PR was merged into `main` while this one was open, update the branch with `git fetch origin && git merge origin/main`. **No rebase**: it would need a force push, which is forbidden. Resolve `CHANGELOG.md` conflicts by keeping both entries.

**Changes outside the roadmap** (`chore/…`, `docs/…` branches) go through the same steps 2–10. Instead of the roadmap's "Done when", the brief and the PR use the owner's request, and the reviewer checks the change against it.

## Changelog

- **`CHANGELOG.md` is written in English.**
- Every PR adds an entry under `## [Unreleased]`, in the right subsection: **Added**, **Changed**, **Fixed**, **Removed**, **Security**.
- One line in plain English for a person, not a developer: what is now possible or what changed. End with the task and the PR: `(0.2, #3)`; for changes outside the roadmap, `(chore, #4)` or `(docs, #5)`. Add the PR number in a separate commit right after the PR is created.
- A new entry goes at the top of its subsection.

## Ask the owner first

Do these only after the owner's explicit approval in the current conversation:

- merging any PR (only the owner does this, see "Git");
- deploying to production;
- anything that costs money: AWS resources, the domain, paid services;
- deleting data, rewriting git history, force pushing;
- changing permissions or privacy rules (`permissions.py`, who sees what);
- adding a runtime dependency (for dev tools, mentioning it in the report is enough);
- visual design changes;
- anything that contradicts `docs/SPEC.md` or an accepted ADR;
- three failed attempts at the same problem.

## Git

- **Every agent task goes through a PR.** One roadmap task → one branch `task/<id>-<short-name>` (e.g. `task/0.2-docker-compose`) → one PR. Subtasks are commits in that branch.
- This applies to **any** change in the repository: code, docs, the roadmap, agent and skill configuration. There is no such thing as "a small change without a PR". Changes outside the roadmap go to a `chore/<short-name>` or `docs/<short-name>` branch.
- **Related changes go into the open PR, not a new one.** Before creating a branch, check the open PRs (`scripts/gh-wiw pr list`). A change is **related** when it serves the same roadmap task or the same owner request as an open PR, or changes the files and rules that PR introduces, so the owner would naturally review them together: the owner's comments, a fix, a follow-up the owner asks for while the PR is open. Add it as new commits to that PR's branch (merge `origin/main` into the branch first if `main` moved), then repeat steps 4–9 for the new commits: review, re-run the checks, update the changelog entry, push, and refresh the PR description, including its "Review" section. A different roadmap task is never "related" — it gets its own PR. If unsure, ask the owner.
- A new branch starts from a fresh `origin/main`.
- **Agents' working files** — the task plan `TASK_PLAN.md` and the PR body `PR_BODY.md` — live in `$(git rev-parse --git-dir)/`: they never get committed and are separate for each git worktree. Short form: `.git/TASK_PLAN.md` and `.git/PR_BODY.md`. Overwrite them at the start of each task. The local `main` is only updated (`git pull`), never committed to. The `.claude/hooks/guard-main.sh` hook blocks commit, push and merge while the current branch is `main`.
- Never commit directly to `main` and never force push.
- **Only the owner merges PRs**, after her own review. Agents never merge or approve PRs and never change the protection of `main` — even if a PR already has an approval.
- Fix the owner's review comments with new commits on the same branch, without rewriting history.
- Commit messages in English, Conventional Commits style: `feat(api): add gift CRUD`.
- PR titles and descriptions in English.

## Language

- Talk to the owner in **Ukrainian**.
- Everything else is in **English**: code, identifiers, comments, commits, branch names, PR titles and descriptions, `CHANGELOG.md`, agent and skill instructions, and messages between agents (briefs, the builder's report, the reviewer's answer).
- Docs in `docs/` are in Ukrainian.

## Commands

Commands for running, testing and checking will appear after tasks 0.2–0.7. When you add them, list them here briefly.
