# ShadeShift foundation architecture

ShadeShift is a pnpm workspace with a Next.js frontend, a NestJS modular monolith, shared Zod contracts, and PostgreSQL accessed through Prisma in the API.

The frontend communicates with the API through HTTP contracts. It does not import Prisma models or query PostgreSQL directly. Domain modules remain within one API deployment until scale or team boundaries justify a service split.

Organization scope, authorization, data provenance, and auditability are cross-cutting requirements for future domain modules. Measurement records must distinguish measured, estimated, stale, low-quality, and missing states. Missing information is unknown and cannot imply safe conditions.

The scheduling engine will be a deterministic domain service. It must keep hard safety constraints separate from optimization goals, report infeasible schedules instead of silently relaxing constraints, retain rule/input versions, and require a human approval before publishing a schedule.

## Initial database boundary

Prisma models the organization, membership, role/permission, facility/zone, worker/acclimatization, task, environmental measurement, assessment, shift/proposal/assignment, safety action, check-in, incident, and audit domains. Every organization-owned row carries `organizationId`. Composite foreign keys include that tenant key so a relation cannot connect rows from different organizations; API authorization must still scope every read and write to the authenticated organization.

Environmental observations preserve metric, unit, measured/estimated classification, source, quality, observed/recorded timestamps, and optional raw payload. Assessments record WBGT provenance separately; database constraints reject unavailable values with a measurement attached and require available values to match a same-tenant WBGT measurement of the same classification and value. Referenced measurement provenance cannot be rewritten in place. No thresholds are seeded by this foundation.

Schedule proposals preserve algorithm and safety-rule versions plus the input snapshot. The database rejects publication without an approver and approval/publication timestamps. The scheduling service must enforce hard safety constraints and return infeasibility explicitly; these tables do not themselves constitute a validated safety policy.
