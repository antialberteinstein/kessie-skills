#!/usr/bin/env bash
# Read-only, stack-agnostic pre-release check.
# Usage: check-release-ready.sh X.Y.Z [repo-root]
# Checks: every detected version file equals X.Y.Z, CHANGELOG (Keep a Changelog) has the section,
# tag vX.Y.Z does not exist yet, working tree clean, default branch synced (when on it).
set -u
version="${1:-}"; root="${2:-.}"
printf '%s' "$version" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.]+)?$' || { echo "Usage: $0 X.Y.Z [repo-root]" >&2; exit 2; }
cd "$root" || exit 2
problems=0
ok() { echo "  ✓ $1"; }; bad() { echo "  ✗ $1"; problems=$((problems + 1)); }; note() { echo "  • $1"; }
check() { if [ "$2" = "$version" ]; then ok "$1 = $2"; else bad "$1 = '${2:-?}', expected $version"; fi; }

echo "Version files:"
n=0
if [ -f package.json ]; then check package.json "$(node -p 'require("./package.json").version' 2>/dev/null)"; n=$((n+1)); fi
if [ -f package-lock.json ]; then check package-lock.json "$(node -p 'require("./package-lock.json").version' 2>/dev/null)"; n=$((n+1)); fi
if [ -f app.json ] && grep -q '"version"' app.json; then check app.json "$(node -p 'const a=require("./app.json");(a.expo||a).version' 2>/dev/null)"; n=$((n+1)); fi
for f in pyproject.toml Cargo.toml; do
  if [ -f "$f" ]; then check "$f" "$(grep -m1 -E '^version *= *"' "$f" | sed -E 's/.*"(.*)".*/\1/')"; n=$((n+1)); fi
done
if [ -f pubspec.yaml ]; then check "pubspec.yaml (without +build)" "$(grep -m1 '^version:' pubspec.yaml | awk '{print $2}' | cut -d+ -f1)"; n=$((n+1)); fi
[ "$n" -eq 0 ] && note "no familiar version file found — check manually where the version is stored"

echo "CHANGELOG.md:"
if [ -f CHANGELOG.md ]; then
  if grep -q '^## \[Unreleased\]' CHANGELOG.md; then ok "[Unreleased] section present"; else bad "missing '## [Unreleased]'"; fi
  if grep -Eq "^## \[$version\] - [0-9]{4}-[0-9]{2}-[0-9]{2}" CHANGELOG.md; then
    lines="$(awk -v v="## [$version]" 'index($0,v)==1{f=1;next} /^## \[/{f=0} f' CHANGELOG.md | grep -c '^[[:space:]]*- ')"
    if [ "$lines" -gt 0 ]; then ok "[$version] section has $lines lines"; else bad "[$version] section is empty"; fi
  else bad "missing '## [$version] - YYYY-MM-DD'"; fi
  if grep -q '^\[Unreleased\]: ' CHANGELOG.md; then
    if grep -q "^\[$version\]: " CHANGELOG.md; then ok "[$version] link present"; else bad "missing link '[$version]: …compare/vPREV...v$version'"; fi
    if grep -q "^\[Unreleased\]: .*v$version\.\.\.HEAD" CHANGELOG.md; then ok "[Unreleased] compares from v$version"; else bad "[Unreleased] does not point to v$version...HEAD yet"; fi
  else note "CHANGELOG has no compare links at the end (optional)"; fi
else bad "no CHANGELOG.md yet"; fi

echo "README:"
if [ -f README.md ] && grep -q "version" README.md; then
  if grep -q "$version" README.md; then ok "README mentions $version"; else note "README contains 'version' but not $version — does the version badge/note need updating?"; fi
fi

echo "Git:"
has_origin=0
if git remote get-url origin >/dev/null 2>&1; then has_origin=1; git fetch -q origin 2>/dev/null || note "could not fetch origin"; else note "no origin remote yet — skipping comparison with the remote"; fi
if git rev-parse -q --verify "refs/tags/v$version" >/dev/null || { [ "$has_origin" -eq 1 ] && git ls-remote --exit-code --tags origin "v$version" >/dev/null 2>&1; }; then
  note "tag v$version already exists — never move/reuse a tag; release a new version if it is wrong"
else ok "tag v$version does not exist yet"; fi
base="$(git symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null || echo origin/main)"; default="${base#origin/}"
branch="$(git rev-parse --abbrev-ref HEAD)"; note "current branch: $branch (default: $default)"
if [ "$has_origin" -eq 1 ] && [ "$branch" = "$default" ]; then
  if [ "$(git rev-parse HEAD)" = "$(git rev-parse "$base" 2>/dev/null)" ]; then ok "$default matches $base"; else bad "$default does not match $base — pull before tagging"; fi
fi
if [ -z "$(git status --porcelain --untracked-files=no)" ]; then ok "no uncommitted changes"; else bad "there are uncommitted changes"; fi

echo
if [ "$problems" -eq 0 ]; then echo "Ready for the next step of release $version."; else echo "$problems problem(s) to fix." >&2; exit 1; fi
