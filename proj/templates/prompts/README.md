# Task prompts — {{PROJECT_NAME}}

This directory stores the prompts that built the project:
- [`LOG.md`](LOG.md) — a log of **every** user request that led to a change in the repo (per the rules in CLAUDE.md).
- `NN-slug.txt` — task prompts for each large phase, described below.

Each `NN-slug.txt` file is one build phase that can be handed to a coding agent: ROLE AND CONTEXT · GOAL · SCOPE · OUT OF SCOPE · OUTPUT · DONE CRITERIA. Run them in order; each prompt builds on the previous result. `docs/RequirementsOutline.md` is the final spec and wins when there is a conflict.

| File | Purpose | Issue/PR |
|---|---|---|
| 01-foundation.txt | TODO: foundation (auth, data, navigation, CI) | |

## Editing rules
- Keep the product intent; drop the conversation; fold approvals into the prompt.
- Don't create a prompt just to fix a bug — a bug is an issue.
- No real project URLs, passwords, keys, tokens or account data.
- Each prompt ends with observable done criteria and the sentence "don't claim the real environment is verified without evidence".
