# Project Context (`CLAUDE.md`)

> Keep this file focused on **how to build and work in this repo**.
> Put bug-hunting rules and PR rejection criteria in `REVIEW.md`, not here.

## Stack

- **Backend:** <!-- e.g. Node 22 / TypeScript / Fastify (or .NET 9 / Go / Python) -->
- **Frontend:** <!-- e.g. React 19 / Vite / Tailwind -->
- **Database:** <!-- e.g. PostgreSQL 16 + Prisma / Drizzle / EF Core -->
- **Tests:** <!-- e.g. Vitest + Playwright (or xUnit / pytest) -->

## Key Commands

```bash
# Install dependencies
npm ci

# Run locally
npm run dev

# Typecheck & lint
npm run typecheck
npm run lint

# Run tests
npm test

# Production build
npm run build
```

## Architecture & Boundaries

- `src/api/` — HTTP handlers, request validation, auth middleware (no raw SQL here).
- `src/domain/` — business logic and domain invariants (framework-agnostic).
- `src/infra/` — database repositories, external HTTP clients, queues.
- `src/web/` — UI components and client state.

## Working Rules

- Read surrounding files before editing; match existing naming and patterns.
- Keep diffs scoped to the requested task — no drive-by refactors.
- Run `./scripts/verify_diff.sh` before finishing any task.
- When changing API contracts or DB schemas, update tests in the same commit.
