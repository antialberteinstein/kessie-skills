# Workflow — {{PROJECT_NAME}}

## Branches and commits
- Default branch `main` (protected: requires a PR + green CI).
- Issue branches: `feat/<N>-slug`, `fix/<N>-slug`; others: `docs/…`, `ci/…`, `chore/…`.
- Conventional commits: `feat(scope): …`, `fix(scope): …`, `docs: …`, `ci: …`, `chore(deps): …`, `test: …`.

## Issue → PR
1. Every task has an issue (Bug/Feature form). Each issue is small enough for one PR.
2. Create a branch, do the work, run the checks locally, update CHANGELOG `[Unreleased]` if users will see the change.
3. PR per the template. `Closes #N` only when verified; if part of it needs the real environment → `Refs #N`.
4. CI green → merge (merge commit) → delete the branch.

## CI
- `CI` workflow: runs on push to `main`, PRs, manual runs, and is reused by the release workflow.
- Includes: TODO (typecheck, lint, format, unit+coverage, e2e, isolated DB tests, build).
- CI uses dummy config and needs no real secrets. Dependency audit runs in warning mode.

## Releases
1. Version PR: update the version (TODO where it lives), change `[Unreleased]` → `[X.Y.Z] - YYYY-MM-DD`, update compare links and the badge.
2. After merging: `git tag -a vX.Y.Z -m "…" && git push origin vX.Y.Z` on `main`.
3. `gh release create vX.Y.Z --verify-tag [--prerelease] --notes-file notes.md` (notes taken from the CHANGELOG).
4. The release workflow builds and attaches the artifact (TODO if any).
- Never move/reuse a tag. A wrong release → a new patch release. The build number is managed by TODO.
