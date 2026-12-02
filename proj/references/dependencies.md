# Dependency management


**Dependabot** (created by `/kessie-skills:proj kickoff` › repo-setup): weekly, with a PR limit, grouping packages that move together, and `ignore` on majors of framework-pinned packages.

Triaging an update PR:

| Situation | Proposal (the user approves) |
|---|---|
| Patch or minor of a pure library, CI green | Merge |
| A native package or framework plugin within the compatible range (check with the framework's tool, e.g. `npx expo install --check`, `flutter pub outdated`) | Merge, note that a rebuild is needed |
| A framework-pinned package beyond the compatible range | Close with the comment "upgrade together with the framework", add an `ignore` rule |
| CI red | Read the log. If the fix is small, do it in a separate PR; otherwise close and create an issue |

**Upgrading the framework or SDK** (its own `[Chore]` issue): read the release notes → use the official upgrade tool → review the places in the code that import library internals (listed under "Fragile spots" in CLAUDE.md) → run all quality gates and the build → re-audit → CHANGELOG "Maintenance" and "Upgrade notes" → verify on a device with the new build.

**Audit:** run `npm audit --omit=dev`, `pip-audit`, `cargo audit`… at every release. Warnings with no compatible patch go into `docs/SECURITY.md` (advisory, exposure path, reason for temporary acceptance). **Never use `audit fix --force`** when it proposes downgrading the framework. New warnings in runtime dependencies get an issue.
