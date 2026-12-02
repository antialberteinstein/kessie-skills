# spec — The spec belongs to the user

Arguments (after the mode name):
- Descriptive text → §1 "Free description".
- `discuss <topic>` → §2. `inbox` → §3. `view [module]` → §4.
- Empty → if there is no `docs/RequirementsOutline.md` yet, start with the idea brief (`references/requirements.md` §1); otherwise ask the user whether they want to describe, discuss, or process the inbox.

**The agent's role:** ask, propose, rewrite for clarity, point out contradictions, gaps and consequences. **Never decide on its own.** Every change to a spec file is presented as a proposal (a diff or a before/after passage); write to the file only after the user agrees, and record each decision in "Decision history".

## Where the spec lives

| Place | Who writes it | Content |
|---|---|---|
| `docs/spec-inbox.md` | The user, any time, no structure needed | Ideas, changes they want, things they aren't happy with |
| `/kessie-skills:proj spec <description>` | The user, in chat | Like the inbox, but handled right away |
| `docs/RequirementsOutline.md` | Agent proposes, user approves | Decided behavior (source of truth), with "Decision history" at the end of the file |
| `docs/modules/<Module>.md` | Agent proposes, user approves | Flows, rules, data, AC table; the top of the file says `Status: Draft \| Approved YYYY-MM-DD` |
| `DESIGN.md` | Through `/kessie-skills:proj design` | What the UI looks like |
| `docs/decisions/` | Through kickoff › architecture | Technical decisions (ADRs) |

File skeletons: `references/requirements.md`, `references/idea-brief-template.md`, `references/module-breakdown-template.md`. If a file doesn't exist yet, create it from the kickoff skill's templates (`<skill-dir>/templates/docs/`).

## 1. Free description

1. Read the existing spec (if any) to avoid duplicates or contradictions.
2. Split the user's description into: **new behavior · behavior change · business rule · data · out of scope · open question**.
3. Map each point to the matching section of RequirementsOutline or the module. If a new point is big enough, propose a new module.
4. Present the proposal: an easy-to-read summary first, then the diff, with the expected AC (`| AC-NN | Scenario | Result |`).
5. Ask at most the 3 most important questions first (questions affecting data or architecture go first); write the rest under "Open questions".
6. When the user approves, write to the file and add a "Decision history" line.

## 2. Discussion

- Ask **one question at a time**. Each question comes with 2–3 options, **one recommendation** and the consequences of each option (data, UX, cost, complexity).
- After every 3–5 questions, summarize what has been agreed.
- When the user says "decided" (or equivalent): present the final record, then write it to the spec as in §1 step 6.
- If the topic touches architecture (auth, backend, authorization), note "needs an ADR" and suggest the user run `/kessie-skills:proj kickoff` or update the ADR.

## 3. Inbox

Read the "Open" section of `docs/spec-inbox.md`. Classify each line:

| Type | Proposal |
|---|---|
| Spec change | As in §1 |
| Bug | Draft a `[Bug]` issue (the user approves) |
| Idea for later | Add to "Current limitations / Roadmap" in RequirementsOutline |
| Needs more discussion | Open §2 with that topic |

After the user approves: move the line to "Handled" with the date and a link (spec section, issue). Never delete the user's words.

## 4. View

Summarize the current spec (or one module's): capabilities, number of AC, approval status, open questions. If there is code, point out where code and spec diverge (read the code, don't change it).

## After the spec changes

- New or changed AC → suggest `/kessie-skills:proj plan` to split them into issues.
- Touches the UI → suggest `/kessie-skills:proj design` if DESIGN.md needs a new component.
- If an approved spec changes: record the impact on existing data and existing AC in "Decision history".
