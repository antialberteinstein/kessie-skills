#!/usr/bin/env bash
# ecc-project.sh — add/remove ECC skills and agents for the current project (./.claude).
# Used by the /setup-project skill, but can also be run by hand.
#
#   ecc-project.sh [-n] add    --skills a,b --agents c,d   add (temporary clone, copy, delete clone)
#   ecc-project.sh [-n] remove --skills a,b --agents c,d   remove from ./.claude
#   ecc-project.sh status                                  print what is installed
#
# -n: dry run. Skips components already in ~/.claude (user scope) so nothing loads twice.
# Pin a version: ECC_REF=<tag|branch|sha>.  Needs: git, jq.
set -euo pipefail

REPO="https://github.com/affaan-m/ECC"
USER_CFG="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
PROJ="$PWD/.claude"
STATE="$PROJ/ecc/state.json"

DRY=0; [[ "${1:-}" == "-n" ]] && { DRY=1; shift; }
MODE="${1:-}"; shift || true
SKILLS=""; AGENTS=""
while (( $# )); do
  case "$1" in
    --skills) SKILLS="${2:-}"; shift 2 ;;
    --agents) AGENTS="${2:-}"; shift 2 ;;
    *) echo "Unknown argument: $1" >&2; exit 2 ;;
  esac
done

die() { echo "Error: $*" >&2; exit 1; }
split() { tr ',' '\n' <<<"$1" | sed '/^$/d'; }
command -v jq >/dev/null || die "jq is missing"
[[ "$PROJ" != "$USER_CFG" ]] || die "you are in \$HOME; cd into the project directory"

state() { [[ -f "$STATE" ]] && cat "$STATE" || echo '{"skills":[],"agents":[]}'; }
save_state() { # jq-filter
  (( DRY == 1 )) && return 0
  mkdir -p "$PROJ/ecc"
  state | jq "$1" > "$STATE.tmp" && mv "$STATE.tmp" "$STATE"
}

case "$MODE" in
  status)
    [[ -f "$STATE" ]] || { echo "No ECC components installed in this project yet."; exit 0; }
    jq -r '"commit: \(.commit // "?")\nskills: \(.skills|join(", "))\nagents: \(.agents|join(", "))"' "$STATE"
    exit 0 ;;

  remove)
    for s in $(split "$SKILLS"); do
      [[ "$s" =~ ^[a-z0-9-]+$ ]] || die "invalid name: $s"
      echo "  - skill $s"; (( DRY == 1 )) || rm -rf "$PROJ/skills/$s"
      save_state "(.skills -= [\"$s\"])"
    done
    for a in $(split "$AGENTS"); do
      [[ "$a" =~ ^[a-z0-9-]+$ ]] || die "invalid name: $a"
      echo "  - agent $a"; (( DRY == 1 )) || rm -f "$PROJ/agents/$a.md"
      save_state "(.agents -= [\"$a\"])"
    done
    exit 0 ;;

  add) ;;
  *) echo "Usage: ecc-project.sh [-n] add|remove|status [--skills a,b] [--agents c,d]" >&2; exit 2 ;;
esac

command -v git >/dev/null || die "git is missing"
[[ -n "$SKILLS$AGENTS" ]] || die "nothing to add"

TMP="$(mktemp -d -t ecc-XXXXXX)"; trap 'rm -rf "$TMP"' EXIT
if [[ -n "${ECC_REF:-}" ]]; then
  git clone -q "$REPO" "$TMP/ECC" && git -C "$TMP/ECC" checkout -q "$ECC_REF"
else
  git clone -q --depth 1 "$REPO" "$TMP/ECC"
fi
SHA="$(git -C "$TMP/ECC" rev-parse HEAD)"
echo "ECC $SHA"

bad=0
for s in $(split "$SKILLS"); do [[ -f "$TMP/ECC/skills/$s/SKILL.md" ]] || { echo "No such skill: $s" >&2; bad=1; }; done
for a in $(split "$AGENTS"); do [[ -f "$TMP/ECC/agents/$a.md" ]] || { echo "No such agent: $a" >&2; bad=1; }; done
(( bad == 0 )) || die "fix the names and run again; nothing was written"

for s in $(split "$SKILLS"); do
  if [[ -d "$USER_CFG/skills/$s" ]]; then echo "  = skill $s (already at user level, skipped)"; continue; fi
  echo "  + skill $s"
  (( DRY == 1 )) && continue
  mkdir -p "$PROJ/skills"; rm -rf "$PROJ/skills/$s"; cp -r "$TMP/ECC/skills/$s" "$PROJ/skills/$s"
  save_state "(.skills |= (. + [\"$s\"] | unique))"
done
for a in $(split "$AGENTS"); do
  if [[ -f "$USER_CFG/agents/$a.md" ]]; then echo "  = agent $a (already at user level, skipped)"; continue; fi
  echo "  + agent $a"
  (( DRY == 1 )) && continue
  mkdir -p "$PROJ/agents"; install -m 644 "$TMP/ECC/agents/$a.md" "$PROJ/agents/$a.md"
  save_state "(.agents |= (. + [\"$a\"] | unique))"
done

if (( DRY == 0 )); then
  save_state ".commit = \"$SHA\" | .source = \"$REPO\""
  cp "$TMP/ECC/LICENSE" "$PROJ/ecc/LICENSE"
  echo "Done. Restart Claude Code (or /reload-plugins) to load them."
else
  echo "Dry run: nothing written."
fi
