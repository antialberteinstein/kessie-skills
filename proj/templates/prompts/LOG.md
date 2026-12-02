# Prompt log — {{PROJECT_NAME}}

Every user request that built this project, in chronological order. Each request that leads to a change in the repo has an entry, written in the same PR as that change. Only append new entries; never edit or delete old ones (if a later request changes an earlier one, write a new entry pointing back to the old one).

Rules:
- **Request:** condensed, keeping the product intent and the constraints the user stated; drop the back-and-forth.
- **Decisions:** what the user decided when the agent asked (the chosen option, what was rejected).
- Never record secrets, tokens, passwords, real-environment URLs, email addresses or personal data.
- Task prompts for a large phase still live in `prompts/NN-slug.txt`; the log entry just points to that file.

Entry template:

```markdown
## YYYY-MM-DD · <command or context, e.g. `/kessie-skills:proj build #12`>
- **Request:** <the user's intent, 1–3 sentences>
- **Decisions:** <what was decided; "—" if nothing>
- **Result:** <issue/PR, phase prompt file if any>
```

---

## {{DATE}} · `/kessie-skills:proj kickoff`
- **Request:** TODO the user's initial idea.
- **Decisions:** TODO v1 scope, out of scope, project type.
- **Result:** idea brief, repo scaffold.
