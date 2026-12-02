---
name: setup-project
description: Analyze the current project, then propose and install project-scoped plugins, skills, agents and MCP servers, plus extra suggestions found on the web (minimal first, then expanded by function)
disable-model-invocation: true
---

# /setup-project

Set up Claude Code for the project in the current directory: pick suitable plugins, skills, agents and
MCP servers from the catalog, ask for confirmation, then install them into `./.claude/` and `./.mcp.json`.

Beyond the catalog, the skill also searches the web to suggest more plugins, skills and MCP servers that fit the project
(step 4b): a minimal list first, then an expanded list by function.

The user's extra request (may be empty): $ARGUMENTS
Examples: `status`, `add ml`, `remove react`, `update`, `no suggestions` (skip the web search step).

Paths for this skill:
- catalog: `${CLAUDE_SKILL_DIR}/catalog.md`
- ECC script: `${CLAUDE_SKILL_DIR}/scripts/ecc-project.sh`

## Allowed scope
- Write only inside the project's `./.claude/` and `./.mcp.json`. Don't edit `~/.claude/`,
  `~/.claude.json`, the project's root `CLAUDE.md` or any other file.
- Never write hardcoded tokens or keys into `.mcp.json`.
- Install only what is in the catalog, or out-of-catalog items the user picked by name
  in step 4b. Adding a new marketplace for a picked item is allowed (`claude plugin
  marketplace add` registers the marketplace on the machine).
- Never run `sudo`. If a system tool is missing, report the install command for the user to run.

## Process

### 1. Read the catalog
Read the whole catalog before doing anything else.

### 2. Survey the project
Look for the signals the catalog lists by reading files, not guessing:
`package.json`, `tsconfig.json`, `pyproject.toml`, `requirements*.txt`, `setup.py`,
`CMakeLists.txt`, `Cargo.toml`, `go.mod`, `Dockerfile`, `compose*.yml`, the
`tests/`, `migrations/`, `prisma/` directories. For dependencies, read the declaring file; only grep
imports when there is no declaring file. Skip `node_modules/`, `.venv/`, `build/`, `dist/`.

### 3. Read the current state
- `./.claude/settings.json` (the `enabledPlugins` block)
- `bash <ECC script> status`
- `claude plugin list` to see which plugins are installed
- `ls ~/.claude/skills ~/.claude/agents` to see what already exists at user scope
- `./.mcp.json` (the `mcpServers` block) and `claude mcp list` to see which MCP servers already exist

### 4. Propose and wait for confirmation
Present **one table**, one change per row:

| Change | Component | Signal found |
|---|---|---|
| + plugin | `pyright-lsp` | `pyproject.toml` |
| + ECC | `pytorch-patterns`, `mle-reviewer` | `torch` in `pyproject.toml` |
| + MCP | `hf` | `transformers` in `pyproject.toml` |
| − ECC | `react-reviewer` | `react` no longer in `package.json` |

After the table, list:
- components **skipped because they already exist at user scope**,
- **missing system tools** with install commands,
- the exact commands that will run.

If the catalog yields no changes, say so in one sentence and still move on to step 4b.

### 4b. Suggestions beyond the catalog (web search)
Run right after the step 4 table, in the same reply. This also applies when invoked with a
preset argument (e.g. `add ml`): then suggest only within that preset. Skip it if the arguments include
`no suggestions`, or the request is only `status` or `remove …`. If there is no web search tool,
say so in one sentence and skip it.

1. **Identify needs** from the step 2 survey: languages, frameworks, external services
   (databases, cloud, APIs), kinds of repeated work (UI testing, training tracking, deploys,
   data processing). Drop needs already covered by the catalog, what's installed, or Superpowers.
2. **Search the web** for each need, e.g. `<framework> Claude Code plugin`,
   `<service> official MCP server`, `<stack> Claude Code skill`. Prefer, in order:
   the `claude-plugins-official` marketplace; repos published by the service vendor itself;
   official docs; well-maintained community repos.
3. **Verify by opening the source page** (repo, README, docs), not by relying on the
   search result snippet. Keep only items that:
   - have commits within the last 6 months and a license;
   - have a clear install method, quoted verbatim from the README or docs you opened;
   - aren't an unofficial mirror or fork;
   - don't duplicate what's installed, Superpowers, the catalog, or the "Never propose" section.
   For services with a good CLI (e.g. `gh`, `kaggle`), suggest the CLI instead of an MCP server.
4. **Present two parts**, right below the step 4 table:

   **Minimal (recommended)**: at most 3 items, enough for most of the project's needs.

   | Type | Name | Why (signal in the project) | Source | Install command |
   |---|---|---|---|---|
   | MCP | `…` | `…` in `pyproject.toml` | [repo](…) | `claude mcp add --scope project …` |

   **Expanded by function**: one group per function, 1–2 options each, stating clearly how the two
   options differ so the user can choose.

   | Function | Options | How they differ | Source |
   |---|---|---|---|
   | UI testing | `…` / `…` | `…` is lighter; `…` records video | [repo](…) / [repo](…) |

   For each item, state clearly whether it runs commands on the machine (stdio MCP), needs a token, or sends
   data to an external service. Never invent names or commands: if no install command is found, write
   "see README". If nothing is worth suggesting, say so in one sentence.

Then **stop and wait for the user**: they agree to the catalog table (possibly dropping rows), and
pick by name which out-of-catalog items to install. If they pick none, install no out-of-catalog
items. Do only what was agreed.

### 5. Carry it out
Plugins, one command each:
```bash
claude plugin install <plugin>@claude-plugins-official --scope project
```
For a plugin that only needs re-enabling (installed but `enabledPlugins` set to `false`), edit
`./.claude/settings.json` with `jq`, keeping the other keys intact.

ECC, combined into one command:
```bash
bash <ECC script> -n add --skills a,b --agents c,d   # dry run first
bash <ECC script> add --skills a,b --agents c,d
bash <ECC script> remove --skills x --agents y       # when removing
```
For an `update` request: read `status`, then run `add` again with exactly that list.

MCP servers, one command each, exactly as written in the catalog (this command creates or updates
`./.mcp.json`):
```bash
claude mcp add --scope project <name> ...    # add
claude mcp remove --scope project <name>     # remove
```
If an MCP server is already in `./.mcp.json`, skip it; don't add it again.

Out-of-catalog items the user picked in step 4b, using exactly the command written in the table:
- Plugin: `claude plugin marketplace add <owner>/<repo>` if the marketplace isn't there yet, then
  `claude plugin install <plugin>@<marketplace> --scope project`.
- MCP: `claude mcp add --scope project …`. Pass tokens as `${VAR}`, never hardcoded.
- Single skill: copy exactly the skill directory from the source repo (temporary clone, copy, delete the clone) into
  `./.claude/skills/<name>/`, with a `SOURCE` file recording the repo URL, commit and license.

Once installed, ask the user whether they want to add these items to the catalog with
`/kessie-skills:add-preset` so they are proposed automatically next time.

If a command fails, stop, report the error verbatim, and don't try another approach.

### 6. Verify and report
- Print `enabledPlugins` from `./.claude/settings.json`, the `status` output, and the
  `mcpServers` list from `./.mcp.json`.
- Briefly report what was added and removed, separating catalog items from out-of-catalog items.
- Remind the user to run `/reload-plugins` or restart to load them. If there are new MCP servers,
  remind them that Claude Code will ask to approve project MCP servers on the next start.
- If the project uses git and `.claude/` or `.mcp.json` isn't in `.gitignore`, ask
  the user whether they want to commit this config or ignore it. Never edit `.gitignore` yourself.
