# Project types and how the workflow adapts

A project can be several types at once (e.g. a mobile app + its own API). Combine the requirements of the relevant types. Record the project type in the idea brief and CLAUDE.md.

## Summary table

| Type | Spec (phase 1) | Key architecture decisions | Required AC (beyond functional AC) | Main test layers | Release channel |
|---|---|---|---|---|---|
| **A. App with user data** (mobile/desktop, one person owns the data) | Full: RequirementsOutline + module breakdown | Client framework, BaaS or custom backend, auth, owner-based authorization, push/background jobs | Empty · invalid input · reload keeps data · **other accounts are denied** · network errors don't fake success · native (Back, keyboard, permissions) | Unit · E2E (mock backend) · isolated DB/emulator · **real device** | Installer (APK/IPA/desktop) + checksum, or store |
| **B. Multi-user web app / SaaS** (teams, organizations) | Full + role model (owner/admin/member) | Tenant model (`org_id` column + membership), role-based authorization, staging/prod environments, billing (if any) | As A + **outsiders are denied** · correct permissions per role · invite/leave organization · no data leaks between tenants | Unit · E2E · role-based authorization tests · staging smoke test | Deploy (preview → staging → production), with rollback |
| **C. API / service** | Shortened RequirementsOutline + **API contract** (OpenAPI/GraphQL schema) | Framework, DB, authn/authz middleware, API versioning, deploy, observability (logs/metrics) | 401 without token · 403/404 when accessing others' resources · 422 invalid data · idempotency for writes · rate limiting | Unit · API/contract tests · isolated DB · post-deploy smoke test | Deploy or container image; API changelog; deprecation policy |
| **D. Library / SDK / package** | **Public API** + usage examples; no UI-style module breakdown | Supported languages and runtimes, public API surface, minimal dependencies, semver policy | README examples run · invalid input gives clear errors · no API breaks between minors · runs on every supported runtime | Unit · runtime matrix tests · type and public API checks · doc tests | Publish to a registry (npm/PyPI/crates/pub) with provenance; tag + Release |
| **E. CLI** | List of commands, flags, examples; exit codes | Language, distribution (binary, npm -g, brew, pipx), configuration (file/env) | Correct `--help` · correct exit codes · stdout is data, stderr is messages · no prompts without a TTY · runs on supported OSes | Unit · **golden tests** (output matching) · OS matrix tests | Per-OS binaries + checksum, or a published package; brew formula (optional) |
| **F. Static site / landing / docs** | Shortened: page list, content, SEO goals; no backend ADR needed | Generator, hosting, forms or analytics (privacy) | No broken links · basic a11y · renders correctly on mobile · correct meta/OG | Build · link check · Lighthouse/a11y · preview deploy | Static hosting deploy (preview for each PR) |
| **G. Data / automation / script** | Inputs, outputs, schedule, data sources | Runtime, scheduling (cron/CI), data storage, secrets | Re-running gives the same result (idempotent) · dry run · invalid data rejected with a log · no real data exposed in logs | Unit · tests with small sample data · trial runs on a data copy | Scheduled job, or package; run instructions |
| **H. Extension / bot / integration** | Permissions to request, events, interaction flows | Platform API (Chrome, Slack, Discord, Telegram…), token storage, webhooks | Request minimal permissions only · tokens never exposed · handle rate limits · webhooks verify signatures | Unit · tests against a mocked platform API · trial in a real workspace or browser | Platform store (review required), or self-hosted |

## Which phases can be shortened

| Type | Drop or shorten |
|---|---|
| D, E | No data authorization, no device checklist; `build` › frontend only if there is a UI |
| F | No backend or authorization ADR; the spec can be a single page; there may be only one milestone |
| G | No UI E2E; replaced by trial runs on a data copy |
| C | No frontend; "real device" is replaced by a post-deploy smoke test |

**Never drop:** the idea brief (even half a page), the stack ADR, CLAUDE.md, CI, CHANGELOG, the issue → PR process, evidence reports that include what is unverified.

## Questions to identify the type

1. Is there a user interface (app, web, CLI, none)?
2. Who owns the data: one person, a group, or is there no user data?
3. Is the product **used** (app, site), **called** (API, bot), or **installed into other code** (library)?
4. How is it released: installer, deploy, publish to a registry, or a schedule?
