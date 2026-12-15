#!/usr/bin/env bash
# Offline tests for harness-check.sh and ecc-project.sh. Run: bash tests/scripts-test.sh
# Uses a fake CLAUDE_CONFIG_DIR, so it never reads or modifies the real ~/.claude.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HC="$ROOT/harness-check/scripts/harness-check.sh"
ECC="$ROOT/setup-project/scripts/ecc-project.sh"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
pass=0; failn=0

check() { # description, check command...
  local name="$1"; shift
  if "$@"; then echo "ok   $name"; pass=$((pass+1)); else echo "FAIL $name"; failn=$((failn+1)); fi
}
has()    { grep -qF -- "$2" <<<"$1"; }
hasnt()  { ! grep -qF -- "$2" <<<"$1"; }

# ── harness-check: valid config, LSP plugin, skill duplicated in user/project, secret ──
U="$TMP/user"; P="$TMP/proj"
mkdir -p "$U/skills/foo" "$U/agents" "$P/.claude/skills/foo"
echo 'description: x' > "$U/skills/foo/SKILL.md"
cat > "$U/settings.json" <<'JSON'
{ "enabledPlugins": { "pyright-lsp@claude-plugins-official": true, "nonexistent-lsp@x": true },
  "env": { "MY_API_KEY": "s3cr3t-value" },
  "attribution": { "commit": "" } }
JSON
out=$(cd "$P" && CLAUDE_CONFIG_DIR="$U" bash "$HC" --offline 2>&1); rc=$?
check "harness-check runs to the end, exit 0"        [ "$rc" -eq 0 ]
check "no bash errors (declare -A / empty array)"     hasnt "$out" "unbound variable"
check "no find -printf error"                          hasnt "$out" "printf: unknown"
check "has the summary line"                           has "$out" "Total:"
check "checks the pyright-lsp binary"                  has "$out" "pyright-lsp@claude-plugins-official"
check "reports skill duplicated in user/project"       has "$out" "'foo' exists in both user and project"
check "reports secret in env"                          has "$out" "'MY_API_KEY'"
check "does not print the secret value"               hasnt "$out" "s3cr3t-value"

# ── harness-check: broken settings.json → empty VALID, must not die from set -u ──
U2="$TMP/user2"; mkdir -p "$U2"; echo '{ broken' > "$U2/settings.json"
out=$(cd "$TMP" && CLAUDE_CONFIG_DIR="$U2" bash "$HC" --offline 2>&1); rc=$?
check "broken settings: exit 0"                       [ "$rc" -eq 0 ]
check "broken settings: reports FAIL json"            has "$out" "is not valid JSON"
check "broken settings: no unbound variable"          hasnt "$out" "unbound variable"

# ── harness-check: MCP (user in .claude.json, project in .mcp.json) ──
U3="$TMP/user3"; P3="$TMP/proj3"; mkdir -p "$U3" "$P3/.claude"
echo '{ "enableAllProjectMcpServers": true }' > "$U3/settings.json"
echo '{ "mcpServers": { "context7": { "type": "stdio", "command": "sh", "args": [] } } }' > "$U3/.claude.json"
cat > "$P3/.mcp.json" <<'JSON'
{ "mcpServers": {
    "context7": { "command": "sh" },
    "colab":    { "command": "nonexistent-cmd-zzz", "args": [] },
    "hf":       { "type": "http", "url": "https://huggingface.co/mcp", "headers": { "Authorization": "Bearer hf_s3cr3t" } },
    "safe":     { "type": "http", "url": "https://x", "headers": { "Authorization": "Bearer ${HF_TOKEN}" } } } }
JSON
out=$(cd "$P3" && CLAUDE_CONFIG_DIR="$U3" bash "$HC" --offline 2>&1); rc=$?
check "mcp: exit 0"                                    [ "$rc" -eq 0 ]
check "mcp: lists user and project MCP servers"        has "$out" "user: context7 | project:"
check "mcp: reports MCP duplicated in user/project"   has "$out" "'context7' is declared in both user and project"
check "mcp: reports missing stdio MCP command"        has "$out" "MCP needs 'nonexistent-cmd-zzz'"
check "mcp: reports enableAllProjectMcpServers"        has "$out" "enableAllProjectMcpServers"
check "mcp: reports hardcoded token in .mcp.json"     has "$out" "MCP 'hf' has header 'Authorization'"
check "mcp: does not print the token value"           hasnt "$out" "hf_s3cr3t"
check "mcp: \${VAR} is not treated as a hardcoded token" hasnt "$out" "MCP 'safe'"
echo '{ broken' > "$P3/.mcp.json"
out=$(cd "$P3" && CLAUDE_CONFIG_DIR="$U3" bash "$HC" --offline 2>&1)
check "mcp: broken .mcp.json reports FAIL"            has "$out" ".mcp.json is not valid JSON"
check "mcp: broken .mcp.json, no unbound variable"    hasnt "$out" "unbound variable"

# ── ecc-project.sh: branches that need no network ──
E="$TMP/eccproj"; mkdir -p "$E"
out=$(cd "$E" && CLAUDE_CONFIG_DIR="$U" bash "$ECC" status 2>&1)
check "ecc status when nothing is installed"          has "$out" "No ECC components installed"
out=$(cd "$E" && CLAUDE_CONFIG_DIR="$U" bash "$ECC" -n remove --skills 'Bad;name' 2>&1); rc=$?
check "ecc remove rejects invalid names"              [ "$rc" -ne 0 ]
out=$(cd "$E" && CLAUDE_CONFIG_DIR="$U" bash "$ECC" -n remove --skills python-testing --agents db-reviewer 2>&1); rc=$?
check "ecc remove dry run: exit 0"                    [ "$rc" -eq 0 ]
check "ecc remove dry run: lists components"         has "$out" "- skill python-testing"
check "ecc remove dry run: does not create .claude"   [ ! -e "$E/.claude" ]
out=$(cd "$E" && CLAUDE_CONFIG_DIR="$U" bash "$ECC" add 2>&1); rc=$?
check "ecc add with no arguments stops"               [ "$rc" -ne 0 ]

# ── Skills: valid frontmatter, README in sync ──
for f in "$ROOT"/*/SKILL.md; do
  d="$(basename "$(dirname "$f")")"
  fm="$(awk 'NR==1&&/^---$/{f=1;next} f&&/^---$/{exit} f' "$f")"
  check "$d: name matches the directory name"          grep -qx "name: $d" <<<"$fm"
  check "$d: has a description"                        grep -q "^description:" <<<"$fm"
done
check "README is in sync with the skills"              python3 "$ROOT/scripts/update-readme.py" --check
for d in disk-cleanup run-python; do
  check "README marks $d as a personal skill"          grep -q "^| \`/$d\` | Personal skill" "$ROOT/README.md"
done

check "run-python uses ~/.zshrc, not ~/.zshr" bash -c "! grep -rqE '~/\\.zshr([^c]|\$)' \"$ROOT/run-python\""

# ── Antigravity (agy): the plugin only reads skills/ by itself; skills.json points it at the repo root (scans one level) ──
check "skills.json is valid JSON and points at the repo root" \
  jq -e '.entries[0].path == "."' "$ROOT/skills.json"
# Claude Code-only skills (they edit ~/.claude, ./.claude) are not loaded into Antigravity
for d in harness-check setup-project add-preset agy-delegate; do
  check "Antigravity skips $d (Claude Code only)"  jq -e --arg d "$d" '.entries[0].exclude | index($d)' "$ROOT/skills.json"
done
check "exclude lists only real skills" \
  bash -c "for d in \$(jq -r '.entries[0].exclude[]' \"$ROOT/skills.json\"); do [ -f \"$ROOT/\$d/SKILL.md\" ] || exit 1; done"
check "proj points to the Antigravity mapping table"   grep -qF 'references/antigravity.md' "$ROOT/proj/SKILL.md"
check "references/antigravity.md exists"              [ -f "$ROOT/proj/references/antigravity.md" ]
check "proj gives agy the absolute path (slash command has no path)" \
  grep -qF '~/.gemini/config/plugins/kessie-skills/proj/references/antigravity.md' "$ROOT/proj/SKILL.md"
check "antigravity.md says to run scripts outside the sandbox" grep -qi 'sandbox' "$ROOT/proj/references/antigravity.md"
check "agy-delegate stops on agy's quota error"         grep -qF 'RESOURCE_EXHAUSTED' "$ROOT/agy-delegate/SKILL.md"
check "agy-delegate records the quota reset in PLAN.md" grep -qF 'waiting for agy quota' "$ROOT/agy-delegate/SKILL.md"
# agy >= 1.5.21 honors "skills": "./" in .claude-plugin/plugin.json and then ignores skills.json's exclude,
# so the repo ships a native plugin.json (agy prefers it) that lists the Antigravity skills explicitly
check "plugin.json (agy) lists every skill except skills.json's exclude" \
  bash -c "diff <(jq -r '.skills[] | sub(\"^\\\\./\"; \"\")' \"$ROOT/plugin.json\" | sort) \
                <(for f in \"$ROOT\"/*/SKILL.md; do d=\$(basename \$(dirname \$f)); jq -e --arg d \$d '.entries[0].exclude | index(\$d)' \"$ROOT/skills.json\" >/dev/null || echo \$d; done | sort)"
check "plugin.json (agy) and .claude-plugin/plugin.json share name and version" \
  bash -c "[ \"\$(jq -c '[.name, .version]' \"$ROOT/plugin.json\")\" = \"\$(jq -c '[.name, .version]' \"$ROOT/.claude-plugin/plugin.json\")\" ]"
check "every skill sits exactly one level below the repo root" \
  bash -c "! find \"$ROOT\" -mindepth 3 -name SKILL.md -not -path '*/.git/*' | grep -q ."

echo "---"; echo "$pass passed, $failn failed"
[ "$failn" -eq 0 ]
