# PR body template

```markdown
## Changes
<Problem → behavior after the change (2–5 sentences), main module.>

Closes #N   <!-- or: Refs #N — <which part> not yet verified -->

## Verification
- typecheck / lint / format: pass
- unit: <x>/<x> (coverage lines <..>% · branches <..>%)
- e2e: <y> tests (desktop + mobile) — or "not applicable because …"
- isolated DB: <suite> pass — if there are migrations/rules
- build: pass — if config/dependencies changed
- Screenshots (private data redacted): …

- [x] Typecheck, lint and format pass.
- [x] Related unit/integration and E2E tests pass, or it's explained why they don't apply.
- [x] No credentials or personal data in code, logs or screenshots.
- [ ] If data changed: migrations, authorization and the deployment method have been checked.

## Deployment and limits
- Migrations/rules to apply to the real environment: <none | file name + how to apply>
- Installer needs rebuilding: <no | because …>
- New config/secrets: <names only, no values>
- Not yet verified: <…>
```

Tick only the items actually done. Remove lines that don't apply.
