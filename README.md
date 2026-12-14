# What I Want (WIW)

A wishlist you can organise by occasion, price and person, share with family, friends or colleagues, and open by link without an account. People reserve gifts so nobody buys the same thing twice — and the owner never sees what's been reserved.

Pet project. Documentation is in Ukrainian.

## Structure

| Folder | What's inside |
|---|---|
| `backend/` | FastAPI API, workers, migrations, tests |
| `frontend/` | React + Vite app and admin panel |
| `infra/` | AWS CDK stacks (deployed from phase 1.5) |
| `docs/` | Spec, architecture, roadmap, AI harness — the source of truth |
| `.claude/` | Claude Code configuration: subagents, skills, hooks |
| `scripts/` | Helper scripts, e.g. `gh-wiw` for opening PRs as Ksynko |

Start with [`docs/README.md`](docs/README.md). Changes are listed in [`CHANGELOG.md`](CHANGELOG.md). For AI agents working in this repo: [`CLAUDE.md`](CLAUDE.md).

## Status

Phase 0 — local foundation. See [`docs/ROADMAP.md`](docs/ROADMAP.md).
