# Building a project with kessie-skills (`/kessie-skills:proj`)

You **don't need to type commands**: just say what you want to do, and the agent invokes the matching `/kessie-skills:proj <mode>` (you can still type it yourself if you want). Before moving to the next phase the agent asks first. You decide the spec, the design, the architecture, and every outward-facing action (push, PR, merge, tag, release, issue creation).

```
        ┌──────────── KICKOFF (once) ─────────────────┐
idea → proj kickoff → idea brief → spec + AC → ADR → (DESIGN.md) → scaffold + CI → backlog
        └──────────────────────────────────────────────┘
                                   │
        ┌──────────── DAILY LOOP ─────────────────────┐
        │  proj spec ←── new ideas, changes, inbox      │
        │    ↓ (you decide)                             │
        │  proj plan | proj issue ──→ issue             │
        │    ↓                                          │
        │  proj build <#issue> ──→ PR ──→ CI ──→ merge  │
        └──────────────────────────────────────────────┘
                                   │ enough features for a version
        ┌──────────── RELEASE ────────────────────────┐
        │  proj ship verify → ship security → ship release X.Y.Z → artifact → check in the real environment │
        └──────────────────────────────────────────────┘
        Periodically: proj status · proj report · proj deps · proj triage · (empty) = next step
```

(`/kickoff` is short for `/kessie-skills:proj kickoff`; the other commands work the same way.)

## 1. Kickoff (once per project)

| Step | You type | The agent does | You decide |
|---|---|---|---|
| 1 | `/kessie-skills:proj kickoff An app for managing …` | Identifies the project type, interviews you one question at a time → a 1-page idea brief | v1 scope, out of scope |
| 2 | (continues in kickoff) | Writes `RequirementsOutline` + `docs/modules/*.md` with AC tables | Approve the spec |
| 3 | (continues) | Proposes 2–3 stack and architecture options with one recommendation → ADR | Choose stack, auth, backend |
| 4 | (continues, if there is a UI) | Proposes 3 DESIGN.md templates, or drafts a custom one | Choose or approve the design |
| 5 | (continues) | Initializes the project with the framework's official tool, runs the scaffold (17 files: README, CHANGELOG, CLAUDE.md, docs, CI, PR/issue templates, `spec-inbox.md`, `prompts/LOG.md`), writes the first entry in `prompts/LOG.md`, gets CI green. CLAUDE.md always has 4 rules: save prompts to `prompts/LOG.md`; no AI attribution (`Co-Authored-By`, "Generated with Claude Code"); a "Companion skills" section (`proj`, `karpathy-guidelines`; if one isn't installed, the agent suggests the install command); the agent invokes skills on its own per the "When to invoke" column | Create the GitHub repo, push the first commit, protect `main` |
| 6 | `/kessie-skills:proj plan` | Splits the AC into PR-sized issues, in dependency order, grouped into milestone `0.1.0` | Approve before issues are created |

You can stop partway: next time, type `/kessie-skills:proj kickoff adopt .` and the agent reads the current state and carries on.

## 2. Daily loop

**You have an idea or want to change behavior** (that's the spec's job, not the code's):
- Jot it down in `docs/spec-inbox.md`, and when you have time type `/kessie-skills:proj spec inbox`; or
- `/kessie-skills:proj spec I want to add …` and the agent splits the ideas, asks at most 3 questions, and shows a diff; or
- `/kessie-skills:proj spec discuss <topic>` to talk it through one question at a time until you say "decided".

Once decided: `/kessie-skills:proj plan` (several issues) or `/kessie-skills:proj issue <description>` (one issue).

**You hit a bug or a small chore:** `/kessie-skills:proj issue Bug …`. The agent looks for duplicate issues, drafts it from the Bug template with a closing condition, and creates it only after you approve.

**Doing the work:**

```
/kessie-skills:proj build 12
```

The agent reads the issue → reproduces it (if it's a bug) → creates a `fix/12-…` branch → writes tests first → codes → runs the quality gates → updates the CHANGELOG → commits → **asks you** before pushing and opening the PR (`Closes #12` if verified, `Refs #12` if a part still needs a device or production) → watches CI. You review and merge.

If you type `/kessie-skills:proj build <description>` without an issue, the agent proposes creating the issue first (same template as `lead issue`). Very small tasks can be done right away.

**Changing the UI:** `/kessie-skills:proj design apply` (tokens + style guide first, one PR per group of screens). To change the style, type `/kessie-skills:proj design` and choose again.

## 3. Release (when the milestone is complete)

| You type | The agent does |
|---|---|
| `/kessie-skills:proj ship verify` | Maps every AC in the milestone to evidence; points out what is unverified; drafts a real-environment checklist for the project type |
| `/kessie-skills:proj ship security` | Reviews secrets, authorization, errors and logging in the milestone's changes |
| `/kessie-skills:proj deps` | Triages Dependabot, audits dependencies |
| `/kessie-skills:proj ship release 0.1.0` | Runs the check script → version PR (version, CHANGELOG, badge) → after you merge: tag → GitHub Release → artifact (installer, deploy, or publish depending on the project type). **Each step asks you first** |

Then you check the artifact you just released (real device, staging, the freshly published package…) against the checklist; bugs you find go through `lead issue`.

## 4. Periodically (weekly, or when you come back after a while)

- `/kessie-skills:proj status`: a script snapshots the state (branch, stray files, version, Unreleased, issues/PRs/milestones, CI) and suggests what to do next.
- `/kessie-skills:proj report`: a short progress report.
- `/kessie-skills:proj triage`: sorts new issues.
- `/kessie-skills:proj deps`: dependencies.

## What each file holds

| File | Role | Who edits it |
|---|---|---|
| `docs/spec-inbox.md` | Raw ideas | You |
| `docs/RequirementsOutline.md`, `docs/modules/*.md` | Decided spec + AC + decision history | Agent proposes, you approve |
| `docs/decisions/*.md` | ADRs (technical, design) | Agent proposes, you accept |
| `DESIGN.md` | What the UI looks like | Through `/design` |
| `CLAUDE.md` | How to build, commands, pitfalls, core workflow rules (short) | Agent updates it in the same PR as related changes |
| `prompts/NN-*.txt` | Phase-by-phase task prompts (when most of the build spans many sessions) | Agent |
| GitHub Issues + milestones | The single backlog | Agent drafts, you approve |
| `CHANGELOG.md` | User-visible changes | Agent, in every PR |

## When another project uses a different workflow (e.g. ECC)

The agent may invoke the `proj` skill in any project when a request matches its description. If a project uses a different workflow, write in that project's CLAUDE.md: "Do not use the `kessie-skills:proj` skill", or disable the plugin for that project (`/plugin`).
