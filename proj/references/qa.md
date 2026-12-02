# Verification and evidence

Principle: **claim only what you have run and observed. Each test layer proves a different scope. Never use one layer in place of another.**

## Test layers

| Layer | Example tools | Proves | Does NOT prove |
|---|---|---|---|
| Static | typecheck, lint, format, custom AST tests | Types, conventions, source invariants | Behavior |
| Unit/integration | Vitest/Jest/pytest/flutter test + coverage | Domain logic, repositories with fake ports, error mapping | Real UI, network, platform |
| E2E (simulated backend) | Playwright/Cypress/Detox/Maestro | Flows, CRUD, reload, ordering, layout per viewport | Real auth/DB; native features if run on the web |
| Isolated DB/emulator | Postgres container, Firebase emulator | Migrations, authorization, constraints, triggers | That the real environment has been updated |
| Build | bundle/APK/IPA/web build | It compiles and packages | That it runs correctly on a machine, installer signing, credentials |
| Real device / environment | Manual checklist or device farm | Real behavior: keyboard, Back, permissions, push, sessions | — |
| Read-only production | Schema/config check script | The real environment is configured correctly | — |

Coverage counts only the files measured. **Don't** generalize it to "whole-app coverage".

## Test plan (when starting a module)

For each AC-NN: choose the lowest layer that can prove it, write the expected test name, and mark which AC must be checked on a device or the real environment. Template in `references/qa-templates.md` §1.

## Verifying a change

1. Map the related AC to evidence.
2. Run the appropriate layers. For any skipped layer, state why.
3. **Look at the real results:** number of tests passed and skipped, screenshots, logs. Don't trust the exit code when tests can be skipped.
4. Flaky tests: re-run once to confirm. If still flaky, record it and create an issue. **Never** delete or skip tests to make CI green.
5. Report using the template in `references/qa-templates.md` §2 (in the PR, the issue, or a status file tied to the release).

## Real device / environment

- Use exactly the released build (the release artifact, not the dev server). Turn off the dev server to make sure the app runs on its own.
- Checklist per the template in `references/qa-templates.md` §3, generated from the AC marked "needs a device". Record device, OS, version, date, network. Screenshots must redact personal data.
- Use `Closes #N` for native or production bugs only once the checklist passes.

## A reproducible bug report

Observed and expected behavior · minimal reproduction steps · environment and version · frequency and network · support code or redacted logs · hypothesis (clearly marked as a hypothesis). Write a reproducing test before fixing if possible.

## Before releasing

- [ ] CI on the main branch is green.
- [ ] Every AC in the milestone has evidence or is recorded as unverified.
- [ ] The checklist has been run on the release candidate.
- [ ] New migrations or rules have been applied to the real environment and checked read-only.
- [ ] Dependency audit shows no new, unacknowledged warnings (`/kessie-skills:proj ship` › security).

External skills: `superpowers:verification-before-completion`, `webapp-testing` (Anthropic), `playwright-expert`/`test-master` (Jeffallan), `senior-qa` (alirezarezvani), plugins `unit-testing`, `performance-testing-review` (wshobson).

## "Real environment" by project type

App: a real device with the release installer · Web/SaaS: staging, then a production smoke test · API: post-deploy smoke test with a real least-privilege token · Library: install the published package into an empty project · CLI: run the released binary on each supported OS · Static site: preview or production URL · Data: run on a copy of the real data · Extension/bot: a real browser or workspace. The checklist in `references/qa-templates.md` §3 is written for apps; adapt it using this table.
