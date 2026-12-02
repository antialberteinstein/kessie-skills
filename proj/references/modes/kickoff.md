# kickoff — From idea to a code-ready repo

Arguments (after the mode name):
- Empty → ask the user whether they want to start a new project, adopt an existing project, or add a module.
- `adopt <repo>` → section "Adopting a project in progress".
- `module <name>` → run only phase 1 (specification) for the new module. This is really `/kessie-skills:proj spec`'s job; suggest the user use that command.
- Anything else → treat it as the idea description and start from phase 0.

Principles: **spec before code · decisions are recorded · every change goes through issue → PR → CI · "done" needs evidence.** After kickoff, the agent invokes on its own (when a request matches) `/kessie-skills:proj spec` (describing, discussing the spec), `/kessie-skills:proj design` (UI), `/kessie-skills:proj build`, `/kessie-skills:proj ship`, `/kessie-skills:proj status`.



## Step 0: identify the project type (required)

Read `references/project-types.md`. Place the project in one or more types: app with user data · multi-user web/SaaS · API/service · library/SDK · CLI · static site · data/automation · extension/bot/integration. The project type decides: which phases are done in full or shortened, the required AC groups, the test layers, and the release channel. Record the project type in the idea brief and CLAUDE.md.

## Phases and gates

| # | Phase | Read | Output | Gate |
|---|---|---|---|---|
| 0 | Idea | `references/requirements.md` §1, `references/idea-brief-template.md`. Work the way spec §2 does: the user is the one who decides | 1-page idea brief, with project type | The user approves the v1 scope and what is out of scope |
| 1 | Specification | `references/requirements.md`, `references/module-breakdown-template.md`, and the process in `references/modes/spec.md` | `docs/RequirementsOutline.md`, `docs/modules/*.md` with AC tables | The user approves; every capability has verifiable AC, including the AC groups required for the project type |
| 2 | Architecture | `references/architecture.md`, `references/stack-options.md` | ADRs for the decisions that apply to the project type; ADRs for rejected options | The user accepts the ADRs |
| 2b | Design (only with a UI) | `references/modes/design.md` §1–3 (script `<skill-dir>/scripts/design-md.sh`) | `DESIGN.md` (chosen template or custom) + design ADR | The user chooses or approves DESIGN.md |
| 3 | Repo foundation | `references/repo-setup.md`, `references/agent-setup.md` | Git, scaffold, CLAUDE.md (with the 4 required rules below), `prompts/LOG.md` with the kickoff entry, CI green on the empty skeleton, `main` protected | First commit pushed, CI green |
| 4 | Planning | `references/agent-setup.md` §2, `references/task-prompt-template.txt` | `prompts/NN-*.txt` (if building over several phases), milestone 0.1.0, issues (ask the user; if they agree, invoke `/kessie-skills:proj plan` yourself) | The backlog lives in the issue tracker |

Don't skip gates. Small projects (CLI, library, static site) are shortened per `project-types.md`, but the minimum before writing code is still: idea brief + stack ADR + CLAUDE.md + CI.

```bash
<skill-dir>/scripts/scaffold.sh <repo> --name "Project name"           # dry run
<skill-dir>/scripts/scaffold.sh <repo> --name "Project name" --apply   # write, never overwrite existing files
```

The CLAUDE.md the scaffold creates comes with a "Working with the AI agent" section that maps request types to `/kessie-skills:proj` modes. The agent **invokes** the skill **itself** per that table; the user doesn't need to type commands.

**Required rules in CLAUDE.md** (keep them when filling the TODOs, never drop them; if the repo already has a CLAUDE.md, add them to it):
1. Save the prompts that build the project to `prompts/LOG.md` ("Working with the AI agent" section). As soon as the scaffold is done, write the first entry in `prompts/LOG.md`: the kickoff request and the decisions from phases 0–2.
2. No AI attribution: no `Co-Authored-By` in commits; no "Generated with Claude Code" in issues, PR descriptions or PR comments ("Git and PRs" section). This applies from the very first kickoff commit.
3. A "Companion skills" section: a table of companion skills for proj (currently `karpathy-guidelines`) with install commands, and the rule "if a skill isn't installed, the agent suggests the install command and doesn't install it itself". During kickoff itself, if a skill in the table is not in the list of available skills, suggest the install command to the user. Once there is an ADR choosing the stack, if the stack has an official skill (appendix of `docs/RECOMMENDED-SKILLS.md` in the [kessie-skills](https://github.com/antialberteinstein/kessie-skills/blob/main/docs/RECOMMENDED-SKILLS.md) repo), ask the user whether to add it to the table.
4. **The agent invokes skills itself:** the "Working with the AI agent" section states that the agent invokes `proj` itself (Skill tool) in the mode that matches the request; the "Companion skills" section has a "When to invoke" column for each skill and the rule "the agent invokes a skill itself when the situation matches, without waiting for the user to type a command". Whenever a skill is added to the table (including the stack skill above), fill its "When to invoke" column with a concrete situation. If an existing CLAUDE.md says "the agent doesn't invoke skills itself" or "the user types the commands", replace that with this rule. From this point on in kickoff, the agent invokes companion skills itself when they match.

## Adopting a project in progress

1. Run `<skill-dir>/scripts/project-snapshot.sh <repo>` to learn the real state.
2. Identify the project type (step 0), then check against the table above: are ADRs, CLAUDE.md or CI missing, or is the backlog scattered?
3. **Add, don't rewrite:** reconstruct ADRs from history (marked "recorded retroactively"), create CLAUDE.md from the actual code (with the 4 required rules above; if CLAUDE.md already exists, only add those 4 rules), create `prompts/LOG.md` if missing, gather the backlog into the tracker. Present the list of gaps in priority order for the user to choose from.

## 10 lessons (apply from day one)

1. Commit from day one, one PR per phase. A single "Initial commit" spanning several phases loses the decision history.
2. Track work in only one place (the issue tracker). A TODO or STATUS file running in parallel drifts quickly.
3. Record rejected options too (ADR "Rejected"), or the agent will propose them again.
4. Intentional behavior that looks like a bug (a fallback, a timeout only for one scope) must be written in CLAUDE.md, or the agent will "fix" it.
5. A simulated environment (web preview, emulator, mock, isolated DB, build) ≠ the real environment. Always state what is unverified.
6. Choose one way to apply changes to the real environment (migrations, deploy, publish) from the start; mixing two ways loses history.
7. Decide early whether there will be a demo mode or sample data.
8. Another project's global agent config may conflict. The project's CLAUDE.md must state that it takes precedence.
9. Configure Dependabot `ignore` for framework-pinned packages as soon as the repo is created.
10. When fixing an infrastructure bug, limit the fix to exactly the scope that broke; don't apply it globally.

## Always ask the user before

Choosing or changing the stack and architecture; creating a GitHub repo or changing its visibility; pushing, opening a PR, merging, tagging, publishing; running commands against a real environment; creating or closing issues, milestones, labels; deleting files or branches; adding paid services.

Use alongside (the agent invokes them itself): `karpathy-guidelines`; Plan mode for large work.
