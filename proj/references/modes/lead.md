# lead — Status, planning, maintenance

Modes in this part:
- `status` → §1. `issue <description>` → §2a. `plan [milestone]` → §2–3. `triage [#issue]` → §4. `report` → §5. `deps` → `references/dependencies.md`.

Principles: **a single backlog (the issue tracker) · each issue fits one PR · each version is a milestone · the agent proposes, the user approves every write to the tracker.**

## 1. Snapshot the state (always first)

```bash
<skill-dir>/scripts/project-snapshot.sh <repo>
```

The script is read-only. It detects package.json, app.json, pyproject.toml, Cargo.toml, pubspec.yaml on its own, and works even on a repo with no commits or remote yet.

| Signal | Proposal |
|---|---|
| No commits yet, or one giant commit | Commit the foundation now; from now on one PR per phase |
| A TODO/ISSUES/STATUS file still has unfinished items | Turn them into issues, link back, ask whether to delete the old file |
| A status file not edited for a long time relative to the latest release | Stale: update it to match the release or drop it |
| A Dependabot PR open more than 7 days | `references/dependencies.md` |
| `[Unreleased]` has content, many commits since the tag | Suggest `/kessie-skills:proj ship release X.Y.Z` |
| Merged branches, local `main` behind remote | Propose cleanup and pull |
| Untracked files that belong to no plan | Ask: commit, gitignore or delete |

## 2a. Create one issue from a description

1. Classify: Feature / Bug / Verify / Chore. Look for duplicates (`gh issue list --search "<keyword>" --state all`); if there is one, propose commenting on the old issue instead of creating a new one.
2. A Feature whose behavior is not in the spec yet: stop. Suggest the user run `/kessie-skills:proj spec <description>` first (the spec belongs to the user), or mark the issue clearly as "not in the spec yet" if the user wants to go ahead anyway.
3. Draft the content per `references/issue-templates.md`: AC (quoted from `docs/modules/*.md` or 2–5 proposed criteria), technical scope, out of scope, closing condition. For size L, propose splitting it into several issues.
4. Present the draft (title, body, labels, milestone). **Create it only when the user agrees:** `gh issue create --title … --body-file … [--label …] [--milestone …]`.
5. Print the issue number and suggest the next step: `/kessie-skills:proj build <number>`.

## 2. From spec to issues

- Each AC group in `docs/modules/*.md` becomes one issue that fits one PR. Templates: `references/issue-templates.md` (Feature, Bug, Verify, Chore).
- Order by dependency: `foundation (CI, config, data model or public API) → core + tests → UI or commands + E2E/golden → integrations and background jobs → real-environment verification → release`. Prefer a thin end-to-end slice first.

## 3. Milestones

- `0.x` is beta: new features bump the minor, bug fixes only bump the patch. `1.0.0` when the v1 scope is done and verified; for a library, when the public API is stable.
- Candidate sources, in order: open bugs → unverified items → "Current limitations" in the spec → new requests → maintenance.
- Present the plan (table of issue · type · size · dependencies · risk · release criteria) for the user's approval **before** creating anything on GitHub.

## 4. Triage

Enough information? → classify (bug/feature/chore/verify) → size (split L) → does it touch an ADR (if so, ask the user) → if a bug only reproduces in the real environment, write the closing condition.

## 5. Progress report

```markdown
# <project> progress — YYYY-MM-DD
Version <tag> · Unreleased <n> · CI main <green/red>
## Done (PR → issue) · ## In progress / blocked · ## Risks and unverified · ## Next proposals (at most 3)
```

Report only what you have checked.

## Don't do without confirmation

Create, close or edit issues/milestones/labels; delete branches; merge; close bot PRs; delete old tracking files.
