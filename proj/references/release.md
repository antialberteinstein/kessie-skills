# Releasing a version

**Tagging, pushing tags and creating a Release are outward-facing actions: confirm with the user before each step.**

## 0. Choose the version number
- Read `[Unreleased]`: if it has "Added", bump the minor; if it only has "Fixed" or "Maintenance", bump the patch; breaking changes after 1.0 bump the major. `0.x` is beta (pre-release).
- `[Unreleased]` is empty but there are commits since the latest tag (`git log vPREV..origin/main --oneline`): fill in the CHANGELOG first.

## 1. Version PR (`chore/release-X.Y.Z`)
- Update **every** version file of the stack (e.g. `package.json` via `npm version X.Y.Z --no-git-tag-version`, `app.json`, `pyproject.toml`, `Cargo.toml`, `pubspec.yaml`). **Don't touch the build number** if the build system manages it remotely.
- CHANGELOG: change `## [Unreleased]` to `## [X.Y.Z] - YYYY-MM-DD`, add an empty `## [Unreleased]` above it, update the compare links at the end of the file.
- Version badge or notes in the README and release docs (if any).
- Check:
  ```bash
  bash <skill-dir>/scripts/check-release-ready.sh X.Y.Z /path/to/repo
  ```
  The script is read-only. It checks that version files are in sync, the CHANGELOG entry and links, the README, that the tag doesn't exist yet, a clean working tree, and that the main branch matches the remote (when on the main branch).
- Commit `chore(release): X.Y.Z`. The PR states clearly: migrations to apply, whether the installer needs rebuilding.

## 2. Tag (after the user merges)
```bash
git switch main && git pull
bash <skill-dir>/scripts/check-release-ready.sh X.Y.Z .
git tag -a vX.Y.Z -m "<Project name> X.Y.Z"
git push origin vX.Y.Z
```
Tags go only on commits on the main branch and must match the version in the files. **Never move or reuse a tag**; if a release is wrong, ship a new patch release.

## 3. GitHub Release
```bash
awk '/^## \[X\.Y\.Z\]/{f=1;next} /^## \[/{f=0} f' CHANGELOG.md > notes.md
gh release create vX.Y.Z --verify-tag --prerelease --title "X.Y.Z Beta" --notes-file notes.md   # drop --prerelease at ≥ 1.0
```

## 4. Artifact build workflow (set up once)
Triggered by `release: published` plus `workflow_dispatch`, with these jobs:
1. **verify:** the tag matches the version in the files, and the tag's commit is on the main branch (`git merge-base --is-ancestor`).
2. **checks:** `uses: ./.github/workflows/ci.yml` (re-runs the whole CI via `workflow_call`).
3. **build:** runs in a dedicated GitHub environment (can require a reviewer), using the build service's secrets. Builds the artifact, creates a `.sha256`, then `gh release upload vX.Y.Z <file> <file>.sha256 --clobber`.

Notes: `permissions: contents: write` is granted only to the build job. The build service's token is never passed to PR jobs. If builds cost quota, don't re-run before understanding why one failed. To re-run for an existing Release: `workflow_dispatch` with the tag as the ref.

## 5. After the release
- Remind the user to apply migrations to the real environment **before** sharing the installer.
- Run the device checklist on the freshly built artifact (`/kessie-skills:proj ship` › qa).
- Report: Release link, checksum, what is unverified.

## Hotfix
A `fix/N-…` branch from `main` → PR → a patch release following the process above. Never fix directly on a tag.

External skills: `shipping-and-launch`, `git-workflow-and-versioning` (addyosmani); for mobile: `eas-app-stores`, `eas-workflows`, `eas-update` (Expo); plugin `deployment-strategies` (wshobson).

## Release channel by project type

| Type | After the tag and Release |
|---|---|
| App (mobile/desktop) | The workflow builds the installer and attaches it to the Release with a `.sha256`; for stores, use the platform's submit tool (needs the user's approval) |
| Web/SaaS, API | Deploy production from the tag (or promote the verified staging build), smoke test, watch errors for 15–30 minutes, be ready to roll back |
| Library/SDK | Publish from CI with trusted publishing / provenance (`npm publish --provenance`, PyPI Trusted Publisher, `cargo publish`); never publish from a personal machine; check that the published package installs in an empty project |
| CLI | Build binaries per OS/arch and attach them to the Release with checksums; or publish a package; update the brew formula if there is one |
| Static site | Deploy production from the main branch or tag; check links and the main pages after the deploy |
| Data/automation | Move the scheduled job to the new version; do a dry run before the first real run |
| Extension/bot | Package and submit for store review, or deploy the self-hosted build; record any newly requested permissions |
