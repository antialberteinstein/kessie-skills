# Kessie Skills

<div align="center">

[![Sync Skills README](https://github.com/antialberteinstein/kessie-skills/actions/workflows/sync-skills-readme.yml/badge.svg)](https://github.com/antialberteinstein/kessie-skills/actions/workflows/sync-skills-readme.yml)
<!-- SKILLS_COUNT_START -->![Skills Count](https://img.shields.io/badge/skills-10-blue.svg?style=flat-square)<!-- SKILLS_COUNT_END -->
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=flat-square)](./LICENSE)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg?style=flat-square)](./CONTRIBUTING.md)

**A lightweight, high-signal collection of agent skills for Claude Code, Codex, and Gemini CLI / Antigravity.**

[Skills Included](#skills-included) • [Prerequisites](#prerequisites) • [Installation](#installation--deployment) • [Usage](#usage) • [Structure](#repository-structure) • [Automation](#automated-skills-sync) • [Contributing](#contributing)

</div>

---

## Overview

**Kessie Skills** automates key stages of the software delivery lifecycle using specialized LLM workflows. It enables your AI pair programmer to investigate and solve GitHub issues with full test validation, to conduct structured, multi-dimensional pull request reviews, and — via `proj` — to run a whole project from idea to release (kickoff, spec, DESIGN.md, issues, build, ship) for any project type and stack.

---

## Skills Included

<!-- SKILLS_TABLE_START -->
| Skill | Trigger / Slash Command | Description |
| :--- | :--- | :--- |
| **[`add-preset`](./add-preset/SKILL.md)** | `/add-preset` | Add or edit a preset in the /setup-project catalog, after looking up real components in ECC and the official marketplace |
| **[`agy-delegate`](./agy-delegate/SKILL.md)** | `/agy-delegate` | Orchestrate the Antigravity CLI (agy) as a sub-agent. Claude plans, defines acceptance tests and benchmarks up front, and makes the final call; agy implements each task via `agy -p` and handoff documents in .handoff/. Use this skill whenever the user mentions agy, Antigravity, "delegate to agy", "let agy do it", wants Claude to work alongside Gemini/Antigravity, wants to split work between two agents, or wants another agent to implement or review code — even if they never say "skill". Also use it when the project already has a .handoff/ folder or a CLAUDE.md with an agy-delegate section. |
| **[`disk-cleanup`](./disk-cleanup/SKILL.md)** | `/disk-cleanup` | > |
| **[`harness-check`](./harness-check/SKILL.md)** | `/harness-check` | Audit Claude Code configuration (user and current project), report errors and overlaps, and propose fixes |
| **[`issue-resolve`](./issue-resolve/SKILL.md)** | `/issue-resolve`, `/resolve-issue` | Resolve a GitHub issue end-to-end: fetch issue details, reproduce, implement fix, test, submit PR, and iterate on review feedback. |
| **[`pr-review`](./pr-review/SKILL.md)** | `/pr-review`, `/pull-request-review` | Review or test a GitHub pull request. Inspects diffs, analyzes code quality, security, and test coverage, and always posts the review on the PR as comments the author can act on. |
| **[`proj`](./proj/SKILL.md)** | `/proj` | Project workflow for a solo developer working with an AI agent, for any project type and stack — kickoff, spec (the user decides), DESIGN.md, issue creation, building an issue → PR, verification, release, status and maintenance. Use when the user wants to start or adopt a project, describe or discuss a feature, choose a UI style, create issues or plan, work on an issue, verify or release, or asks about status or the next step — even without typing a command, especially when the project's CLAUDE.md points to proj. Arguments: the first word is the mode (kickoff, spec, design, issue, plan, build, ship, status, report, triage, deps); empty suggests the next step. |
| **[`run-python`](./run-python/SKILL.md)** | `/run-python` | Fix Python/pip environment errors by activating conda environment. Use when python or pip commands fail with environment/module errors. Automatically sources ~/.zshrc if condaon is not found, then activates conda ai environment. |
| **[`setup-project`](./setup-project/SKILL.md)** | `/setup-project` | Analyze the current project, then propose and install project-scoped plugins, skills, agents and MCP servers, plus extra suggestions found on the web (minimal first, then expanded by function) |
| **[`simple-project`](./simple-project/SKILL.md)** | `/simple-project` | Build a tiny research or study prototype as simply as possible — Python with uv by default, few flat files with clear names, no src/, no config files, no tests unless asked, no OOP/SOLID/architecture rules. Only to try a fast idea and see whether it works. Manual only. |
<!-- SKILLS_TABLE_END -->

> *Note: This table and badge are automatically updated by GitHub Actions whenever a new skill directory with a `SKILL.md` is added or modified.*

---

## Prerequisites

Ensure you have the following installed and authenticated:

- **[git](https://git-scm.com/)**: Version 2.20 or newer.
- **[GitHub CLI (`gh`)](https://cli.github.com/)**: Logged in to your GitHub account:
  ```bash
  gh auth login
  ```

---

## Installation & Deployment

There are three ways to install. **Pick one** — installing more than one gives you duplicate skills (e.g. `/proj` and `/kessie-skills:proj`).

### Option A — Claude Code plugin (recommended for Claude Code)

This repository is also a Claude Code marketplace (`kessie`) containing one plugin (`kessie-skills`) with every skill in the repo:

```bash
/plugin install kessie-skills --marketplace antialberteinstein/kessie-skills
```

Or from a local clone:

```bash
claude plugin marketplace add /path/to/kessie-skills
claude plugin install kessie-skills@kessie
claude plugin list                    # kessie-skills@kessie · ✔ enabled
```

Skills are namespaced: `/kessie-skills:proj`, `/kessie-skills:issue-resolve`, `/kessie-skills:pr-review`. Edits take effect next session or after `/reload-plugins`. Remove with `claude plugin marketplace remove kessie`.

### Option C — Antigravity plugin (`agy`, IDE, app)

Antigravity installs plugins straight from git. Its native manifest [`plugin.json`](./plugin.json) lists the skill folders in the repo root (Antigravity only reads `skills/` by itself). Current `agy` prefers it to `.claude-plugin/plugin.json`, whose `"skills": "./"` would load every skill; [`skills.json`](./skills.json) does the same job for older builds. A new skill for Antigravity goes in both; `tests/scripts-test.sh` checks they agree:

```bash
agy plugin install https://github.com/antialberteinstein/kessie-skills
agy plugin list                       # kessie-skills · 6 skills
```

The plugin goes to `~/.gemini/config/plugins/kessie-skills/` and is shared by the `agy` CLI, the Antigravity IDE and the app. Re-run the install command to update. Pick this or `install.sh gemini`, not both.

Skills are not namespaced (`/proj`, `/issue-resolve`). `harness-check`, `setup-project` and `add-preset` edit Claude Code's config, and `agy-delegate` is for Claude to call agy, so `plugin.json` and `skills.json` leave them out. `proj` reads [`proj/references/antigravity.md`](./proj/references/antigravity.md) to map Claude Code terms (`${CLAUDE_SKILL_DIR}`, Plan mode, `CLAUDE.md`) to Antigravity, and adds a one-line `GEMINI.md` (`@[CLAUDE.md](CLAUDE.md)`) so agy loads the project's CLAUDE.md.

### Option B — `install.sh` (Claude Code, Codex, Gemini CLI / Antigravity)

Deploy skills to your local harnesses with [install.sh](./install.sh). Skills are not namespaced (`/proj`, `/issue-resolve`, `/pr-review`).

### 1. Install to All Detected Harnesses (Default)
Copies skills to Claude Code (`~/.claude/skills`), Codex (`~/.codex/skills`), and Gemini (`~/.gemini/config/skills` & `~/.gemini/skills`):

```bash
./install.sh
```

### 2. Symlink Mode (Recommended for Development)
Creates symlinks directly to this repository so edits take effect immediately across all harnesses without re-running install:

```bash
./install.sh --symlink all
```

### 3. Selective Installation
Target specific harnesses:

```bash
# Install only to Claude Code
./install.sh claude

# Install only to Gemini CLI / Antigravity
./install.sh gemini

# Install only to Codex CLI
./install.sh codex
```

### 4. Local Project Installation
Deploy skills into a single repository instead of global user configs:

```bash
./install.sh --local /path/to/your/project
```

---

## Uninstallation

To cleanly remove installed skills from all harnesses, run [uninstall.sh](./uninstall.sh):

```bash
./uninstall.sh
```

---

## Usage

### Using `issue-resolve`

Invoke in your chat or slash command line:

```
/issue-resolve 142
```
or
```
/resolve-issue https://github.com/owner/repo/issues/142
```

**Lifecycle executed:**
1. Fetches issue details and comments via `gh issue view`.
2. Creates a clean branch: `fix/<issue>-<slug>`.
3. Implements minimal changes and adds regression tests.
4. Pushes and opens a linked PR via `gh pr create`.
5. Iterates on incoming PR review comments upon request.

---

### Using `pr-review`

Invoke with the pull request number or URL:

```
/pr-review 89
```

**Supported Modes:**
- **Code Review (Default)**: Inspects diff via `gh pr diff` and evaluates correctness, security, performance, quality, and test coverage.
- **Local Testing**: Checks out PR branch locally (`gh pr checkout`) and executes tests (`npm test`, `pytest`, etc.) upon explicit user request.

Either way, the review is always posted on the PR (a review body plus inline comments on the affected lines), so the PR author can see and act on it.

---

### Using `proj`

A project workflow for a solo developer working with an AI agent — one skill, many modes. The agent invokes it on its own (via the Skill tool) when your request matches a mode, so you don't have to type the command; you can still type it explicitly. Moving to the next phase always asks you first. `kickoff` writes this rule into the project's CLAUDE.md, along with a "Companion skills" table that tells the agent when to invoke each companion skill.

```
/kessie-skills:proj                       → suggest the single next step
/kessie-skills:proj kickoff <idea>        /kessie-skills:proj kickoff adopt <repo>
/kessie-skills:proj spec <description>    /kessie-skills:proj spec discuss <topic> | spec inbox | spec view
/kessie-skills:proj design [list | <template> | custom | apply]
/kessie-skills:proj issue <description>   /kessie-skills:proj plan [milestone]
/kessie-skills:proj build <#issue>
/kessie-skills:proj ship verify | security | release X.Y.Z
/kessie-skills:proj status | report | triage | deps
```

(Use `/proj …` instead if you installed with `install.sh`.)

| Mode | What it does |
| :--- | :--- |
| *(empty)* | Reads project state and proposes **one** next step |
| `kickoff` | Idea brief → spec + AC → ADR → DESIGN.md → scaffold + CI → backlog |
| `spec` | You describe or discuss; the agent proposes, you decide. Nothing is written to the spec without your approval |
| `design` | DESIGN.md from [VoltAgent/awesome-design-md](https://github.com/VoltAgent/awesome-design-md) (pinned by commit) or custom; `apply` maps tokens to your stack's theme and checks WCAG contrast |
| `issue` · `plan` | Create one issue · split the spec into issues and milestones |
| `build` | Issue → tests → code → quality gates → PR |
| `ship` | Verification, security review, release |
| `status` · `report` · `triage` · `deps` | Status, report, issue triage, dependency upkeep |

Every outward-facing action (push, PR, merge, tag, release, issue creation) asks you first. Full workflow: **[docs/WORKFLOW.md](./docs/WORKFLOW.md)** · Companion skills: **[docs/RECOMMENDED-SKILLS.md](./docs/RECOMMENDED-SKILLS.md)**.

> `proj` uses Claude Code–specific frontmatter (`argument-hint`, `allowed-tools` with `${CLAUDE_SKILL_DIR}`). Under Codex, `agents/openai.yaml` sets `allow_implicit_invocation: true` so the agent can invoke it too.

---

### Using `setup-project`, `add-preset`, `harness-check`

Manual-only (`disable-model-invocation: true`) helpers for the Claude Code harness.

| Command | What it does |
| :--- | :--- |
| `/kessie-skills:setup-project [status \| add <preset> \| remove <preset> \| update]` | Scans the current project, proposes LSP plugins and ECC skills/agents from [`setup-project/catalog.md`](./setup-project/catalog.md), and installs them into `./.claude/` only after you confirm |
| `/kessie-skills:add-preset <description>` | Looks up real ECC / official-marketplace components and adds a preset to the catalog in your clone of this repo (`KESSIE_REPO`) |
| `/kessie-skills:harness-check [offline \| fix]` | Read-only audit of user + project config: invalid JSON, enabled-but-missing plugins, missing LSP binaries, overlapping skills, secrets in `env`, broken `statusLine` |

`setup-project/scripts/ecc-project.sh` clones [affaan-m/ECC](https://github.com/affaan-m/ECC) into a temp dir (pin with `ECC_REF`) and needs `git` and `jq`. Both scripts run on macOS's stock bash 3.2.

---

### Using `agy-delegate`

Lets Claude orchestrate the [Antigravity CLI](https://antigravity.google) (`agy`) as an implementer sub-agent. The agent invokes it on its own whenever you mention agy/Antigravity, ask to split work between two agents, or the project already has a `.handoff/` folder.

- **Claude** plans the work, writes the acceptance tests and benchmark baselines *before* delegating, locks the tests by `git hash-object`, verifies the result, and decides whether to keep or revert it.
- **agy** implements one well-scoped task per `agy -p` call and writes a report.
- State lives in `.handoff/` (`PLAN.md`, `acceptance/`, `baselines/`, `prompts/`, `reports/`, `reviews/`), so either agent can resume from a fresh session.

Requires `agy` installed and signed in. The skill detects a missing install or sign-in from its first real call instead of checking beforehand.

---

### Using `simple-project`

Manual only (`disable-model-invocation: true`): type `/kessie-skills:simple-project <idea>` (or `/simple-project` with `install.sh`) for a tiny research or study prototype.

- Python with `uv` by default (unless you ask for another language). Few flat files with clear names, no `src/`, no config files, no tests unless you ask, no OOP/SOLID/architecture rules. It overrides stricter global CLAUDE.md rules for that project only.
- Adds one `simple-project:` line to the project's `CLAUDE.md` so later sessions keep the mode.
- When the project grows (more than ~5 files, a file over ~300 lines, requests for tests/config/deployment), the agent asks whether to give up the rule. `/simple-project off` removes the line.

---

### Personal skills: `disk-cleanup`, `run-python`

> **These are my personal skills (antialberteinstein)**, written for my own machine and environment. They live in this repo so they stay in sync, not because they are meant for general use. If you install this plugin, read them carefully before using them, or skip them.

| Command | Notes |
| :--- | :--- |
| `/disk-cleanup` | Personal skill. Safe macOS disk cleanup that always asks before deleting. Written for macOS and the `/Volumes/*` drives on my machine. |
| `/run-python` | Personal skill. When `python`/`pip` hit environment errors, activates the conda env `ai` through the `condaon` shell function (loaded from `~/.zshrc`). Works only if you have that exact function, file and env. |

---

## Automated Skills Sync

This repository includes a GitHub Action workflow ([`.github/workflows/sync-skills-readme.yml`](./.github/workflows/sync-skills-readme.yml)) that runs on every push or PR touching `*/SKILL.md`:
1. Scans for any new or updated skill folders containing `SKILL.md`.
2. Parses frontmatter (`name`, `description`) and triggers (`/slash-command`).
3. Automatically regenerates the [Skills Included](#skills-included) table and updates the skill count badge in `README.md`.
4. Commits and pushes the documentation update back to `main`.

You can also run the generator locally at any time:
```bash
python3 scripts/update-readme.py
```

---

## Repository Structure

```
kessie-skills/
├── .claude-plugin/
│   ├── marketplace.json            # Claude Code marketplace "kessie"
│   └── plugin.json                 # Plugin "kessie-skills" (all skills in this repo)
├── .github/
│   └── workflows/
│       └── sync-skills-readme.yml  # GitHub Action for auto-updating README table
├── docs/
│   ├── WORKFLOW.md                 # proj operating workflow
│   └── RECOMMENDED-SKILLS.md       # Companion skills to use with proj
├── scripts/
│   └── update-readme.py            # Dynamic skills scanner & README generator
├── tests/
│   └── scripts-test.sh             # Offline tests for harness-check.sh and ecc-project.sh
├── .gitignore                      # Standard ignore rules
├── CONTRIBUTING.md                 # Skill authoring guidelines
├── LICENSE                         # MIT License
├── README.md                       # Project documentation
├── install.sh                      # Multi-harness deployment script
├── plugin.json                     # Antigravity manifest: the skills agy loads
├── skills.json                     # Same list for older Antigravity builds
├── uninstall.sh                    # Clean uninstallation script
├── add-preset/
│   └── SKILL.md                    # Add a preset to setup-project's catalog
├── agy-delegate/
│   └── SKILL.md                    # Orchestrate agy (Antigravity CLI) as implementer
├── disk-cleanup/                   # (personal) macOS disk cleanup
│   └── SKILL.md
├── harness-check/
│   ├── SKILL.md                    # Harness audit report + guided fixes
│   └── scripts/harness-check.sh    # Read-only checker (OK/WARN/FAIL)
├── issue-resolve/
│   └── SKILL.md                    # Issue resolution workflow
├── pr-review/
│   └── SKILL.md                    # PR review and testing workflow
├── simple-project/
│   ├── SKILL.md                    # Tiny research prototypes: no tests, config or structure rules
│   └── agents/openai.yaml          # Codex metadata (manual only)
├── run-python/                     # (personal) Activate conda env on python/pip errors
│   ├── SKILL.md
│   └── scripts/activate-conda.sh
└── proj/
    ├── SKILL.md                    # Mode router + shared principles
    ├── agents/openai.yaml          # Codex metadata
    ├── references/modes/*.md       # kickoff, spec, design, build, ship, lead
    ├── references/*.md             # Role guides, templates, project types
    ├── scripts/                    # scaffold, snapshot, check-release, design-md, contrast
    └── templates/                  # Repo scaffold files
└── setup-project/
    ├── SKILL.md                    # Propose + install project-scoped plugins/skills/agents
    ├── catalog.md                  # The only things setup-project may suggest
    └── scripts/ecc-project.sh      # Add/remove ECC skills & agents in ./.claude
```

---

## Contributing

Review [CONTRIBUTING.md](./CONTRIBUTING.md) for skill format requirements, YAML frontmatter standards, and validation checklists.

---

## License

This project is licensed under the [MIT License](./LICENSE).
