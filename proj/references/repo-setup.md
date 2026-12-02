# Repo foundation

Goal: **before the first line of feature code**, the repo has skeleton docs, an agent instruction file, working CI and a PR process. That way every later change has history and quality gates.

## 1. Initialize (ask the user for the repo name, visibility and license first)

```bash
git init -b main                                   # if not already done
bash <skill-dir>/scripts/scaffold.sh . --name "Project name"           # dry run: see which files would be created
bash <skill-dir>/scripts/scaffold.sh . --name "Project name" --apply   # write; NEVER overwrites existing files
```

The scaffold creates (from `templates/`): `README.md`, `CHANGELOG.md`, `CLAUDE.md`, `.env.example`, `docs/RequirementsOutline.md`, `docs/decisions/README.md`, `docs/WORKFLOW.md`, `docs/SECURITY.md`, `prompts/README.md`, `prompts/LOG.md`, `.github/PULL_REQUEST_TEMPLATE.md`, `.github/ISSUE_TEMPLATE/{bug_report,feature_request,config}.yml`, `.github/workflows/ci.yml`, `.github/dependabot.yml`. Then search for `TODO` and fill them in from the idea brief and ADRs.

Initialize the project for the framework chosen in the ADR using the framework's official tool (e.g. `create-expo-app`, `npm create vite`, `flutter create`, `cargo new`), then run the scaffold. The scaffold doesn't overwrite a README or .gitignore the framework created; in that case merge the content by hand.

## 2. Required right away

- **`.gitignore`**: `.env`, `.env.*` (except `.env.example`), service credential files (e.g. `google-services.json`, `*.p8`, `*.keystore`), `coverage/`, build directories, test reports. Check `git status` before the first commit.
- **Standard scripts** (the same command names across projects so the agent and CI can share them): `typecheck`, `lint`, `format`, `format:check`, `test`, `test:coverage`, `test:e2e`, `build`. For non-Node stacks, write the equivalent commands in CLAUDE.md.
- **Formatter and linter** run on the empty skeleton. Record the file naming convention in CLAUDE.md.
- **CI** (`.github/workflows/ci.yml`): runs on push to `main`, PRs, manual runs, and `workflow_call` (so the release workflow can reuse it). Uses dummy values for public variables, needs no secrets. `permissions: contents: read`, `persist-credentials: false`. Has `concurrency` to cancel older runs.
- **Isolated DB tests in CI** as soon as there are migrations (service container), with an explicit suite list and local run instructions in the README.
- **Dependabot**: GitHub Actions + package manager, weekly, with a PR limit. Add `ignore` for framework-pinned packages; group packages that must move together.

## 3. GitHub (outward-facing actions, confirm each step)

```bash
gh repo create <owner>/<name> --private --source . --push     # or --public, as the user chooses
gh api -X PUT repos/<owner>/<name>/branches/main/protection --input protection.json   # require PR + "CI" check
```

Protect `main`: require PRs, require the CI job's status check, disallow force-pushes. A personal repo can skip required reviewers. Turn on "Automatically delete head branches".

## 4. First commit

- `chore: scaffold repository foundation` (one commit for the skeleton). Later steps go through PRs, docs included.
- Check before pushing: no secrets (`git diff --cached | grep -iE 'secret|password|private_key|service_role|token'`), CI green on the empty skeleton.

## 5. Checking a repo meets the standard (when adopting an existing repo)

- [ ] The README works from scratch on a new machine; it has a Checks section stating what each test layer proves.
- [ ] CLAUDE.md is short and has "Architecture (decided)" and "Fragile spots".
- [ ] ADRs for the stack, auth and authorization.
- [ ] CHANGELOG has `[Unreleased]`; the version lives in a single place (or there is a script checking they're in sync).
- [ ] PR template, issue forms, CI, Dependabot, `main` protected.
- [ ] `.env.example` has only public variables; no secrets in git history.
- [ ] No local TODO/ISSUES file running in parallel with the issue tracker.

External skills: `github-actions` (Callstack), plugin `cicd-automation` (wshobson), `ci-cd-and-automation` and `git-workflow-and-versioning` (addyosmani), `setup-pre-commit` (mattpocock).
