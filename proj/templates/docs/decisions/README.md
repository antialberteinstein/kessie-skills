# Architecture decisions (ADRs)

Each important decision is a file `NNNN-short-title.md` (numbered in increasing order; don't edit the content once "Accepted" — to change it, write a new ADR with status "Supersedes NNNN").

| # | Title | Status | Date |
|---|---|---|---|
| 0001 | TODO: Choose the stack and backend model | Proposed | {{DATE}} |

## Template

```markdown
# NNNN. <Title>

- Status: Proposed | Accepted | Rejected | Superseded by NNNN
- Date: YYYY-MM-DD · Decision maker: <user>

## Context
<The problem, constraints (budget, solo developer, target platforms, sensitive data…).>

## Options
| Option | Pros | Cons | Cost/vendor lock-in |
|---|---|---|---|

## Decision
<What was chosen. One paragraph.>

## Consequences
- Gains: …  · Losses: …  · Follow-up work: …
- Review condition: <when to reopen this decision>
```

**Rejected** options are recorded too (status "Rejected") so the agent doesn't propose them again.
