#!/usr/bin/env bash
# harness-check.sh — audit Claude Code config (user + current project). READ-ONLY.
# Prints one line each: OK | WARN | FAIL  <group>  <message>. Never prints secret values.
#
# Usage: harness-check.sh            full check (calls the network to compare the ECC version)
#        harness-check.sh --offline  skip the network step
set -uo pipefail

OFFLINE=0; [[ "${1:-}" == "--offline" ]] && OFFLINE=1
U="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
P="$PWD/.claude"; [[ "$P" == "$U" ]] && P=""
nf=0; nw=0
ok()   { echo "OK    $1  $2"; }
warn() { echo "WARN  $1  $2"; nw=$((nw+1)); }
fail() { echo "FAIL  $1  $2"; nf=$((nf+1)); }
have() { command -v "$1" >/dev/null 2>&1; }
tmo() { local s="$1"; shift  # timeout is not built into macOS
  if have timeout; then timeout "$s" "$@"; elif have gtimeout; then gtimeout "$s" "$@"; else "$@"; fi; }

have jq || { echo "FAIL  tool  jq is missing"; exit 1; }

# ── 1. Valid JSON ───────────────────────────────────────────────────
FILES=("$U/settings.json")
[[ -n "$P" ]] && FILES+=("$P/settings.json" "$P/settings.local.json")
VALID=()
for f in "${FILES[@]}"; do
  [[ -f "$f" ]] || continue
  if jq empty "$f" 2>/dev/null; then ok json "$f"; VALID+=("$f"); else fail json "$f is not valid JSON"; fi
done
[[ -f "$U/settings.json" ]] || warn json "no $U/settings.json yet"

US="$U/settings.json"; jq empty "$US" 2>/dev/null || US=/dev/null

# ── 2. Plugin ───────────────────────────────────────────────────────
# Merge enabledPlugins in precedence order user < project < local
ENABLED=$(for f in ${VALID[@]+"${VALID[@]}"}; do jq -c '.enabledPlugins // {}' "$f"; done | jq -s -r 'add // {} | to_entries[] | select(.value==true) | .key')
if [[ -n "$ENABLED" ]]; then ok plugin "enabled: $(echo $ENABLED | tr ' ' ',')"; fi

n_sp=$(grep -c '^superpowers@' <<<"$ENABLED" || true)
(( n_sp > 1 )) && fail plugin "Superpowers enabled from $n_sp marketplaces, it will load twice"
grep -q '^ecc@' <<<"$ENABLED" && fail plugin "plugin ecc@ is enabled: its workflow overlaps with Superpowers"
grep -q '^andrej-karpathy-skills@' <<<"$ENABLED" && grep -q '^ponytail@' <<<"$ENABLED" \
  && warn plugin "Karpathy and ponytail both enabled: overlapping roles"
grep -q '^impeccable@' <<<"$ENABLED" && grep -q '^frontend-design@' <<<"$ENABLED" \
  && warn plugin "impeccable and frontend-design both enabled: two sets of design guidelines"

INST="$U/plugins/installed_plugins.json"
if [[ -f "$INST" ]] && jq empty "$INST" 2>/dev/null; then
  for k in $ENABLED; do
    jq -e --arg k "$k" '.plugins[$k] // empty' "$INST" >/dev/null || warn plugin "$k is enabled but not installed (/plugin or claude-sync)"
  done
fi

lspbin() { # bash 3.2 (macOS) has no associative arrays
  case "$1" in
    typescript-lsp) echo typescript-language-server ;; pyright-lsp) echo pyright-langserver ;;
    clangd-lsp) echo clangd ;; rust-analyzer-lsp) echo rust-analyzer ;; gopls-lsp) echo gopls ;;
    csharp-lsp) echo csharp-ls ;; jdtls-lsp) echo jdtls ;; lua-lsp) echo lua-language-server ;;
    swift-lsp) echo sourcekit-lsp ;;
  esac; }
for k in $ENABLED; do
  b="$(lspbin "${k%@*}")"; [[ -n "$b" ]] || continue
  have "$b" && ok lsp "$k → $b is in PATH" || fail lsp "$k is enabled but '$b' is missing from PATH"
done

# ── 3. Skills and agents ────────────────────────────────────────────
list() { # no find -printf (GNU) so it runs on macOS
  [[ -d "$1" ]] || return 0
  local e; for e in "$1"/*; do
    [[ -e "$e" || -L "$e" ]] || continue
    [[ -d "$e" || "$e" == *.md ]] && basename "$e" .md
  done | sort; }
US_SK=$(list "$U/skills"); US_AG=$(list "$U/agents")
PR_SK=$([[ -n "$P" ]] && list "$P/skills"); PR_AG=$([[ -n "$P" ]] && list "$P/agents")
cnt() { echo "$1" | sed "/^$/d" | wc -l | tr -d " "; }
ok skill "user: $(cnt "$US_SK") skill, $(cnt "$US_AG") agent | project: $(cnt "$PR_SK") skill, $(cnt "$PR_AG") agent"

for d in $(comm -12 <(echo "$US_SK") <(echo "$PR_SK")); do warn skill "'$d' exists in both user and project"; done
for d in $(comm -12 <(echo "$US_AG") <(echo "$PR_AG")); do warn agent "'$d' exists in both user and project"; done

BANNED="tdd-workflow verification-loop planner tdd-guide code-reviewer"
ALL_NAMES=$(printf '%s\n' "$US_SK" "$US_AG" "$PR_SK" "$PR_AG")
for b in $BANNED; do
  grep -qx "$b" <<<"$ALL_NAMES" && warn overlap "'$b' overlaps in role with Superpowers"
done
for x in $US_SK $PR_SK; do [[ "$x" == orch-* ]] && warn overlap "'$x' overlaps in role with Superpowers"; done

LEFT=$(grep -rlE '^name: (add-language-rules|database-migration|feature-development|everything-claude-code-conventions)$' "$U" "$HOME/.agents" 2>/dev/null | grep -v '/plugins/cache/' || true)
[[ -n "$LEFT" ]] && while read -r l; do warn leftover "old ECC skill left over: $l"; done <<<"$LEFT"
for d in rules commands; do
  [[ -d "$U/$d" ]] && [[ -n "$(ls -A "$U/$d" 2>/dev/null)" ]] && warn leftover "~/.claude/$d/ still has $(find "$U/$d" -type f | wc -l | tr -d " ") files, possibly old ECC"
done

# Estimate tokens for the descriptions that are always in context
chars=0
for f in "$U"/skills/*/SKILL.md "$U"/agents/*.md ${P:+"$P"/skills/*/SKILL.md "$P"/agents/*.md}; do
  [[ -f "$f" ]] || continue
  c=$(grep -m1 '^description:' "$f" | wc -c); chars=$((chars + c))
done
tok=$((chars / 4))
(( tok > 4000 )) && warn context "non-plugin skill/agent descriptions ≈ $tok tokens per session" || ok context "non-plugin skill/agent descriptions ≈ $tok tokens per session"

# ── 4. CLAUDE.md ────────────────────────────────────────────────────
if [[ -f "$U/CLAUDE.md" ]]; then
  ok claudemd "$(wc -l <"$U/CLAUDE.md") lines"
  for s in $(grep -oE '`[a-z0-9-]+` skill|skill `[a-z0-9-]+`' "$U/CLAUDE.md" | grep -oE '[a-z0-9]+(-[a-z0-9]+)+' | sort -u); do
    if [[ -d "$U/skills/$s" ]] || grep -rqsx "name: $s" "$U/plugins/cache" 2>/dev/null; then ok claudemd "skill '$s' is mentioned and exists"
    else warn claudemd "CLAUDE.md mentions skill '$s' but no skill with that name was found"; fi
  done
else
  warn claudemd "no ~/.claude/CLAUDE.md yet"
fi

# ── 5. Other settings ───────────────────────────────────────────────
sl=$(jq -r '.statusLine.command // empty' "$US")
if [[ -n "$sl" ]]; then
  f=$(grep -oE '(~|/)[^ "]+\.(sh|js|py)' <<<"$sl" | head -1); f="${f/#\~/$HOME}"
  [[ -z "$f" || -f "$f" ]] && ok settings "statusLine points to an existing file" || fail settings "statusLine points to '$f', which does not exist"
fi
jq -e '.attribution' "$US" >/dev/null 2>&1 && ok settings "attribution is configured" \
  || warn settings "no attribution block: commits may still include Co-Authored-By"
jq -e '.includeCoAuthoredBy' "$US" >/dev/null 2>&1 && warn settings "includeCoAuthoredBy has been replaced by attribution"

for f in ${VALID[@]+"${VALID[@]}"}; do
  for k in $(jq -r '.env // {} | to_entries[] | select(.key|test("TOKEN|SECRET|PASSWORD|API_?KEY|PRIVATE"; "i")) | select((.value|tostring|length) > 0) | .key' "$f"); do
    fail secret "$f has environment variable '$k' with a value (not printed). Move it out of settings."
  done
done

# ── 6. Hooks and ECC ────────────────────────────────────────────────
nh=$(jq '[.hooks // {} | .[] | .[]] | length' "$US" 2>/dev/null); nh=${nh:-0}
ok hooks "$nh hook groups at user level"
if [[ -f "$U/ecc/SOURCE" ]]; then
  sha=$(sed -n 's/^commit: //p' "$U/ecc/SOURCE")
  jq -e '.env.ECC_DISABLED_HOOKS' "$US" >/dev/null 2>&1 || warn ecc "ECC is present but ECC_DISABLED_HOOKS is not set: tmux, GateGuard… hooks are on"
  have node || fail ecc "ECC hooks need node but node is not in PATH"
  if (( OFFLINE == 0 )) && have git; then
    latest=$(tmo 15 git ls-remote https://github.com/affaan-m/ECC HEAD 2>/dev/null | cut -f1)
    if [[ -z "$latest" ]]; then warn ecc "could not check the latest ECC version (network?)"
    elif [[ "$latest" == "$sha" ]]; then ok ecc "ECC is at the latest version (${sha:0:7})"
    else warn ecc "ECC ${sha:0:7} is older than the latest ${latest:0:7}: re-run install-necessary-ecc-user.sh"; fi
  else
    ok ecc "ECC ${sha:0:7}"
  fi
fi

# ── 7. MCP ──────────────────────────────────────────────────────────
# User scope lives in ~/.claude.json (not settings.json); project scope lives in ./.mcp.json
CJ="${CLAUDE_CONFIG_DIR:+$CLAUDE_CONFIG_DIR/.claude.json}"; CJ="${CJ:-$HOME/.claude.json}"
PMF=""; [[ -n "$P" ]] && PMF="$PWD/.mcp.json"
MCP_FILES=()
UM=""; PM=""
if [[ -f "$CJ" ]] && jq empty "$CJ" 2>/dev/null; then
  UM=$(jq -r '.mcpServers // {} | keys[]' "$CJ"); MCP_FILES+=("$CJ")
fi
if [[ -n "$PMF" && -f "$PMF" ]]; then
  if jq empty "$PMF" 2>/dev/null; then PM=$(jq -r '.mcpServers // {} | keys[]' "$PMF"); MCP_FILES+=("$PMF")
  else fail mcp "$PMF is not valid JSON"; fi
fi
if [[ -n "$UM$PM" ]]; then
  ok mcp "user: $(echo ${UM:-—} | tr ' ' ',') | project: $(echo ${PM:-—} | tr ' ' ',')"
fi
for d in $(comm -12 <(echo "$UM" | sort) <(echo "$PM" | sort)); do
  warn mcp "'$d' is declared in both user and project"
done

# Command-based (stdio) MCPs need that command in PATH
for c in $(for f in ${MCP_FILES[@]+"${MCP_FILES[@]}"}; do jq -r '.mcpServers // {} | .[] | .command // empty' "$f"; done | sort -u); do
  have "$c" && ok mcp "command '$c' is in PATH" || fail mcp "MCP needs '$c' but it is not in PATH"
done

for f in ${VALID[@]+"${VALID[@]}"}; do
  jq -e '.enableAllProjectMcpServers == true' "$f" >/dev/null 2>&1 \
    && warn mcp "$f enables enableAllProjectMcpServers: MCPs in an unfamiliar repo's .mcp.json will start automatically"
done

# .mcp.json is usually committed: tokens must be ${VAR}, never hardcoded values
if [[ -n "$PMF" && -f "$PMF" ]] && jq empty "$PMF" 2>/dev/null; then
  while IFS=$'\t' read -r srv kind key; do
    [[ -n "$srv" ]] || continue
    fail secret "$PMF: MCP '$srv' has $kind '$key' with a hardcoded value (not printed). Use \${ENV_VAR}."
  done < <(jq -r '.mcpServers // {} | to_entries[] | .key as $n | .value as $v
      | ( ($v.env // {} | to_entries[]
           | select(.key | test("TOKEN|SECRET|PASSWORD|API_?KEY|PRIVATE"; "i"))
           | select((.value | tostring | length) > 0 and ((.value | tostring) | test("\\$\\{") | not))
           | [$n, "env", .key]),
          ($v.headers // {} | to_entries[]
           | select(.key | test("authorization|api[-_]?key|token"; "i"))
           | select((.value | tostring) | test("\\$\\{") | not)
           | [$n, "header", .key]) ) | @tsv' "$PMF")
fi

echo "---"
echo "Total: $nf FAIL, $nw WARN"
