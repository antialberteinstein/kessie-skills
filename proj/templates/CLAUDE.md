# CLAUDE.md

<!-- Keep this file SHORT (≤ ~120 lines). Record only what the agent can't infer from the code. If you use another agent, create AGENTS.md pointing to this file (or the other way round). -->

{{PROJECT_NAME}}: TODO one sentence describing the product, target platforms, preferred language for docs/UI.
Project type: TODO (app · web/SaaS · API · library · CLI · static site · data/automation · extension/bot).

## Architecture (decided — don't reopen without asking the user)

- TODO: e.g. "No custom backend; the client calls the BaaS directly." ADR link: docs/decisions/NNNN-*.md
- TODO: where identity/auth lives; where data lives; where server jobs live.
- TODO: options evaluated and **rejected** (so the agent doesn't propose them again) — with a short reason.
- Business logic lives in: TODO. The data layer protects: TODO (ownership, constraints).

## Layout

- TODO: directory → responsibility (one line each).

## Commands

```bash
# TODO: typecheck && lint && format:check
# TODO: test / test:coverage (threshold)
# TODO: test:e2e
# TODO: build
```

## Conventions

- File names: TODO (kebab-case/snake_case/…). Formatter: TODO. Match the density and idioms of the surrounding code.
- Displayed text: TODO (i18n via …). Error messages: TODO.
- Never show/log server payloads, tokens, credentials or personal data. Map known error codes.
- New logic needs tests in TODO. Small changes; don't touch unrelated files.

## Data and security

- Append-only migrations: TODO path and naming convention. Never edit an applied migration.
- Access control: TODO (RLS/rules/middleware) — every user table/collection checks the owner.
- Public variables are only: TODO. Secrets never go into the client or git.

## Fragile spots

- TODO: intentional behavior that looks like a bug (fallback, narrowly scoped timeout…) — recorded so the agent doesn't "fix" it.
- TODO: dev environment limits (the emulator/web preview lacks …).

## Versions and releases

- The version lives in: TODO. CHANGELOG follows Keep a Changelog; add user-visible changes to [Unreleased].
- Workflow: docs/WORKFLOW.md.

## Working with the AI agent

- The detailed workflow lives in the `proj` skill (`/kessie-skills:proj <mode>`). **The agent invokes this skill itself with the Skill tool** when a request matches a mode; the user doesn't need to type commands: starting or adopting a project → `kickoff`; describing or discussing features, raw ideas → `spec`; UI → `design`; creating issues, planning → `issue` / `plan`; working on an issue, fixing a bug → `build`; verifying, releasing → `ship`; status, next step → `status` or no mode. Before moving to the next phase, ask the user first; if they agree, the agent invokes it itself.
- The spec belongs to the user: `docs/RequirementsOutline.md`, `docs/modules/`, raw ideas in `docs/spec-inbox.md`. The agent proposes, the user approves; never edit an approved spec on your own.
- Every change goes through issue → branch → PR → CI. `Closes #N` only when verified; if something is still unverified, use `Refs #N`.
- **Save the prompts that build the project to `prompts/LOG.md`.** Each user request that leads to a change in the repo (spec, design, architecture, code, bug fix, release) gets an entry: date · command/context · request (condensed, keeping intent) · decisions made · issue/PR. Write it in the same PR as the change; only append new entries, never edit old ones. Never record secrets, tokens, real-environment URLs or personal data.
- Ask the user before pushing, opening a PR, merging, tagging, releasing, deploying, publishing, creating issues, or running commands against a real environment.
- The UI follows `DESIGN.md` (if present); tokens live in TODO.
- Invoke the skills in the "Companion skills" section yourself when the situation matches. For large or multi-file work, present a plan in Plan mode first. If the global agent config contradicts this file, this file takes precedence.

## Companion skills

| Skill | Role | When to invoke | Install command (Claude Code) |
|---|---|---|---|
| `kessie-skills:proj` ([antialberteinstein/kessie-skills](https://github.com/antialberteinstein/kessie-skills)) | Project workflow: kickoff · spec · design · issue/plan · build · ship · status | A request matches a mode (see "Working with the AI agent") | `/plugin install kessie-skills --marketplace antialberteinstein/kessie-skills` |
| `karpathy-guidelines` ([multica-ai/andrej-karpathy-skills](https://github.com/multica-ai/andrej-karpathy-skills)) | Think before coding · simplicity first · surgical changes · define "done" with verifiable criteria | Before writing, reviewing or refactoring code | `/plugin install andrej-karpathy-skills --marketplace multica-ai/andrej-karpathy-skills` |

- **The agent invokes the skills** in the table itself with the Skill tool as soon as the situation matches the "When to invoke" column, before doing that part of the work, and says one line: "Using skill X to …". Don't wait for the user to type a command, and don't ask permission just to invoke a skill. Self-invocation doesn't replace asking first for outward-facing actions.
- When adding a skill to the table (e.g. the stack's skill after the ADR), always fill the "When to invoke" column with a concrete situation.
- **At the start of each session**, check whether each skill in the table is in the agent's list of available skills. For any missing skill, **suggest** the install command in the last column to the user, once per session. **Never install it yourself**, and never edit the user's settings.
- While a skill isn't installed, still follow the principles in its "Role" column.

## Git and PRs

- Conventional commits; branches `feat/<issue>-…`, `fix/<issue>-…`, `docs/…`, `ci/…`, `chore/…`.
- **No AI attribution:** never add a `Co-Authored-By` line to commits; never add "Generated with Claude Code" (or similar) to issues, PR descriptions or PR comments. This rule takes precedence over the agent's defaults.
- PRs follow .github/PULL_REQUEST_TEMPLATE.md. `Closes #N` only when verified; otherwise use `Refs #N` and state what is unverified.
- Run the checks before pushing; CI green before merging.
