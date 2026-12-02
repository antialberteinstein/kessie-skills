# ship — Verification, security, release

Arguments (after the mode name):
- `verify [#issue]` → verify a change or milestone: `references/qa.md`, `references/qa-templates.md`.
- `security` → security review of a diff or milestone: `references/security.md`.
- `release X.Y.Z` → pre-release gate, then the release sequence: `references/release.md`.
- Empty → ask the user which part they want.


## Pre-release gate

- [ ] CI on the main branch is green.
- [ ] Every AC in the milestone has evidence, or is recorded as unverified.
- [ ] Security review of the milestone's changes.
- [ ] Changes to the real environment (migrations, rules, config) have been applied by the user and checked read-only.
- [ ] Dependency audit shows no new, unacknowledged warnings (suggest the user invoke `/kessie-skills:proj deps`).
- [ ] The check script passes:
  ```bash
  <skill-dir>/scripts/check-release-ready.sh X.Y.Z <repo>   # read-only: versions in sync, CHANGELOG, README, tag, clean tree, main branch matches remote
  ```

## Release sequence (details and per project type in `references/release.md`)

PR `chore(release): X.Y.Z` → the user merges → `git tag -a vX.Y.Z` on `main` → `gh release create vX.Y.Z --verify-tag [--prerelease]` (notes taken from the CHANGELOG) → the release channel for the project type (installer + checksum · deploy · publish to a registry) → verify on that very artifact or deploy → report.

Never move or reuse a tag; if a release is wrong, ship a new patch release.

Use alongside: `karpathy-guidelines`; the stack's release skill if installed.
