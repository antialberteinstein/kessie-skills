# CLAUDE.md, task prompts, memory

## 1. CLAUDE.md / AGENTS.md

Ready-made skeleton: `templates/CLAUDE.md`. Principles:

- **Short** (about 120 lines at most). Record only what the agent **can't infer** from the code: decisions, reasons, pitfalls, commands, contested conventions.
- Section order: one sentence describing the project → **Architecture (decided, don't reopen)** with ADR links and rejected options → Layout → Commands → Conventions → Data and security → Fragile spots → Versions and releases → Git and PRs.
- "Fragile spots" is the most valuable section: intentional behavior that looks like a bug (a fallback, a timeout that applies only to one scope), limits of the dev environment (the emulator or web lacks feature X), files importing library internals that need rechecking on upgrade.
- Write concrete commands ("Migrations are append-only; never edit an applied file"), not generic advice ("write clean code").
- With several agents, keep **one** source file and have the others just point to it (`AGENTS.md`: "See CLAUDE.md").
- Create it in phase 3, before there is code. Update it whenever there is a new ADR, command or pitfall (in the same PR as that change).

CLAUDE.md checklist:

- [ ] Would a new agent reading only this file know: how to run the checks, what it must not do, which decisions must not be reopened?
- [ ] Contains no secrets, real project URLs or email addresses.
- [ ] Doesn't duplicate the README (just links to it).
- [ ] Every command in the file actually runs.
- [ ] Has the 4 required rules: save prompts to `prompts/LOG.md`; no AI attribution (`Co-Authored-By`, "Generated with Claude Code") in commits, issues, PR descriptions and comments; a "Companion skills" section with a skill table, install commands and the rule "if not installed, suggest; don't install yourself"; the agent invokes skills itself (`proj` by mode, each companion skill has a "When to invoke" column) without waiting for the user to type a command.

## 2. Phase-by-phase task prompts

Use these when building a large part (the foundation, a new module) over several agent sessions. Template: `references/task-prompt-template.txt`.

- Each `prompts/NN-slug.txt` file is one phase, with the sections: ROLE AND CONTEXT · GOAL · SCOPE · OUT OF SCOPE · OUTPUT · DONE CRITERIA.
- Prompt 01 is the foundation (auth, data model, navigation, CI). Each later prompt adds one module or one group of UX decisions.
- A prompt **points to the spec** (RequirementsOutline §, module breakdown AC-NN); it doesn't copy the whole spec.
- Done criteria must be observable, and always include the sentence: "don't claim anything is deployed or verified in the real environment without evidence".
- Condensing from a conversation: keep the product intent, drop the back-and-forth, fold approvals into the tasks. Bugs don't get their own prompt; a bug is an issue.
- Each prompt maps to one or a few issues and its own PR (**don't** pile several prompts into one commit).
- Update the table in `prompts/README.md`: file, purpose, issue or PR.

### Prompt log (`prompts/LOG.md`)

Unlike phase prompts (written ahead of time to assign work), the log records **every** real user request that built the project, including bug fixes and small changes.

- Write one entry per request that leads to a change in the repo, in any mode or when the user asks directly without a command: date · command/context · request (condensed, keeping intent and constraints) · decisions made · issue/PR.
- Write it in the same PR as the change. Append only, never edit old entries; if a later request changes its mind, write a new entry pointing back to the old one.
- Pure questions (no repo change) don't need an entry.
- Never record secrets, tokens, real-environment URLs, email addresses or personal data.

## 3. Agent memory

Save to memory (if the agent supports it) durable facts that aren't in the repo:

- the user's decisions with date and reason ("chose X, not Y because Z — don't propose again");
- working preferences ("don't push on your own", "no Co-Authored-By line in commits");
- external resources (dashboards, project IDs — no secrets).

Don't save what the repo already records (code structure, commit history). If memory contradicts the current code, recheck the code before using it.

## 4. Checking for agent config conflicts

- List the instruction sources in effect: `~/.claude/CLAUDE.md`, `~/.claude/rules/*`, global plugins or hooks, installed skills, the project's CLAUDE.md.
- Look for contradictions (language, module system, naming conventions, test runner, commit rules).
- Write in the project's CLAUDE.md: "If the global config contradicts this file, this file takes precedence", with the specific differences. Suggest the user scope down or disable global rules that don't fit.
- Avoid installing several workflow frameworks at once (see `docs/RECOMMENDED-SKILLS.md` in the [kessie-skills](https://github.com/antialberteinstein/kessie-skills/blob/main/docs/RECOMMENDED-SKILLS.md) repo).

External skills: `agents-md` (getsentry), `writing-for-agents` (mattpocock), `context-engineering` (addyosmani), `skill-creator` (Anthropic) for creating a project-specific skill once conventions have settled.
