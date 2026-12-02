# Data, authorization, background jobs

Per-platform implementation lives in `references/authz-patterns.md` (Postgres/Supabase RLS, Firebase Rules, custom backend).

## Invariant principles

1. **Authorization at the data layer or server, never only in the client.** Every table or collection holding user data checks the owner.
2. **Block cross-account references:** if record A points to record B, B must have the same owner (composite FK `(owner_id, ref_id)`, a rule checking `get(ref).owner == uid`, or a query with an owner condition).
3. **Migrations are append-only:** a new file for each change, numbered in increasing order. Never edit a file already applied in any environment.
4. **Important constraints also live in the DB** (check, unique, trigger), not only in client-side validation.
5. **Creation time is set by the server and doesn't change on update or upsert.** Use it as a stable secondary sort key. Old data lacking this field must still be readable.
6. **Least-privilege functions:** functions, RPCs or the admin SDK are granted only to the role that needs them. Pin `search_path` or use fully qualified names. Check identity inside the function.
7. **Secrets only on the server** (service role, admin key, cron secret). The client only has public variables.
8. **Error contract:** return stable error codes. The client only shows messages mapped from codes. Never return stack traces or internal payloads. Never log personal or financial data or tokens.
9. **Don't create sample data in real accounts** unless the spec requires it.

## Process for a data change

1. Read the data contract in the module breakdown. If it's missing, add it via `/kessie-skills:proj kickoff` › requirements.
2. Write the new migration or rules following the platform's pattern.
3. **Write the authorization tests before applying** (list in `references/authz-patterns.md` §Minimum authorization test list):
   owner can read and write · other accounts can't read, update or delete · no cross-account references · anonymous is denied · constraints block invalid data · timestamps don't change on update or upsert · the migration re-runs safely if designed to be idempotent.
4. Run on an **isolated DB or emulator** (Postgres container, Firebase emulator), **never** against the real environment.
5. Hook the test suite into CI (the suite list must be explicit) and the README (local run command).
6. Update the client-side schema (zod, pydantic…) and the I/O layer. New fields are nullable so old data stays readable.
7. The PR states clearly which migration must be applied to the real environment, and how. The CHANGELOG has "Upgrade notes".

## Applying to the real environment

- **The agent never runs write commands against production itself.** The agent prepares the files and commands; the user confirms and then runs them.
- Choose **one** way of applying from the start (a CLI with a migration history table, or manually through the console). If you must run something by hand, record it and plan a baseline before going back to the CLI.
- Before applying: run a read-only script to see the current state. After applying: verify with queries under the user role (inside a transaction, then roll back) and try the real app. Record the result with the date.
- If a migration bundle is needed for a brand-new environment: a guarded script that refuses to run if the DB already has tables.

## Background jobs, cron, push

- Cron endpoints require a secret (header), accept only the right method, and return no error details.
- Prevent duplicate sends with a lease or idempotency key. Cap retries. Invalidate broken device tokens.
- **Intentional fallback** when an optional service isn't configured (e.g. no push token → use a local notification). Record it in CLAUDE.md under "Fragile spots".
- Don't promise "on the minute" or "exactly once" if the infrastructure doesn't guarantee it. State the limits in the README.

## Basic performance

Index the columns filtered and sorted by owner (`(owner_id, date)`). Select only the columns you use. Paginate when a list can grow large. RLS policies call the identity function once per statement (e.g. `(select auth.uid())`).

External skills: `supabase`, `supabase-postgres-best-practices` (Supabase); `postgres-pro`, `api-designer`, `database-optimizer` (Jeffallan); plugins `database-design`, `backend-development`, `backend-api-security` (wshobson); `api-and-interface-design` (addyosmani).

## Separately deployed services (API, worker)

- Separate environments: local → staging → production; configured through environment variables, with a `.env.example`.
- Health check (`/healthz`) and readiness; structured logs without personal data; minimal metrics (error rate, latency).
- Migrations backward-compatible with the running version: expand (add columns or tables) → deploy code → migrate data → contract (remove the old) in a later release.
- The API contract (OpenAPI/schema) is updated in the same PR; breaking changes get a new version or a deprecation period.
- Rollback-able: keep the previous image or build; migrations don't delete data in the same deploy.
