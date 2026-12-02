# Skills to use with the kessie-skills plugin

Figures taken from the GitHub API on **2026-11-03**. Skill names were checked against each repo's actual `SKILL.md`. Re-check before installing.

## Minimal set (recommended)

| Component | Role | Notes |
|---|---|---|
| The `kessie-skills` plugin (one command `/kessie-skills:proj`, many modes) | Personal workflow: kickoff · issue/PR work · verification and release · management and maintenance | The agent invokes it when a request matches a mode; only the skill description sits in context until it's used |
| [`karpathy-guidelines`](https://github.com/multica-ai/andrej-karpathy-skills) (229k★) | Behavioral principles: think before coding, simplicity first, surgical changes, define "done" | 1 skill, no hooks, stack-independent. **Always on** |
| Claude Code's built-in Plan mode (Shift+Tab twice) | Read-only planning, then wait for approval | Nothing to install |
| The official skill for the chosen stack (appendix) | Framework and service knowledge | Add only after there is an ADR choosing the stack |

`/kessie-skills:proj kickoff` writes the minimal set (currently `karpathy-guidelines`) into the "Companion skills" section of the project's CLAUDE.md, with the install command `/plugin install andrej-karpathy-skills --marketplace multica-ai/andrej-karpathy-skills`. Each skill in the table has a "When to invoke" column; the agent invokes a skill itself when the situation matches, without waiting for the user to type a command. At the start of each session, for any skill not installed, the agent suggests the install command and doesn't install it itself. The stack's official skill (appendix) is added to the table only after the ADR, when the user agrees.

The only self-activating skills are `proj`, karpathy and the stack's skill, so Claude rarely picks the wrong one. Don't enable it alongside ECC: both have self-activating workflow skills and they will compete.

## Optional (add only when something is genuinely missing)

| Repo | ★ | When to add | Take only |
|---|---:|---|---|
| [obra/superpowers](https://github.com/obra/superpowers) | 312k | You want stricter TDD and debugging discipline | `test-driven-development`, `systematic-debugging`, `verification-before-completion` |
| [mattpocock/skills](https://github.com/mattpocock/skills) | 311k | You often do large work over many sessions and need to split tickets | `grill-me`, `to-tickets`, `triage`, `wayfinder` |
| [getsentry/skills](https://github.com/getsentry/skills) | 1.1k | You want more thorough security review of PRs and GitHub Actions | `security-review`, `gha-security-review`, `agents-md` |
| [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official) | 46k | Multi-agent PR review | plugins `code-review`, `pr-review-toolkit` |
| [anthropics/skills](https://github.com/anthropics/skills) | 187k | Creating or fine-tuning your own skills | `skill-creator` |

Pick individual skills (`npx skills add <repo> --skill <name>`); don't install whole sets. Don't use several workflow frameworks at once.

## Not recommended

| | Reason |
|---|---|
| **everything-claude-code (ECC)** as the default | About 230 skills active along with global hooks and rules. It covers roughly half of `kessie-skills`' technical ground, but spread across many overlapping skills and commands (see the table below), leaning toward web and teams (Docker, Linear, BullMQ). The global rules `~/.claude/rules/node.md` and `everything-claude-code-guardrails.md` (CommonJS, camelCase) apply to every project. The GateGuard hook (`scripts/hooks/gateguard-fact-force.js`) blocks every new file write to demand an explanation. If you need part of it, disable the global plugin and copy just the skills you need |
| **`everything-claude-code:plan`** | A generic "restate the request → risks → phases → wait for confirmation" command. The built-in Plan mode already does exactly this. `/kessie-skills:proj build` already requires Plan mode for large work |
| **ponytail** ([DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail), 183k★) | Same goal as karpathy (preventing unnecessary code). Heavier: 6 skills, 6 commands; the cached copy (for Hermes Agent) also has a hook that runs before every model call. karpathy was chosen. On this machine ponytail is installed but not enabled |
| Aggregated lists (ComposioHQ, VoltAgent, alirezarezvani 380+ skills…) | Use them only for discovery; uneven quality, too broad to install |

### ECC compared with kessie-skills

| proj mode | Corresponding ECC skills | What ECC lacks |
|---|---|---|
| `/kessie-skills:proj kickoff` | `prp-prd`, `product-capability`, `blueprint`, `architecture-decision-records`, `codebase-onboarding` | Phase gates; the required AC set (cross-access, reload, network errors, native); "Rejected" ADRs; scaffold and templates; the 10 lessons |
| `/kessie-skills:proj build` | `prp-plan`, `prp-implement`, `prp-pr`, `feature-dev`, `tdd-workflow`, `git-workflow`, `database-migrations`, `e2e-testing` | The Closes/Refs rule; the 3-part PR; authorization tests for 3 platforms (SQL patterns that have been test-run) |
| `/kessie-skills:proj ship` | `verification-loop`, `security-review`, `deployment-patterns`, `github-ops` | The "which layer proves what" table; device checklist; pre-release check script; tag and 0.x pre-release rules |
| `/kessie-skills:proj status` | `github-ops`, `project-flow-ops` (GitHub + Linear) | Multi-stack snapshot script; the single-backlog rule; Dependabot triage for framework-pinned packages |

## Appendix: official skills by stack

| Stack | Repo | ★ | Skills |
|---|---|---:|---|
| Expo / React Native | [expo/skills](https://github.com/expo/skills) | 4.0k | `expo-upgrade`, `expo-dev-client`, `eas-workflows`, `eas-update`, `eas-app-stores` |
| React Native | [callstackincubator/agent-skills](https://github.com/callstackincubator/agent-skills) | 1.7k | `react-native-best-practices`, `upgrading-react-native` |
| React / Next.js | [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) | 33.5k | `vercel-react-best-practices`, `vercel-react-native-skills` |
| Supabase / Postgres | [supabase/agent-skills](https://github.com/supabase/agent-skills) | 3.0k | `supabase`, `supabase-postgres-best-practices` |
| Other stacks | [Jeffallan/claude-skills](https://github.com/Jeffallan/claude-skills) | 12.2k | `flutter-expert`, `nextjs-developer`, `fastapi-expert`, `swift-expert`… (community personas, not official) |

Sources: GitHub API (`repos`, `git/trees`, `contents/*/SKILL.md`, 2026-11-03); ECC 1.10.0, ponytail 4.8.4, karpathy-skills 1.0.0 content in `~/.claude/plugins/cache`; [Expo docs: Agent skills](https://docs.expo.dev/skills/); [supabase/agent-skills](https://github.com/supabase/agent-skills).
