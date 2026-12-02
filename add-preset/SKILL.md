---
name: add-preset
description: Add or edit a preset in the /setup-project catalog, after looking up real components in ECC and the official marketplace
disable-model-invocation: true
---

# /add-preset

Add a new preset to the catalog that `/setup-project` uses, or edit an existing one.

Request: $ARGUMENTS
Examples: `quantum: project uses qiskit, cirq`, `edit ml: add the rag agent`.
If the request is empty or the project type is unclear, ask one question before doing anything.

## Scope
- Edit only `catalog.md` in **your clone of the kessie-skills repo**, not the installed copy
  in `~/.claude/plugins/` (that copy is overwritten on update).
- Never `git push` on your own. Don't install anything; installing is `/setup-project`'s job.

## 1. Find the kessie repo
Use the `KESSIE_REPO` environment variable; if empty, try the current directory, then `~/src/kessie-skills`.
A repo is valid when it has `.claude-plugin/marketplace.json` and the file
`setup-project/catalog.md` (skills live at the repo root; there is no `skills/` directory). If not found, ask for the path.
If the repo has uncommitted changes, report them and ask before continuing.

## 2. Read the current catalog
Read all of it to learn the format, the existing presets, and the "Never propose" section.
If the preset to add overlaps with an existing one, propose editing that one instead of adding a new one.

## 3. Look up real components
```bash
T=$(mktemp -d); git clone -q --depth 1 https://github.com/affaan-m/ECC "$T/ECC"
grep -H -m1 '^description:' "$T"/ECC/skills/*/SKILL.md "$T"/ECC/agents/*.md
```
Official plugins: read the `marketplace.json` of `claude-plugins-official` in
`~/.claude/plugins/marketplaces/`; if it isn't there, temporarily clone
`https://github.com/anthropics/claude-plugins-official`.

Pick the components that match the project type. Exclude everything in the "Never
propose" section. For each chosen agent, `grep` whether it mentions other skills/rules; if so,
add those skills to the preset or drop the agent. Delete the temporary directory when done: `rm -rf "$T"`.

## 4. Propose and wait for confirmation
Present the new preset **in exactly the catalog format**: preset name, the "Signal" line (specific
dependency names, files, directories), the list of skills/agents/plugins. Add one line explaining
each chosen component and the components considered but dropped.
Stop and wait for the user to agree or adjust.

## 5. Write and verify
- Insert the preset into the "ECC components" section (or the plugin table, the MCP table) of `catalog.md`.
- Check that every name just written exists in the ECC clone or the marketplace.
- Run `claude plugin validate "$KESSIE_REPO"`.
- Show `git diff` and ask the user whether to commit. If yes, commit with a message
  like `feat(catalog): add <preset name> preset`, with no attribution line.

## 6. Tell the user the remaining steps
```bash
git -C "$KESSIE_REPO" push
claude plugin marketplace update kessie
```
then `/reload-plugins` in Claude Code. After that, `/setup-project` will see the new preset.
