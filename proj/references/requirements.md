# From idea to a verifiable spec

## 3-tier document structure

| Tier | File | Role |
|---|---|---|
| 1 | `docs/RequirementsOutline.md` | Decided product behavior. **Wins when there is a conflict.** Skeleton in `templates/docs/` |
| 2 | `docs/modules/<Module>.md` | Per-module breakdown: screens, flows, rules, data, AC. Template: `references/module-breakdown-template.md` |
| 3 | `prompts/NN-*.txt` and issues | Work assignment per phase (`/kessie-skills:proj kickoff` › agent-setup) and per PR (`/kessie-skills:proj status`) |

## 1. Idea brief (phase 0)

Ask **one question at a time**, each with a default proposal so the user only has to nod or adjust:

1. Who uses it, in what situation, and how do they handle it today?
2. The three most important things the user must be able to do in v1?
3. Platforms: mobile, web or both? Is offline, multi-device, or multiple users sharing data needed?
4. Sensitive data (financial, health, location)? What security requirements follow?
5. What is out of scope for v1? (This is the most important question for stopping scope creep.)
6. Language of the UI and docs? Currency, time zone, date format?

The output follows `references/idea-brief-template.md`, at most 1 page, and the spec is written only after the user approves it.

## 2. Requirements Outline

- Each module is a section describing **observable behavior**, not the implementation.
- Have a "Navigation and UI" section early (tab or menu structure), because that decision affects every module.
- Have a "Data and permissions" section: who owns records, soft or hard delete, whether new accounts get sample data.
- The "Current limitations" section is the list of roadmap candidates.

## 3. Module breakdown and acceptance criteria

- Follows `references/module-breakdown-template.md` (8 sections: capabilities, screens, flows, fixed rules, data contract, upgrades and limits, AC, handover).
- **Fixed business rules** must be written as verifiable sentences. Examples: "money is a positive integer, at most X", "dates can't be in the future", "sort: date descending, same date by creation time descending; creation time is set by the server and doesn't change on edit".
- AC table: `| AC-NN | Scenario | Result |`. Keep numbering upward, never renumber. Every AC can be used as a test. Always include these groups **where applicable**, plus the required AC groups for the project type in `references/project-types.md`:
  - empty state, invalid or boundary input, cancelling an action loses no data;
  - reloading or reopening the app keeps data and order;
  - **other accounts are denied by the backend** for reads and writes;
  - native or device behavior (Back, keyboard, permissions) if there is input UI, marked "needs a device";
  - network or server errors cause no "false success" and no duplicate writes.

## 4. When requirements change

1. Edit RequirementsOutline first, then the module breakdown (add or edit AC; don't delete history if the old behavior is still worth referencing).
2. Old prompts stay as history. New behavior goes into a new prompt or issue.
3. State in the docs PR: which AC were added or changed, and the impact on existing data.

## Quality check

- [ ] No vague statements like "fast", "easy to use", "reasonable" without a measurable criterion.
- [ ] Every displayed string has a language rule (multilingual if applicable).
- [ ] Data changes (new tables, fields) are stated, or "no schema change" is written.
- [ ] Terminology is consistent across documents (make a glossary if there are 10 or more domain terms).
- [ ] The user has approved it. The spec is the user's decision; the agent never decides on its own.

Suitable external skills: `spec-driven-development`, `idea-refine` (addyosmani); `to-spec`, `grill-me` (mattpocock); `feature-forge` (Jeffallan, EARS + AC).
