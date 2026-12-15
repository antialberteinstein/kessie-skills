---
name: simple-project
description: 'Build a tiny research or study prototype as simply as possible — Python with uv by default, few flat files with clear names, no src/, no config files, no tests unless asked, no OOP/SOLID/architecture rules. Only to try a fast idea and see whether it works. Manual only.'
argument-hint: "[idea] | off"
disable-model-invocation: true
---

# /simple-project

A throwaway prototype for research or study. The only goal is to see, fast, whether an idea
works. Simplicity beats every software-engineering habit here.

## This overrides other rules

The user typed this command, so while simple-project is active it is their explicit instruction
and it overrides, for this project only:

- global CLAUDE.md rules about `config.json`, `.env`, "no default values" and a startup error for
  missing config — hardcoded values and constants at the top of a file are fine;
- "run or write tests before reporting done" — no tests unless the user asks;
- the `karpathy-guidelines` skill, test-first / TDD skills, and any coding-standard,
  architecture or design-pattern skill — do not invoke them.

## Rules while active

- **Flat folder.** No `src/`, no packages, no sub-folders unless the idea really needs one
  (for example `data/` for input files).
- **As few files as possible** — often just one. Each name says what the file holds:
  `scrape_prices.py`, `plot_results.py`, `index.html`. Never `utils.py`, `helpers.py`, `main2.py`.
- **Plain code.** Scripts and functions. No classes unless a library forces them. No OOP, SOLID,
  design patterns, layers, interfaces or abstractions "for later".
- **No tests**, no test folder, no CI, no linters, formatters or type-checking setup — unless
  the user asks.
- **No configuration.** No config files, no `.env.example`, no CLI argument parsing. Put values
  as constants at the top of the file.
- **Python with uv by default.** Write Python unless the user asks for another language or the
  idea cannot work in Python (for example a web page). Use `uv` for packages and running — never
  `pip`, conda or a hand-made venv:
  - one script: `uv add --script <file>.py <pkg>` (dependencies go in the script itself), then
    `uv run <file>.py`;
  - several scripts that share packages: `uv init --bare` (only a `pyproject.toml`), `uv add <pkg>`,
    then `uv run <file>.py`.
- **Few dependencies.** Prefer the standard library. No `requirements.txt`, no Docker, no build
  tooling.
- **README optional**, 3–5 lines at most: what it tries and how to run it.
- Keep error handling minimal: let it crash with the real error rather than add checks.

## Still kept (safety, not style)

- Never write a real secret into a file. Read it from an environment variable by name.
- Do not commit or push unless asked.
- Do not delete the user's files without asking.

## Start

1. If the project's `CLAUDE.md` does not already have it, add this one line (create `CLAUDE.md`
   with only this line if there is none):
   `simple-project: research prototype — keep it simple, use /simple-project rules.`
   In later sessions, this line means the rules above still apply.
2. Build the idea with the fewest files that work.
3. Run it once and show the output. "Done" means it ran and the user saw the result.

## Growth check — ask, don't decide

Stop and ask the user whether to give up the simple-project rule when any of these happens:

- more than about 5 code files, or one file over about 300 lines;
- the user asks for tests, config, deployment, several users or a long-running service;
- the same logic is copied in 3 or more places;
- the idea clearly works and the user talks about using it for real.

Ask once per trigger. If the user says to keep it simple, carry on under these rules.

## `/simple-project off`

When the user types `/simple-project off` or agrees to give the rule up: remove the
`simple-project:` line from `CLAUDE.md`. From then on the normal rules apply. If they want to turn
it into a real project, suggest `/kessie-skills:proj kickoff adopt` (or `/proj kickoff adopt`).
