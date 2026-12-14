# Changelog

All notable changes to What I Want (WIW). The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

Each PR adds an entry under "Unreleased": one line in plain English with the task id and PR number. On release, the section gets a version number and a date.

Sections: **Added** for new things; **Changed** for changes to existing behavior; **Fixed** for bug fixes; **Removed**; **Security**.

## [Unreleased]

### Added

- Agents plan each task step by step and write tests before code; the plan goes into the PR description. (chore, #2)
- Code rules for agents: the builder's tech stack, layered code (routers → services → repositories), OOP where it helps, reusing and simplifying existing code, short comments only where needed, docstrings with parameters on every class and method, secrets only in environment variables (ADR-17, `code-architecture` skill). (chore, #2)
- A project changelog (`CHANGELOG.md`); agents open PRs themselves with a summary, check results and a short reviewer summary. (chore, #2)
- `scripts/gh-wiw`: agents open PRs as Ksynko without the right to merge them. (chore, #2)
- "Every task goes through a PR" rule: `guard-main.sh` hook, PR template, merging blocked for agents. (0.1, #1)
- Claude Code setup: `CLAUDE.md`, `builder` and `reviewer` subagents, four skills, security settings. (0.1, #1)
- Project docs in `docs/`: spec, architecture, roadmap, AI harness, open questions. (0.1, #1)
- Repository structure: `backend/`, `frontend/`, `infra/`, `.gitignore`, root README. (0.1, #1)

### Changed

- Related changes go into the open PR instead of a new one; agents check open PRs before creating a branch. (chore, #2)
- Agent and skill instructions (`CLAUDE.md`, `.claude/agents/`, `.claude/skills/`) are now in English, and agents talk to each other in English; reports to the owner stay in Ukrainian. (chore, #2)
- PR titles, PR descriptions and this changelog are now written in English. (chore, #2)
