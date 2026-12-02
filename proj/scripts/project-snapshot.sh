#!/usr/bin/env bash
# Read-only, stack-agnostic snapshot of a repository for planning and status reports.
# Usage: project-snapshot.sh [repo-root]
set -u
root="${1:-.}"
cd "$root" || { echo "Cannot open $root" >&2; exit 2; }
git rev-parse --git-dir >/dev/null 2>&1 || { echo "$root is not a git repo" >&2; exit 2; }
section() { printf '\n## %s\n' "$1"; }
list_or_none() { if [ -n "$1" ]; then printf '%s\n' "$1"; else echo "  (none)"; fi; }

if ! git rev-parse -q --verify HEAD >/dev/null; then
  section "Git"
  echo "The repo has no commits yet. Commit the foundation (scaffold, docs) before starting on code — each later phase is one PR."
  echo "Current files:"; list_or_none "$(git status --porcelain | sed 's/^/  /')"
  exit 0
fi
if git remote get-url origin >/dev/null 2>&1; then
  git fetch -q --prune origin 2>/dev/null || echo "(could not fetch origin — using local data)"
else
  echo "(no origin remote yet — using local data only)"
fi
base="$(git symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null || true)"
[ -z "$base" ] && for b in origin/main origin/master main master; do git rev-parse -q --verify "$b" >/dev/null && { base="$b"; break; }; done
[ -z "$base" ] && base="$(git rev-parse --abbrev-ref HEAD)"
default="${base#origin/}"

section "Git"
echo "Current branch: $(git rev-parse --abbrev-ref HEAD) · default branch: $base"
if git rev-parse -q --verify "$default" >/dev/null && [ "$base" != "$default" ]; then
  git rev-list --left-right --count "$default...$base" | awk -v d="$default" '{print d " local: ahead " $1 ", behind " $2}'
fi
echo "Local branches merged into $base (can be cleaned up — ask first):"
list_or_none "$(git branch --merged "$base" --format='%(refname:short)' 2>/dev/null | grep -vx "$default" | sed 's/^/  - /')"
echo "Unmerged local branches:"
list_or_none "$(git branch --no-merged "$base" --format='%(refname:short)' 2>/dev/null | sed 's/^/  - /')"
echo "Uncommitted changes / untracked files:"
list_or_none "$(git status --porcelain | sed 's/^/  /')"
echo "Latest commits on $base:"
git log --format='  %h %ad %s' --date=short -5 "$base" 2>/dev/null

section "Version"
found=0
[ -f package.json ] && { echo "package.json: $(node -p 'require("./package.json").version' 2>/dev/null || grep -m1 '"version"' package.json)"; found=1; }
[ -f app.json ] && grep -q '"version"' app.json && { echo "app.json: $(node -p 'const a=require("./app.json");(a.expo||a).version' 2>/dev/null)"; found=1; }
for f in pyproject.toml Cargo.toml; do [ -f "$f" ] && { echo "$f: $(grep -m1 -E '^version *= *"' "$f" | sed -E 's/.*"(.*)".*/\1/')"; found=1; }; done
[ -f pubspec.yaml ] && { echo "pubspec.yaml: $(grep -m1 '^version:' pubspec.yaml | awk '{print $2}')"; found=1; }
[ "$found" -eq 0 ] && echo "(no familiar version file found)"
tag="$(git describe --tags --abbrev=0 "$base" 2>/dev/null || true)"
echo "Latest tag: ${tag:--}"
[ -n "$tag" ] && echo "Commits since $tag: $(git rev-list --count "$tag..$base")"
if [ -f CHANGELOG.md ]; then
  unrel="$(awk '/^## \[Unreleased\]/{f=1;next} /^## \[/{f=0} f' CHANGELOG.md | grep -v '^[[:space:]]*$' | grep -v '^\[[^]]*\]: ' | grep -v '^<!--')"
  echo "CHANGELOG [Unreleased]:"; list_or_none "$(printf '%s' "$unrel" | sed 's/^/  /' | head -20)"
else
  echo "No CHANGELOG.md yet"
fi

section "Local tracking (should be moved to the issue tracker)"
for f in ISSUES.md TODO.md BACKLOG.md ROADMAP.md docs/ImplementationStatus.md docs/STATUS.md; do
  [ -f "$f" ] || continue
  open="$(grep -n '^[[:space:]]*- \[ \]' "$f" | head -15 | sed 's/^/    /')"
  echo "  $f (last edited $(git log -1 --format=%ad --date=short -- "$f" 2>/dev/null || echo '?')):"
  list_or_none "$open"
done

section "GitHub"
if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1 && gh repo view >/dev/null 2>&1; then
  echo "Open issues:"; list_or_none "$(gh issue list --state open --limit 50 | sed 's/^/  /')"
  echo "Open PRs:"; list_or_none "$(gh pr list --state open --limit 50 | sed 's/^/  /')"
  echo "Open milestones:"
  list_or_none "$(gh api 'repos/{owner}/{repo}/milestones?state=open' --jq '.[] | "  - \(.title): \(.open_issues) open / \(.closed_issues) closed, due \(.due_on // "-")"' 2>/dev/null)"
  echo "Latest releases:"; list_or_none "$(gh release list --limit 3 2>/dev/null | sed 's/^/  /')"
  echo "CI on $default (last 3 runs):"; list_or_none "$(gh run list --branch "$default" --limit 3 2>/dev/null | sed 's/^/  /')"
else
  echo "(gh not installed/signed in, or the repo has no GitHub remote yet — skipped)"
fi
