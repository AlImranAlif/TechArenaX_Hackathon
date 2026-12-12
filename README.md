this is my vibe coding hackathon

# ShadeShift

ShadeShift is a workplace heat intelligence and workforce safety planning platform. It helps supervisors understand heat exposure by work zone, plan safer task timing and worker assignments, verify safety actions, and review operational decisions.

The signature capability is a heat-aware workforce scheduling engine. It is decision support: safety limits are configurable and require professional validation, missing measurements are treated as unknown, hard safety constraints are never silently relaxed, and a human must approve a schedule before publication.

## Repository layout

- `apps/web` — Next.js App Router application
- `apps/api` — NestJS modular monolith and Prisma data access
- `packages/contracts` — shared Zod schemas and inferred API types
- `packages/config` — shared TypeScript configurations
- `docs` — architecture and safety rule documentation

## Requirements

- Node.js 26 LTS
- pnpm 10.34.10
- A locally installed PostgreSQL server

## Local development

1. Ensure your local PostgreSQL 18 service is running.
2. Create the `shadeshift` database (instructions below).
3. Copy `.env.example` to `.env` with `cp .env.example .env`, then replace `YOUR_PASSWORD` with the password for your local PostgreSQL user. Keep `.env` out of source control.
4. Install dependencies with `pnpm install`.
5. Validate the Prisma schema and generate the Prisma client with `pnpm db:validate` and `pnpm db:generate`.
6. Start the web app and API with `pnpm dev`.

### Create the local database

From Git Bash, connect to the default PostgreSQL database as the `postgres` user:

```bash
psql -U postgres -h localhost -p 5432 -d postgres
```

If `psql` is not on `PATH`, this machine's PostgreSQL 18 installation can be called directly:

```bash
"/c/Program Files/PostgreSQL/18/bin/psql.exe" -U postgres -h localhost -p 5432 -d postgres
```

At the `psql` prompt, run:

```sql
CREATE DATABASE shadeshift;
```

Alternatively, run the SQL in pgAdmin's Query Tool while connected to the `postgres` database. In `.env`, set `DATABASE_URL` to a URL matching your local PostgreSQL username and password. Percent-encode reserved characters in the password, for example:

```dotenv
DATABASE_URL="postgresql://postgres:YOUR_PASSWORD@localhost:5432/shadeshift?schema=public"
```

The web app is available at `http://localhost:3000`, the API at `http://localhost:4000`, and OpenAPI documentation at `http://localhost:4000/docs`.

Useful checks: `pnpm typecheck`, `pnpm test`, `pnpm build`, and `pnpm test:e2e`.

This repository currently contains the monorepo foundation. Business workflows and the complete database schema will be introduced in later milestones.
