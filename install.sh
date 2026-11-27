#!/usr/bin/env bash
# agent-skills — install every plugin and skill in this setup into Claude Code.
#
#   curl -fsSL https://raw.githubusercontent.com/senarais/agent-skills/main/install.sh | bash
#
# Safe to re-run: already-installed items are skipped by their own installers.
# DRY_RUN=1 prints the commands without running them.
set -uo pipefail

# Plugin marketplaces (GitHub owner/repo or git URL). Each adds a catalog; plugins below install from them.
# anti-slop and ECC use git URLs as their own docs do; Claude Code rejects re-adding a marketplace under a different source.
MARKETPLACES=(
  anthropics/claude-plugins-official
  JuliusBrussee/caveman
  DietrichGebert/ponytail
  https://github.com/miqdadbadjuber/anti-slop.git
  https://github.com/affaan-m/ECC.git
  hugohe3/ppt-master
  therealharpaljadeja/monskills
  helipodapp/mcp
  cuellarfr/design-skills
)

# Plugins as name@marketplace.
PLUGINS=(
  superpowers@claude-plugins-official
  frontend-design@claude-plugins-official
  mcp-server-dev@claude-plugins-official
  gopls-lsp@claude-plugins-official
  caveman@caveman
  ponytail@ponytail
  antislop@anti-slop
  ppt-master@ppt-master
  monskills@monskills
  helipod@mcp
  ecc@ecc
  design-skills@design-skills
)

ok=(); failed=(); skipped=()
c() { [ -t 1 ] && printf '\033[%sm%s\033[0m' "$1" "$2" || printf '%s' "$2"; }
have() { command -v "$1" >/dev/null 2>&1; }
ERR=$(mktemp)
trap 'rm -f "$ERR"' EXIT

# run <label> <command...>: run one step, record the result, never abort the whole install.
run() {
  local label=$1; shift
  printf '%s %s\n' "$(c 36 '→')" "$label"
  if [ "${DRY_RUN:-0}" = 1 ]; then printf '    %s\n' "$*"; ok+=("$label"); return; fi
  if "$@" >/dev/null 2>"$ERR"; then
    ok+=("$label")
  else
    failed+=("$label"); tail -n 5 "$ERR" | sed 's/^/    /'
  fi
}
skip() { printf '%s %s (needs %s)\n' "$(c 33 '–')" "$1" "$2"; skipped+=("$1 — install $2 first"); }

if ! have claude; then
  echo "Claude Code CLI not found. Install it first: https://docs.claude.com/en/docs/claude-code/setup" >&2
  exit 1
fi
if ! have git; then
  echo "git not found. Install git first, then re-run." >&2
  exit 1
fi

echo "$(c 1 '1/3 Plugin marketplaces')"
for m in "${MARKETPLACES[@]}"; do run "marketplace $m" claude plugin marketplace add "$m"; done

echo "$(c 1 '2/3 Plugins')"
for p in "${PLUGINS[@]}"; do run "plugin $p" claude plugin install "$p" --scope user; done

echo "$(c 1 '3/3 Standalone skills')"
SKILLS_DIR="$HOME/.claude/skills"
# shortcut: pinned to 91e1566, upstream HEAD has invalid SKILL.md YAML (duplicate "description" key, since 4ac7bc7);
# switch back to `npx skills add dickwu/apple-design-skill` once upstream is fixed.
if [ -e "$SKILLS_DIR/apple-design" ]; then
  printf '%s skill apple-design (already installed)\n' "$(c 32 '✔')"; ok+=("skill apple-design")
else
  run "skill apple-design" sh -c 't=$(mktemp -d) && git clone -q https://github.com/dickwu/apple-design-skill "$t" \
    && git -C "$t" checkout -q 91e1566 && rm -rf "$t/.git" && mkdir -p "$1" && mv "$t" "$1/apple-design"' _ "$SKILLS_DIR"
fi
if have npx; then
  run "skill find-skills" npx -y skills add vercel-labs/skills -s find-skills -g -a claude-code -y
  run "skill playwright"  npx -y skills add openai/skills -s playwright -g -a claude-code -y
else
  skip "find-skills, playwright" "Node.js (npx)"
fi
if have npm; then
  run "skill playwright-cli" sh -c 'npm install -g @playwright/cli@latest && "$(npm prefix -g)/bin/playwright-cli" install --skills --global'
else
  skip "playwright-cli" "Node.js (npm)"
fi
if have uv; then
  # Call tools by full path: a fresh uv install may not be on PATH until a new shell.
  run "skill graphify" sh -c 'uv tool install --upgrade graphifyy && "$(uv tool dir --bin)/graphify" install --platform claude'
  # Agent Reach ships from GitHub releases only; the PyPI package "agent-reach" is a different project.
  run "skill agent-reach" sh -c 'uv tool install --upgrade https://github.com/Panniantong/Agent-Reach/releases/latest/download/agent-reach.zip && "$(uv tool dir --bin)/agent-reach" setup'
else
  skip "graphify, agent-reach" "uv (https://docs.astral.sh/uv/)"
fi

echo
echo "$(c 32 "✔ ${#ok[@]} done")  $(c 31 "✘ ${#failed[@]} failed")  $(c 33 "– ${#skipped[@]} skipped")"
for f in "${failed[@]}";  do echo "  failed:  $f"; done
for s in "${skipped[@]}"; do echo "  skipped: $s"; done
echo "Restart Claude Code to load everything. Full list: https://github.com/senarais/agent-skills/blob/main/SKILLS.md"
[ ${#failed[@]} -eq 0 ]
