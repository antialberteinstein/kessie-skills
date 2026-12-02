#!/usr/bin/env bash
# Copy the repo-foundation templates into a target repository WITHOUT overwriting anything.
# Usage: scaffold.sh <target-dir> [--name "Project Name"] [--apply]
#   Without --apply it only prints what would be created (dry run).
set -u
here="$(cd "$(dirname "$0")/.." && pwd)"
src="$here/templates"
target=""; name=""; apply=0
while [ $# -gt 0 ]; do
  case "$1" in
    --apply) apply=1 ;;
    --name) shift; name="${1:-}" ;;
    -h|--help) sed -n '2,4p' "$0"; exit 0 ;;
    *) target="$1" ;;
  esac
  shift
done
[ -n "$target" ] || { echo "Usage: $0 <target-dir> [--name \"Project Name\"] [--apply]" >&2; exit 2; }
[ -d "$target" ] || { echo "Target directory does not exist: $target" >&2; exit 2; }
[ -n "$name" ] || name="$(basename "$(cd "$target" && pwd)")"
today="$(date +%Y-%m-%d)"
esc() { printf '%s' "$1" | sed -e 's/[\/&|]/\\&/g'; }

created=0; skipped=0
while IFS= read -r file; do
  rel="${file#"$src"/}"
  # Templates store dotfiles as dot-<name> so they stay visible; map only path segments that start with it.
  rel="$(printf '%s' "$rel" | sed -E 's#(^|/)dot-#\1.#g')"
  dest="$target/$rel"
  if [ -e "$dest" ]; then
    echo "  = kept         $rel (already exists)"; skipped=$((skipped + 1)); continue
  fi
  if [ "$apply" -eq 1 ]; then
    mkdir -p "$(dirname "$dest")"
    sed -e "s|{{PROJECT_NAME}}|$(esc "$name")|g" -e "s|{{DATE}}|$today|g" "$file" > "$dest"
    echo "  + created      $rel"
  else
    echo "  + would create $rel"
  fi
  created=$((created + 1))
done < <(find "$src" -type f | sort)

echo
if [ "$apply" -eq 1 ]; then
  echo "Created $created files, kept $skipped files. Search the new files for 'TODO' to fill in the content."
else
  echo "Dry run: $created files would be created, $skipped existing files would be kept. Add --apply to write."
fi
