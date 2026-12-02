---
name: harness-check
description: Audit Claude Code configuration (user and current project), report errors and overlaps, and propose fixes
disable-model-invocation: true
---

# /harness-check

Audit the harness configuration and report. **Read-only** by default: change nothing
until the user agrees to each item.

Extra request (may be empty): $ARGUMENTS. Examples: `offline`, `fix`.

## 1. Run the script
```bash
bash "${CLAUDE_SKILL_DIR}/scripts/harness-check.sh"            # calls the network
bash "${CLAUDE_SKILL_DIR}/scripts/harness-check.sh" --offline  # if the user asks for offline
```
Run it from the current directory so the script checks the project too. The script's output
is the only source of truth; don't infer extra problems the script didn't report.

## 2. Report
- Group by level: **FAIL** first, then **WARN**. Drop the OK lines; just give the total.
- For each item: what the problem is, why it matters (one sentence), a concrete fix (command or JSON snippet).
- For `secret` findings: never read or print the value. Only name the variable and advise
  moving it to a shell environment variable or a password manager.
- If there is no FAIL or WARN: say in one sentence that the config is fine, with the context figures.

## 3. Fix (only when the user agrees)
Ask the user which items they want fixed. For each agreed item:
- Edit JSON with `jq`, keeping other keys intact; back up the file first: `cp f f.bak-$(date +%s)`.
- Never delete files. Move anything to be dropped into `~/claude-leftovers/` and report what was moved.
- Uninstall plugins with `claude plugin uninstall`; never delete the cache by hand.
- Don't edit `CLAUDE.md` beyond the exact lines related to the problem.

When done, re-run the script and report the new result.
