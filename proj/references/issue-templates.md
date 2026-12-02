# Issue templates

Titles have a prefix: `[Feature]`, `[Bug]`, `[Verify]`, `[Chore]`. Never put secrets or personal data in an issue.

## Feature
```markdown
## Goal
## Spec
- RequirementsOutline §… · docs/modules/<Module>.md AC-…
## Acceptance criteria
| ID | Scenario | Result |
## Technical scope
- [ ] Data + authorization + tests (/kessie-skills:proj build › backend)
- [ ] Logic + unit tests
- [ ] UI + E2E (/kessie-skills:proj build › frontend)
- [ ] CHANGELOG [Unreleased]
## Out of scope
## Needs the real environment to verify
```

## Bug
```markdown
## Observed / expected
## Reproduction
## Environment (device/browser, OS, app version, build)
## Support code / redacted logs
## Hypothesis (clearly marked as a hypothesis)
## Closing condition (what verification is enough to use Closes)
```

## Verify
```markdown
## To verify
## Existing evidence and why it isn't enough
## Checklist
## Result (device/environment, date, pass/fail, redacted screenshots)
```

## Chore
```markdown
## Task · Reason · Verification command
```
