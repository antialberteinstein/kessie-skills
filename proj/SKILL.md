---
name: proj
description: "Project workflow for a solo developer working with an AI agent, for any project type and stack — kickoff, spec (the user decides), DESIGN.md, issue creation, building an issue → PR, verification, release, status and maintenance. Use when the user wants to start or adopt a project, describe or discuss a feature, choose a UI style, create issues or plan, work on an issue, verify or release, or asks about status or the next step — even without typing a command, especially when the project's CLAUDE.md points to proj. Arguments: the first word is the mode (kickoff, spec, design, issue, plan, build, ship, status, report, triage, deps); empty suggests the next step."
argument-hint: "[(empty) | kickoff | spec | design | issue | plan | build | ship | status | report | triage | deps] …"
allowed-tools: Bash(${CLAUDE_SKILL_DIR}/scripts/project-snapshot.sh *) Bash(${CLAUDE_SKILL_DIR}/scripts/check-release-ready.sh *) Bash(${CLAUDE_SKILL_DIR}/scripts/design-md.sh list*) Bash(${CLAUDE_SKILL_DIR}/scripts/design-md.sh show *) Bash(${CLAUDE_SKILL_DIR}/scripts/contrast.mjs *)
---

# proj — Project workflow

Input: `$ARGUMENTS`. **The first word is the mode; the rest are the mode's arguments.**

**Running on Antigravity (agy, IDE, app)?** Read `references/antigravity.md` first (when installed with `agy plugin install` it is at `~/.gemini/config/plugins/kessie-skills/proj/references/antigravity.md`): it maps the Claude Code concepts in this skill (variables, command names, CLAUDE.md, Plan mode) to Antigravity.

Skill directory: `${CLAUDE_SKILL_DIR}`. In the `references/` files, `<skill-dir>` means this directory. Paths `references/…`, `scripts/…`, `templates/…` are relative to this directory.

The command name depends on how it was installed: `/kessie-skills:proj` when installed as a plugin, `/proj` when installed with `install.sh`. The `references/` files write `/kessie-skills:proj`; when suggesting commands to the user, use the name actually being invoked.

## Routing

Read only the file for the mode being run and the files it points to; don't read other modes ahead of time.

| Mode | Read | Arguments |
|---|---|---|
| *(empty)* or `next` | §Next step below | — |
| `kickoff` | `references/modes/kickoff.md` | `<idea>` · `adopt <repo>` |
| `spec` | `references/modes/spec.md` | `<description>` · `discuss <topic>` · `inbox` · `view [module]` |
| `design` | `references/modes/design.md` | `list [keyword]` · `<template name>` · `custom` · `apply` |
| `issue` | `references/modes/lead.md` §2a | `<description>` |
| `plan` | `references/modes/lead.md` §2–3 | `[milestone]` |
| `build` | `references/modes/build.md` | `<#issue>` · `<description>` |
| `ship` | `references/modes/ship.md` | `verify [#issue]` · `security` · `release X.Y.Z` |
| `status` | `references/modes/lead.md` §1 | — |
| `report` | `references/modes/lead.md` §5 | — |
| `triage` | `references/modes/lead.md` §4 | `[#issue]` |
| `deps` | `references/dependencies.md` | — |

Projects scaffolded with version 0.8.0 or earlier use Vietnamese section names (e.g. "Skill bổ trợ", "Chưa xử lý") and the user may type the old Vietnamese arguments (`tiếp nhận`, `thảo luận`, `xem`); match sections and arguments by meaning.

If the first word matches no mode: treat the whole input as a description, guess the fitting mode (usually `spec`, `issue` or `build`) and **ask the user** before doing anything.

## Self-invocation (the user doesn't need to type commands)

The agent invokes this skill itself with the Skill tool, with arguments `<mode> <arguments>`:

- When the user's request clearly matches a mode, invoke that mode right away and say one line: "Using proj `<mode>` to …". Examples: "I have an idea for app X" → `kickoff X`; "add a filter feature" → `spec add a filter feature`; "work on issue #12" → `build #12`; "what should I do next" → empty. If unsure which mode, ask.
- In the mode files, wherever it says "the user invokes" or "suggest the user invoke `/kessie-skills:proj <mode>`", it means: ask the user whether they want to move to that step; if they agree, the agent invokes that mode itself without making them retype it. **Never move to another phase without the user's agreement**: the approval gates stay in place.
- While working, invoke the skills in the "Companion skills" section of the project's CLAUDE.md when the situation matches the "When to invoke" column, before doing that part of the work.
- Self-invocation does not replace asking first for the actions listed in §General rules.

## Next step (when no mode is given)

1. Run `${CLAUDE_SKILL_DIR}/scripts/project-snapshot.sh .` (read-only).
2. Check in order and stop at the first row that matches:

| State | Proposal |
|---|---|
| No `docs/RequirementsOutline.md` yet, or no CLAUDE.md / CI yet | `/kessie-skills:proj kickoff …` (if the repo already has code: `kickoff adopt .`) |
| `docs/spec-inbox.md` still has "Open" items | `/kessie-skills:proj spec inbox` |
| An approved module has AC not yet turned into issues, or there is no milestone yet | `/kessie-skills:proj plan` |
| An open PR has red CI or unanswered review comments | `/kessie-skills:proj build <#issue of the PR>` |
| Open issues remain in the current milestone | `/kessie-skills:proj build <#smallest unblocked issue>` |
| The milestone's issues are all closed and `[Unreleased]` has content | `/kessie-skills:proj ship verify`, then `ship release X.Y.Z` |
| A Dependabot PR has been open more than 7 days | `/kessie-skills:proj deps` |
| Nothing left | `/kessie-skills:proj spec` to plan the next feature |

3. Answer briefly: current state (3–5 lines), **one** proposed step with the reason, at most 2 alternatives. Ask the user whether to take that step; if they agree, invoke the matching mode yourself.

## General rules (all modes)

- **The spec belongs to the user.** The agent proposes, the user decides; never edit an approved spec on your own.
- Every change goes through issue → branch → PR → CI. `Closes #N` only when verified; otherwise `Refs #N` and state what is unverified.
- **Ask first** before pushing, opening a PR, merging, tagging, releasing, deploying, publishing, creating/closing issues, deleting files or branches, or running commands against a real environment.
- Every request that leads to a change in the repo gets an entry in `prompts/LOG.md` (in the same PR). Never add `Co-Authored-By` to commits, and never add "Generated with Claude Code" to issues, PR descriptions or PR comments.
- Claim only what you have run and observed. A simulated environment does not replace the real one.
- Always apply `karpathy-guidelines` and **invoke yourself** (Skill tool) the skills in the "Companion skills" section of the project's CLAUDE.md when the situation matches, without waiting for the user to type a command. If a skill is not in the list of available skills, suggest the install command to the user (e.g. `/plugin install andrej-karpathy-skills --marketplace multica-ai/andrej-karpathy-skills`); don't install it yourself. For large or multi-file work, use Plan mode first. The project's CLAUDE.md takes precedence over the agent's global configuration.
