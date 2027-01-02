#!/usr/bin/env bash
# agent-skills — install this skill setup into Claude Code, Codex, OpenCode, Gemini CLI, Cursor and 50+ other agents.
#
#   curl -fsSL https://raw.githubusercontent.com/senarais/agent-skills/main/install.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/senarais/agent-skills/main/install.sh | bash -s -- --agents codex,opencode
#
# Options:
#   --agents a,b   agents to install to, as skills CLI names (claude-code, codex, opencode, gemini-cli, cursor, ...).
#                  Default: every agent detected on this machine.
#   --with-tokless also install tokless, which rewires each agent's config to save tokens. Off by default.
#   --dry-run      print the commands without running them (same as DRY_RUN=1).
#   -h, --help     show this help.
#
# Safe to re-run: every installer used here updates in place.
# No `set -u`: bash 3.2 (macOS default) treats empty arrays as unbound.
set -o pipefail

# --- What gets installed ------------------------------------------------------------------------------------------

# Claude Code: native plugins (skills + slash commands + subagents + hooks).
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
  heydamir/unslop
  alchaincyf/huashu-design
)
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
  unslop@heydamir
  huashu-design@huashu-design
)

# Every other agent: the same skills from the same repos, via the open Agent Skills CLI (https://github.com/vercel-labs/skills).
SKILL_REPOS=(
  obra/superpowers
  https://github.com/anthropics/claude-plugins-official/tree/main/plugins/frontend-design
  https://github.com/anthropics/claude-plugins-official/tree/main/plugins/mcp-server-dev
  JuliusBrussee/caveman
  DietrichGebert/ponytail
  miqdadbadjuber/anti-slop
  hugohe3/ppt-master
  therealharpaljadeja/monskills
  helipodapp/mcp
  affaan-m/ECC
  cuellarfr/design-skills
  heydamir/unslop
  alchaincyf/huashu-design
)

# Agent detection: "skills-CLI-name:config dir that proves it is installed" (same checks the skills CLI uses).
CFG=${XDG_CONFIG_HOME:-$HOME/.config}
KNOWN_AGENTS=(
  "claude-code:$HOME/.claude"
  "codex:${CODEX_HOME:-$HOME/.codex}"
  "opencode:$CFG/opencode"
  "gemini-cli:$HOME/.gemini"
  "cursor:$HOME/.cursor"
  "github-copilot:$HOME/.copilot"
  "amp:$CFG/amp"
  "droid:$HOME/.factory"
  "cline:$HOME/.cline"
  "kilo:$HOME/.kilocode"
  "pi:$HOME/.pi/agent"
  "warp:$HOME/.warp"
  "zed:$CFG/zed"
  "windsurf:$HOME/.codeium/windsurf"
  "goose:$CFG/goose"
  "kiro-cli:$HOME/.kiro"
  "qwen-code:$HOME/.qwen"
  "roo:$HOME/.roo"
  "trae:$HOME/.trae"
)
# Agents that read the shared ~/.agents/skills folder themselves.
UNIVERSAL=" codex opencode gemini-cli cursor github-copilot amp droid cline kilo pi warp zed "
# graphify's own installer for agents that do not read ~/.agents/skills: "agent:graphify platform".
GRAPHIFY_NATIVE=(claude-code:claude kiro-cli:kiro trae:trae hermes-agent:hermes devin:devin codebuddy:codebuddy)

# --- Helpers ------------------------------------------------------------------------------------------------------

usage() {
  cat <<'EOF'
Usage: install.sh [--agents a,b] [--with-tokless] [--dry-run]
  --agents a,b   agents to install to, as skills CLI names (claude-code, codex, opencode, gemini-cli, cursor, ...).
                 Default: every agent detected on this machine.
  --with-tokless also install tokless, which rewires each agent's config to save tokens. Its full tool set includes
                 a local proxy that your agents' model traffic goes through. Off by default.
  --dry-run      print the commands without running them (same as DRY_RUN=1).
EOF
}
DRY_RUN=${DRY_RUN:-0}; AGENTS_ARG=""; TOKLESS=0
while [ $# -gt 0 ]; do
  case $1 in
    --agents) AGENTS_ARG=${2:-}; shift 2 ;;
    --agents=*) AGENTS_ARG=${1#*=}; shift ;;
    --with-tokless) TOKLESS=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1 (see --help)" >&2; exit 2 ;;
  esac
done

ok=(); failed=(); skipped=()
COLOR=0; [ -t 1 ] && COLOR=1  # checked here: inside $(c ...) stdout is a pipe, never a terminal
c() { [ $COLOR = 1 ] && printf '\033[%sm%s\033[0m' "$1" "$2" || printf '%s' "$2"; }
have() { command -v "$1" >/dev/null 2>&1; }
ERR=$(mktemp)
trap 'rm -f "$ERR"' EXIT

# run <label> <command...>: run one step, record the result, never abort the whole install.
run() {
  local label=$1; shift
  printf '%s %s\n' "$(c 36 '→')" "$label"
  if [ "$DRY_RUN" = 1 ]; then printf '    %s\n' "$*"; ok+=("$label"); return; fi
  if "$@" >/dev/null 2>"$ERR"; then
    ok+=("$label")
  else
    failed+=("$label"); tail -n 5 "$ERR" | sed 's/^/    /'
  fi
}
skip() { printf '%s %s (%s)\n' "$(c 33 '–')" "$1" "$2"; skipped+=("$1 — $2"); }

# --- Pick agents --------------------------------------------------------------------------------------------------

AGENTS=()
if [ -n "$AGENTS_ARG" ]; then
  IFS=', ' read -r -a AGENTS <<<"$AGENTS_ARG"
else
  for entry in "${KNOWN_AGENTS[@]}"; do
    [ -d "${entry#*:}" ] && AGENTS+=("${entry%%:*}")
  done
  have claude && [[ " ${AGENTS[*]} " != *" claude-code "* ]] && AGENTS=(claude-code "${AGENTS[@]}")
fi
if [ ${#AGENTS[@]} -eq 0 ]; then
  echo "No supported agent found. Pass one explicitly, e.g. --agents codex (see README for names)." >&2
  exit 1
fi
if ! have git; then
  echo "git not found. Install git first, then re-run." >&2
  exit 1
fi

CLAUDE=0; OTHERS=()
for a in "${AGENTS[@]}"; do
  if [ "$a" = claude-code ]; then CLAUDE=1; else OTHERS+=("$a"); fi
done
echo "Installing for: $(c 1 "${AGENTS[*]}")"

# --- 1. Claude Code plugins ---------------------------------------------------------------------------------------

echo "$(c 1 '1/3 Claude Code plugins')"
if [ $CLAUDE = 0 ]; then
  echo "  not selected"
elif ! have claude; then
  skip "Claude Code plugins" "needs the claude CLI: https://docs.claude.com/en/docs/claude-code/setup"
else
  for m in "${MARKETPLACES[@]}"; do run "marketplace $m" claude plugin marketplace add "$m"; done
  for p in "${PLUGINS[@]}"; do run "plugin $p" claude plugin install "$p" --scope user; done
fi

# --- 2. Same skills for every other agent -------------------------------------------------------------------------

echo "$(c 1 "2/3 Skills for ${OTHERS[*]:-other agents}")"
if [ ${#OTHERS[@]} -eq 0 ]; then
  echo "  no other agent selected"
elif ! have npx; then
  skip "skills for ${OTHERS[*]}" "needs Node.js (npx)"
else
  for r in "${SKILL_REPOS[@]}"; do
    run "skills ${r#https://github.com/}" npx -y skills add "$r" --skill '*' -g -y -a "${OTHERS[@]}"
  done
fi

# --- 3. Standalone skills (all selected agents) -------------------------------------------------------------------

echo "$(c 1 '3/3 Standalone skills')"
if have npx; then
  # shortcut: pinned to 91e1566, upstream HEAD has invalid SKILL.md YAML (duplicate "description" key, since 4ac7bc7);
  # switch to `npx skills add dickwu/apple-design-skill` once upstream is fixed.
  run "skill apple-design" sh -c 't=$(mktemp -d) && git clone -q https://github.com/dickwu/apple-design-skill "$t" \
    && git -C "$t" checkout -q 91e1566 && npx -y skills add "$t" -g -y -a "$@"; s=$?; rm -rf "$t"; exit $s' _ "${AGENTS[@]}"
  # impeccable: skill only, also in Claude Code. Its plugin adds a hook that runs a downloaded binary at session start,
  # after every file edit and at the end of each turn, outside the agent's permission prompts. See "Impeccable" in the README.
  run "skill impeccable"  npx -y skills add pbakaus/impeccable --skill impeccable -g -y -a "${AGENTS[@]}"
  run "skill find-skills" npx -y skills add vercel-labs/skills --skill find-skills -g -y -a "${AGENTS[@]}"
  run "skill playwright"  npx -y skills add openai/skills --skill playwright -g -y -a "${AGENTS[@]}"
else
  skip "apple-design, impeccable, find-skills, playwright" "needs Node.js (npx)"
fi

if have npm && have npx; then
  run "skill playwright-cli" sh -c 'npm install -g @playwright/cli@latest \
    && npx -y skills add microsoft/playwright-cli --skill playwright-cli -g -y -a "$@"' _ "${AGENTS[@]}"
else
  skip "playwright-cli" "needs Node.js (npm)"
fi

if have uv; then
  # Full paths: a fresh uv install may not be on PATH until a new shell.
  run "tool graphify" uv tool install --upgrade graphifyy
  GRAPHIFY="$(uv tool dir --bin)/graphify"
  # One shared copy for agents that read ~/.agents/skills; per-agent copies there would show up twice.
  universal=0
  for a in "${AGENTS[@]}"; do
    [[ $UNIVERSAL == *" $a "* ]] && universal=1 && continue
    platform=""
    for e in "${GRAPHIFY_NATIVE[@]}"; do [ "${e%%:*}" = "$a" ] && platform=${e#*:}; done
    if [ -n "$platform" ]; then run "skill graphify → $a" "$GRAPHIFY" install --platform "$platform"
    else skip "skill graphify → $a" "graphify has no installer for $a"; fi
  done
  [ $universal = 1 ] && run "skill graphify → ~/.agents/skills" "$GRAPHIFY" install --platform agents
  # Agent Reach links its skill into every agent it detects. Ships from GitHub releases only:
  # the PyPI package "agent-reach" is a different project.
  run "skill agent-reach" sh -c 'uv tool install --upgrade https://github.com/Panniantong/Agent-Reach/releases/latest/download/agent-reach.zip \
    && "$(uv tool dir --bin)/agent-reach" setup'
else
  skip "graphify, agent-reach" "needs uv: https://docs.astral.sh/uv/"
fi

# Only with --with-tokless: it changes how the agents run (config, hooks, a local proxy for model traffic).
# tokless wires token-saving tools (rtk, codegraph, context-mode, headroom, projectmem, rule blocks) into each
# agent's own config. Its agent ids differ from the skills CLI names; agents it does not know are skipped.
TOKLESS_IDS=(claude-code:claude codex:codex opencode:opencode cursor:cursor github-copilot:copilot amp:amp
  droid:droid cline:cline kilo:kilo pi:pi)
tk=()
if [ $TOKLESS = 1 ]; then
  for a in "${AGENTS[@]}"; do
    id=""
    for e in "${TOKLESS_IDS[@]}"; do [ "${e%%:*}" = "$a" ] && id=${e#*:}; done
    if [ -n "$id" ]; then tk+=("$id"); else skip "tokless → $a" "tokless does not support $a"; fi
  done
fi
if [ ${#tk[@]} -eq 0 ]; then
  :
elif ! have curl; then
  skip "tool tokless" "needs curl"
else
  # Not upstream's install.sh: it runs tokless on every detected agent, ignoring --agents.
  # Same download it does; a binary already present self-updates when it runs.
  # </dev/null: under `curl | bash`, stdin is this script; non-TTY also makes tokless take its default, the full tool set.
  run "tool tokless → $(IFS=,; echo "${tk[*]}")" sh -c 'bin=$(command -v tokless || echo "$HOME/.local/bin/tokless")
    if [ ! -x "$bin" ]; then
      case $(uname -s) in Linux) os=linux ;; Darwin) os=darwin ;; *) echo "tokless: unsupported OS" >&2; exit 1 ;; esac
      case $(uname -m) in x86_64|amd64) arch=x64 ;; arm64|aarch64) arch=arm64 ;; *) echo "tokless: unsupported CPU" >&2; exit 1 ;; esac
      mkdir -p "$HOME/.local/bin" && curl -fsSL -o "$bin.tmp" \
        "https://github.com/HoangP8/tokless/releases/latest/download/tokless-$os-$arch" \
        && chmod 0755 "$bin.tmp" && mv "$bin.tmp" "$bin" || { rm -f "$bin.tmp"; exit 1; }
    fi
    "$bin" --agents "$1" </dev/null' _ "$(IFS=,; echo "${tk[*]}")"
fi

# --- Summary ------------------------------------------------------------------------------------------------------

echo
echo "$(c 32 "✔ ${#ok[@]} done")  $(c 31 "✘ ${#failed[@]} failed")  $(c 33 "– ${#skipped[@]} skipped")"
for f in "${failed[@]}";  do echo "  failed:  $f"; done
for s in "${skipped[@]}"; do echo "  skipped: $s"; done
echo "Restart your agents to load the new skills. Full list: https://github.com/senarais/agent-skills/blob/main/SKILLS.md"
[ ${#failed[@]} -eq 0 ]
