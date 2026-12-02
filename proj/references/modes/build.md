# build — Issue → code → PR

Arguments (after the mode name):
- Issue number (`12`, `#12`) → `gh issue view <number> --comments`.
- A description → propose creating an issue first, following exactly the process in `references/modes/lead.md` §2a (template `references/issue-templates.md`), to keep a single backlog. The user approves the content before `gh issue create`. For very small work (typo fix, config) where the user doesn't want an issue, just do it; the PR has no `Closes`.
- Empty → ask what needs doing.

Read the project type and check commands in the repo's CLAUDE.md before starting.

## Read when needed

| When touching | Read |
|---|---|
| Schema, migrations, rules, API, functions, cron, push, storage, service deploys | `references/backend.md` |
| Authorization patterns (owner, multi-user/tenant, Firebase, custom backend) and test list | `references/authz-patterns.md` |
| Screens, components, navigation, forms, i18n, theme, E2E | `references/frontend.md` |
| A library, CLI, or project with no UI or user data | §"Other project types" below |
| Writing the PR body | `references/pr-body-template.md` |

## Process

0. **Understand the work:** identify the AC (from `docs/modules/*.md`, or write 2–5 criteria and confirm them with the user). For a bug, **reproduce it before fixing** (failing test, E2E with mocks, isolated environment). If it touches an ADR, stop and ask the user. For large or multi-file work, enter **Plan mode** and present the plan first.
1. **Branch:** `git switch main && git pull && git switch -c fix/N-slug` (or `feat/N-…`, `docs/…`, `ci/…`, `chore/…`).
2. **Do the work:** change only the relevant files. New logic gets tests first. New data gets a migration + authorization tests in an isolated environment. New UI gets E2E. Ask before adding a dependency. When fixing an infrastructure bug, limit it to exactly the affected scope.
3. **Quality gates** (commands in CLAUDE.md): typecheck · lint · format check · test (coverage if core files are touched) · e2e (if the UI changed) · DB tests (if data changed) · build. Record the number of passing tests; for any skipped step, state why.
4. **CHANGELOG:** changes visible to users or library users go into `[Unreleased]`, with links to the PR and issue.
5. **Commit:** `fix(scope): …`, subject ≤ 72 characters. Review fixes are new commits. Follow the user's attribution rules.
6. **PR (only when the user agrees):** `git push -u origin HEAD && gh pr create --base main --body-file …`.
   - `Closes #N`: verified in the environment where the bug happens.
   - `Refs #N`: something is still unverified; say exactly what.
7. **After opening the PR:** `gh pr checks --watch`. If CI is red, `gh run view --log-failed`. Don't force-push once there is a review. The user does the merge.

## Other project types

- **Library/SDK:** every public API change needs tests and docs (docstrings, README, examples). Breaking changes are marked `feat!:`/`BREAKING CHANGE`, recorded in the CHANGELOG under "Changed", and need the user's agreement. Keep the supported runtime version matrix in CI.
- **CLI:** stable flags and subcommands; `--help` kept current; exit codes (0 success, non-zero error); stdout for data, stderr for messages; golden tests (output matching); no prompts without a TTY.
- **API/service:** update the contract (OpenAPI/schema) in the same PR; API tests for 401, 403/404, 422; migrations backward-compatible with the running version (expand → migrate → contract).
- **Static site:** check broken links, a11y, page and image size; review the preview deploy before merging.
- **Data/automation:** inputs and outputs have schemas; re-running gives the same result (idempotent); never commit real data or secrets; provide a dry run.

## Before reporting "done"

- [ ] AC have evidence, or what is unverified is stated clearly.
- [ ] Quality gates pass; diffs, logs and screenshots contain no secrets or personal data.
- [ ] CHANGELOG updated; CLAUDE.md updated if there are new commands or pitfalls; README updated if there are new deployment steps.
- [ ] An entry for this request added to `prompts/LOG.md` (same PR).
- [ ] Commits, PR description, PR comments and issues contain no `Co-Authored-By` or "Generated with Claude Code".

Use alongside: `karpathy-guidelines`; the stack's official skill if installed.
