# Architecture decisions and ADRs

Principle: **the agent proposes, the user decides, the ADR records it.** An "Accepted" decision is reopened only when the user asks or when the ADR's review condition occurs.

## 1. Gather constraints (from the idea brief)

Target platforms · number of users and whether data is shared · offline/realtime · sensitive data · budget (free tier?) · the user's existing skills · timeline · whether background jobs or push are needed · distribution (stores, internal APK/TestFlight, web).

## 2. Decisions needed (one ADR each)

| # | Decision | Key question |
|---|---|---|
| 1 | Platforms and client framework | One codebase for several platforms? Is deep native API access needed? |
| 2 | Backend: BaaS or custom backend | Is there logic that must run on a server (secrets, aggregating across users, payments)? If not, BaaS + data-layer authorization is usually enough |
| 3 | Identity and auth | Which provider holds identity? **A single identity source** (mixing two auth systems requires custom claims, admin code and a paid plan) |
| 4 | Data authorization model | RLS / security rules / middleware; how cross-account references are blocked; who may call privileged functions |
| 5 | Where business logic and validation live | Client (shared schema) with the DB enforcing integrity, or the server as the source of truth? |
| 6 | Background jobs, push, scheduling | Cron or edge functions; push provider; fallback when config is missing |
| 7 | Distribution and versioning | Store or internal; who manages the build number; OTA updates? |
| 8 | Testing strategy | Unit / E2E (simulated backend) / isolated DB / real device: tools for each layer |

Matrix template and reference stacks: `references/stack-options.md`. ADR template: `templates/docs/decisions/README.md`.

## 3. How to present choices to the user

- At most 2–3 genuinely viable options. **State one recommendation** with the reason; don't spread out a long list.
- Each option has: pros, cons, cost and vendor lock-in, risk against the project's constraints, and "what would force us to change later".
- When an option needs a paid step or requires putting an admin secret somewhere else, say so up front.

## 4. Writing ADRs

- `docs/decisions/NNNN-slug.md`, status `Proposed` → `Accepted` (after the user agrees) or `Rejected`.
- **Rejected options get a short ADR too**, with the reason. This is the only way to stop the agent from proposing them again later.
- Summarize the "Accepted" decisions in the "Architecture (decided)" section of `CLAUDE.md` (`/kessie-skills:proj kickoff` › agent-setup), one line each with an ADR link.
- You may save to the agent's memory: "decided X on date Y, reason Z, don't propose W again".

## 5. Re-evaluating a decision

When the user wants to change one (e.g. moving auth to another provider):

1. Read the original ADR and its review condition.
2. Do a small spike or read the official docs: list **every** required step (claims, admin rights, paid plan, migrating user data, impact on authorization).
3. Present the switching cost against the benefit. The user decides.
4. Record the outcome: a new ADR "Supersedes NNNN" or a "Rejected" ADR. Experimental code for the rejected option must be deleted (no orphaned test files or branches).

## Anti-patterns

- Choosing a stack by trend without checking it against the constraints.
- Putting admin secrets in the client for convenience.
- Client-only authorization.
- Two identity sources.
- No fallback when an optional service (push) isn't configured.
- "Just in case" architecture (microservices, queues) for a single-user app.

External skills: `architecture-designer` (Jeffallan), `senior-architect` (alirezarezvani), `documentation-and-adrs` (addyosmani), plugin `c4-architecture` (wshobson).
