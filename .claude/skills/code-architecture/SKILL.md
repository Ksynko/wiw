---
name: code-architecture
description: How WIW code is structured and written - backend layers (routers, services, repositories, models, schemas), frontend layers, when to use classes, tests first, comments and docstrings, reusing and simplifying code, and keeping secrets only in environment variables. Use whenever you write, change or review backend or frontend code.
---

# Code structure and rules (ADR-17)

## General rules

- **Look for what already exists first.** Before writing a function, component or utility, search the repository for something similar (`grep`, `glob`). Extend what exists instead of duplicating it.
- **Simpler is better.** If you see a simpler way within the task, simplify. Don't simplify outside the task in passing; suggest it in your report instead.
- **No premature abstractions.** Extract shared code when the same piece appears a third time, not "just in case".
- Delete code that your change made unnecessary.
- Names say what the code does; a comment explains "why", not "what".

## Backend: layers (an MVC analogue)

```
api/            controllers: HTTP — parse the request, call a service, return the response
schemas/        views: Pydantic request and response schemas, separate for each role
services/       business logic: classes like GiftService, ReservationService; permissions.py
repositories/   database access: all SQLAlchemy queries live here, classes like GiftRepository
models/         SQLAlchemy models (tables)
domain/         pure domain logic without IO: enums, value objects (Money, PriceTier)
adapters/       external services (ADR-16)
core/           settings, database session, dependency wiring, base errors
```

**Dependencies flow one way only:** `api → services → repositories / adapters → models`. Any layer may use `schemas/` and `domain/`; they depend on nothing. Background workers (`workers/`) call the same services as routers; `core/` wires their dependencies without FastAPI.

- A router contains no SQL and no business rules.
- A service doesn't import FastAPI and doesn't write SQL.
- A repository knows nothing about HTTP and doesn't decide who sees what: it gets visibility conditions as parameters from the service (see the `permissions-and-privacy` skill).
- **The transaction boundary and DSQL conflict retries live in the service**, through a helper or unit of work from `core/`. Repositories work inside the transaction they are given.
- Dependencies are passed to the constructor (`GiftService(repo, permissions, storage)`). FastAPI wires them with `Depends` in `core/`.
- Services raise domain errors (`NotFound`, `Forbidden`, `Conflict`). One place in `core/` maps them to HTTP status codes.
- All IO is async. mypy in strict mode; `Any` only with a reason.

## OOP: where it fits

- **Classes** for services, repositories and adapters: they have state (their dependencies) and several related methods.
- **Interfaces** with `typing.Protocol`, so tests can plug in fakes. We don't use `abc.ABC`, to avoid two styles.
- **Value objects** as `@dataclass(frozen=True)`: money, a price threshold, a share-link token.
- **Composition over inheritance.** Inheritance only when shallow and only for a real "is a kind of".
- A small pure function without state can stay a function; no class for the sake of a class.

## Frontend: layers

```
src/api/        data: the client generated from OpenAPI and thin wrappers
src/features/   product features: features/gifts/{components, hooks, model}
src/components/ shared UI components without business logic
src/routes/     pages and routes
src/locales/    uk.json, en.json
```

- Components only render. Logic lives in hooks (`useGifts`, `useReserveGift`); API calls go only through `src/api/`.
- Server state through TanStack Query; local state with `useState`. A global store only when there is really no way around it.
- React with function components and hooks; classes on the frontend only where they are natural (for example, an API error type).
- TypeScript in strict mode, no `any`.
- The admin app (ADR-15) is a separate react-admin app with the same layers; its `dataProvider` lives in its own `src/api/`.

## Comments and docstrings

- **Inline comments** only where the code can't explain **why** it is written that way: a DSQL workaround, a security reason, a non-obvious business rule. One short line. Don't restate what the code does; don't leave commented-out code.
- **A docstring on every class, method and function**, short: a one-line description, then every parameter (except `self`/`cls`); also what it returns and what it raises when that isn't obvious. In English, like all code.
- Python, Google style:

```python
async def reserve(self, item_id: UUID, viewer: Viewer) -> Reservation:
    """Reserve a gift for the viewer.

    Args:
        item_id: Gift to reserve.
        viewer: Person making the reservation.

    Raises:
        Conflict: The gift is already reserved.
    """
```

- TypeScript, TSDoc with `@param` on every exported function, hook, class and method; `@returns` only when the return value isn't obvious; for components, a short note on every `Props` field.
- Descriptively named test functions (`test_owner_never_sees_reservations`) need no docstring.
- Linters check this (task 0.7): ruff with the `D` rules and the Google convention (not for tests, modules, packages or magic methods), and `eslint-plugin-jsdoc`. Linters can't see whether **every** parameter is described — the reviewer checks that.

## Secrets (credentials) only in environment variables

- No passwords, keys, tokens or connection strings in code, tests, fixtures, logs or commits.
- The backend reads settings only through pydantic-settings, from environment variables.
- Every new variable goes into `.env.example` with a made-up value and a comment. `.env` is never committed.
- **The frontend has no secrets at all.** Everything in `VITE_*` ends up in the browser and is public.
- In AWS a Lambda environment variable holds only the secret's **name or ARN**; the code reads the value at runtime from Secrets Manager or SSM Parameter Store through the `Secrets` adapter (ADR-16), with caching. Never put a secret's value into an environment variable: it is visible in the console and in the CloudFormation template.
- Aurora DSQL has no password: the app gets an IAM token (ADR-03).
- Logs contain no tokens, passwords or personal data (email, address).

## Tests first, then code

Every task starts with a step-by-step plan (see `builder`). On each step: a test that fails for the expected reason → minimal code → simplify → commit.

## Tests by layer

- **Services:** unit tests with fake repositories and adapters.
- **Repositories:** integration tests against Postgres in Docker.
- **API:** tests through `httpx.AsyncClient`, including the role matrix (the `permissions-and-privacy` skill).
- **Frontend:** Vitest and Testing Library for hooks and components; end-to-end scenarios with Playwright.
