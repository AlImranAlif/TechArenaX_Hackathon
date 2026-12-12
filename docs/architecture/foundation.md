# ShadeShift foundation architecture

ShadeShift is a pnpm workspace with a Next.js frontend, a NestJS modular monolith, shared Zod contracts, and PostgreSQL accessed through Prisma in the API.

The frontend communicates with the API through HTTP contracts. It does not import Prisma models or query PostgreSQL directly. Domain modules remain within one API deployment until scale or team boundaries justify a service split.

Organization scope, authorization, data provenance, and auditability are cross-cutting requirements for future domain modules. Measurement records must distinguish measured, estimated, stale, low-quality, and missing states. Missing information is unknown and cannot imply safe conditions.

The scheduling engine will be a deterministic domain service. It must keep hard safety constraints separate from optimization goals, report infeasible schedules instead of silently relaxing constraints, retain rule/input versions, and require a human approval before publishing a schedule.
