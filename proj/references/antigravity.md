# Running proj on Antigravity (agy, IDE, app)

The skill's other files are written for Claude Code. On Antigravity, read them using this table:

| The file says | On Antigravity |
|---|---|
| `${CLAUDE_SKILL_DIR}`, `<skill-dir>` | The directory holding proj's `SKILL.md`: `~/.gemini/config/plugins/kessie-skills/proj` when installed with `agy plugin install`. agy doesn't substitute `${CLAUDE_SKILL_DIR}`, and when the user types `/proj`, agy inserts the SKILL.md content without its path |
| `$ARGUMENTS` | What the user typed after `/proj`, or their request if the skill was activated automatically |
| `/kessie-skills:proj <mode>` | `/proj <mode>` |
| Skill tool, "invoke the skill yourself" | Activate the skill by name from the list of available skills |
| Plan mode | `plan` mode: Shift+Tab in agy, or `agy --mode plan` |
| Subagent | `invoke_subagent` |
| Tracking work, todos | A task artifact (markdown checklist) |
| The project's `CLAUDE.md` | Still the source file, but agy **doesn't read** CLAUDE.md: see the section below |
| `~/.claude/CLAUDE.md`, `~/.claude/rules/*` | `~/.gemini/GEMINI.md`, `~/.gemini/config/` (plugins, skills, `hooks.json`, `mcp_config.json`) |
| The project's `.claude/` | The project's `.agents/` |
| `/plugin install <name> --marketplace <owner>/<repo>` | `agy plugin install https://github.com/<owner>/<repo>` |

## Running the skill's scripts

proj's scripts (`scripts/project-snapshot.sh`…) live under `~/.gemini`, which agy's terminal
sandbox can't read (`Operation not permitted`). Run them outside the sandbox; agy will ask for permission.
Read the skill's files (references, templates) with the file-reading tool, not with a shell command.

## The project's CLAUDE.md

agy reads `GEMINI.md` and `AGENTS.md`, not `CLAUDE.md`. Keep CLAUDE.md as the single source file (so the project still works with Claude Code) and make it visible to agy:

- When kickoff creates CLAUDE.md, or when checking a project that already has one: create `GEMINI.md` at the repo root with exactly one line, `@[CLAUDE.md](CLAUDE.md)`. agy inserts the full CLAUDE.md content into the project's rules.
- If the repo already has a `GEMINI.md`, append that line at the end; don't overwrite. Put GEMINI.md in the same PR as CLAUDE.md.
- Everywhere else that says "the project's CLAUDE.md" still means this CLAUDE.md.

## Skills not available on Antigravity

`setup-project`, `add-preset` and `harness-check` are for Claude Code only (they edit `~/.claude` and `./.claude/`), so kessie-skills doesn't load them into Antigravity. Wherever these skills are suggested, skip them, or tell the user they exist only on Claude Code.
