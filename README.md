<a id="readme-top"></a>

<div align="center">

# agent-skills

**My whole AI agent skill setup, installed with one command, into any agent.**

500+ skills and slash commands from 19 open-source projects, for Claude Code, Codex, OpenCode, Gemini CLI, Cursor, GitHub Copilot and 50+ other agents. Nothing is copied here: every skill installs from its original source, so you always get upstream updates.

[![Agents](https://img.shields.io/badge/agents-Claude_Code_%7C_Codex_%7C_OpenCode_%7C_Gemini_%7C_50%2B-D97757?style=flat-square)](#supported-agents)
[![Skills](https://img.shields.io/badge/skills_%2B_commands-500%2B-2ea44f?style=flat-square)](SKILLS.md)
[![Platform](https://img.shields.io/badge/platform-macOS_%7C_Linux_%7C_WSL-555?style=flat-square)](#prerequisites)
[![License](https://img.shields.io/badge/license-MIT-blue?style=flat-square)](LICENSE)

[**Install**](#installation) · [**Full skill list**](SKILLS.md) · [**Sources**](#whats-inside) · [**Agents**](#supported-agents) · [**Report a problem**](https://github.com/senarais/agent-skills/issues)

<img src="assets/demo.gif" alt="Terminal recording: install.sh sets up Claude Code and Codex with 40 steps done and none failed, then lists 12 enabled Claude Code plugins and 421 Codex skills" width="820">

<sub>A real install into Claude Code and Codex on an empty home folder, sped up 8 times. It took 73 seconds.</sub>

</div>

<details>
<summary>Table of contents</summary>

1. [About](#about)
2. [Supported agents](#supported-agents)
3. [What's inside](#whats-inside)
4. [Getting started](#getting-started)
   - [Prerequisites](#prerequisites)
   - [Installation](#installation)
   - [Verify](#verify)
5. [Usage](#usage)
6. [Native integrations (optional)](#native-integrations-optional)
7. [Updating and uninstalling](#updating-and-uninstalling)
8. [Keeping this list current](#keeping-this-list-current)
9. [License](#license)
10. [Acknowledgments](#acknowledgments)

</details>

## About

Setting up a coding agent on a new laptop means hunting down a dozen marketplaces, plugins and skill installers again, once per agent. This repo turns that into one line.

- **One command, every agent.** [`install.sh`](install.sh) finds the agents on your machine and installs the full skill set into each one.
- **Native where it counts.** Claude Code gets the real plugins, with slash commands, subagents and hooks. Every other agent gets the same skills through the open [Agent Skills CLI](https://github.com/vercel-labs/skills).
- **Safe to re-run.** Every installer used here updates in place. One failed step never stops the rest; you get a summary at the end.
- **Always from the source.** No vendored copies, no stale forks.
- **Token saver is opt-in.** [tokless](#tokless-optional) routes your agents' model traffic through a local proxy, so it is off unless you ask for it.
- **Documented.** [`SKILLS.md`](SKILLS.md) lists every skill and command with what it does and a link to its source.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Supported agents

`install.sh` detects these agents by their config folder and installs to every one it finds:

| Agent | `--agents` name | Detected by | Skills go to |
|---|---|---|---|
| Claude Code | `claude-code` | `~/.claude` or `claude` on PATH | native plugins + `~/.claude/skills` |
| Codex | `codex` | `~/.codex` | `~/.agents/skills` |
| OpenCode | `opencode` | `~/.config/opencode` | `~/.agents/skills` |
| Gemini CLI | `gemini-cli` | `~/.gemini` | `~/.agents/skills` |
| Cursor | `cursor` | `~/.cursor` | `~/.agents/skills` |
| GitHub Copilot | `github-copilot` | `~/.copilot` | `~/.agents/skills` |
| Amp | `amp` | `~/.config/amp` | `~/.agents/skills` |
| Droid (Factory) | `droid` | `~/.factory` | `~/.agents/skills` |
| Cline | `cline` | `~/.cline` | `~/.agents/skills` |
| Kilo Code | `kilo` | `~/.kilocode` | `~/.agents/skills` |
| Pi | `pi` | `~/.pi/agent` | `~/.agents/skills` |
| Warp | `warp` | `~/.warp` | `~/.agents/skills` |
| Zed | `zed` | `~/.config/zed` | `~/.agents/skills` |
| Windsurf | `windsurf` | `~/.codeium/windsurf` | `~/.codeium/windsurf/skills` (links) |
| Goose | `goose` | `~/.config/goose` | `~/.config/goose/skills` (links) |
| Kiro CLI | `kiro-cli` | `~/.kiro` | `~/.kiro/skills` (links) |
| Qwen Code | `qwen-code` | `~/.qwen` | `~/.qwen/skills` (links) |
| Roo Code | `roo` | `~/.roo` | `~/.roo/skills` (links) |
| Trae | `trae` | `~/.trae` | `~/.trae/skills` (links) |

Any other agent the skills CLI supports works too: pass its name with `--agents`. See the [full list of 60+ agents](https://github.com/vercel-labs/skills/blob/main/docs/agents.md).

> [!NOTE]
> Agents in the `~/.agents/skills` rows read that shared folder themselves, so each skill is stored once for all of them. Agents marked *links* get a symlink to the same copy.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## What's inside

### Plugins

Claude Code installs these as plugins (`claude plugin install <plugin>@<marketplace>`). Every other agent gets their skills from the same repo through `npx skills add`.

| Plugin | What it gives you | Entries | Source | License |
|---|---|---:|---|---|
| **Superpowers** | Dev workflow skills: brainstorming, planning, TDD, systematic debugging, code review, subagent-driven development | 15 | [obra/superpowers](https://github.com/obra/superpowers) | MIT |
| **Frontend Design** | Distinctive UI design direction, avoids templated defaults | 1 | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/frontend-design) | Apache-2.0 |
| **MCP Server Dev** | Build MCP servers, MCP apps and MCPB bundles | 3 | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/mcp-server-dev) | Apache-2.0 |
| **gopls LSP** | Go language server for code intelligence (Claude Code only, no skills; needs `gopls`) | — | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/gopls-lsp) | Apache-2.0 |
| **Caveman** | Terse response modes that cut output tokens, plus commit, review and refactor helpers | 23 | [JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman) | Apache-2.0 |
| **Ponytail** | "Lazy senior dev" mode: smallest complete change, audits, debt ledger | 7 | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) | MIT |
| **Anti-Slop** | Filters generic AI output in code, UI, copy and mobile layouts | 7 | [miqdadbadjuber/anti-slop](https://github.com/miqdadbadjuber/anti-slop) | MIT |
| **PPT Master** | Generates editable native PowerPoint decks from documents or topics | 1 | [hugohe3/ppt-master](https://github.com/hugohe3/ppt-master) | MIT |
| **Monskills** | Building and deploying apps on the Monad blockchain | 11 | [therealharpaljadeja/monskills](https://github.com/therealharpaljadeja/monskills) | see repo |
| **Helipod** | Deploy apps, databases, domains, email and VPS on Helipod | 10 | [helipodapp/mcp](https://github.com/helipodapp/mcp) | MIT |
| **ECC** | Huge harness: language reviewers, build fixers, TDD, security, research, ops and 70+ subagents | 415 | [affaan-m/ECC](https://github.com/affaan-m/ECC) | MIT |
| **Design Skills** | UX research, critique, accessibility, journey maps, design systems, UX writing | 10 | [cuellarfr/design-skills](https://github.com/cuellarfr/design-skills) | MIT |
| **Unslop** | Turns AI-looking UI into a design with its own character: direction first, then spacing, color, icons, copy, type, layout and motion. By Damir Sokolovsky | 1 | [heydamir/unslop](https://github.com/heydamir/unslop) | CC BY 4.0 |
| **Huashu Design** | High-fidelity prototypes, landing pages, slides, animations and infographics, starting from three directions to pick from (instructions are in Chinese) | 1 | [alchaincyf/huashu-design](https://github.com/alchaincyf/huashu-design) | MIT, demo stickers PolyForm Shield |

*Entries* counts what Claude Code shows: skills plus slash commands. With the standalone skills below that makes 512: 509 on a fresh install on 27 December 2026, plus Unslop, Huashu Design and Impeccable, added on 2 January 2027. Upstream projects add and remove some over time. Other agents get the skills only (421 in Codex on the December install, before those three). Slash commands, subagents and hooks are Claude Code plugin features.

### Standalone skills

Installed into every selected agent.

| Skill | What it does | Installed with | Source | License |
|---|---|---|---|---|
| **apple-design** | UI/UX review grounded in Apple's Human Interface Guidelines | `git clone` + `npx skills add` (pinned, see note) | [dickwu/apple-design-skill](https://github.com/dickwu/apple-design-skill) | see repo |
| **impeccable** | Designs, critiques, audits and polishes frontends, with 20+ sub-commands | `npx skills add` (skill only, see [Impeccable](#impeccable-skill-only)) | [pbakaus/impeccable](https://github.com/pbakaus/impeccable) | Apache-2.0 |
| **find-skills** | Finds and installs more skills on request | `npx skills add` | [vercel-labs/skills](https://github.com/vercel-labs/skills) | MIT |
| **playwright** | Drives a real browser from the terminal | `npx skills add` | [openai/skills](https://github.com/openai/skills/tree/main/skills/.curated/playwright) | see repo |
| **playwright-cli** | Browser automation and Playwright tests via `playwright-cli` | `npm` + `npx skills add` | [microsoft/playwright-cli](https://github.com/microsoft/playwright-cli) | Apache-2.0 |
| **graphify** | Turns a codebase or folder into a queryable knowledge graph | `uv tool install graphifyy` + `graphify install` | [Graphify-Labs/graphify](https://github.com/Graphify-Labs/graphify) | Apache-2.0 |
| **agent-reach** | Read-only access to X, Reddit, YouTube, GitHub, Bilibili and more | `uv tool install` from GitHub release + `agent-reach setup` | [Panniantong/Agent-Reach](https://github.com/Panniantong/Agent-Reach) | MIT |

> [!NOTE]
> **Known upstream issues**
> - `apple-design` is pinned to commit [`91e1566`](https://github.com/dickwu/apple-design-skill/commit/91e1566). The latest upstream `SKILL.md` has a duplicate `description` key, and the skills CLI rejects it.
> - `monskills:wallet` installs only in Claude Code. Its upstream `SKILL.md` has YAML the skills CLI rejects, so other agents get the other 9 Monskills skills.
> - graphify has no installer for Windsurf, Goose, Qwen Code or Roo Code; those agents get every skill except graphify.

### Impeccable (skill only)

[Impeccable](https://github.com/pbakaus/impeccable) also ships as a Claude Code plugin with a design hook. `install.sh` installs the skill without that hook, because the hook runs on its own at session start, after every file edit and at the end of each turn, outside the agent's permission prompts.

What the skill itself does on your machine:

- **Engine download.** The first time the agent uses it, the skill's launcher downloads a binary from Impeccable's GitHub releases to `~/.impeccable/bin` and checks it against the checksums shipped with the skill. Without the binary, the skill falls back to its written guidance.
- **Visual directions.** For a new design it fetches a set of directions from impeccable.style. Impeccable's README says it asks once before anything is fetched or sent. If you agree to share, it also records anonymously which directions were shown and which one you picked.
- **Update check.** It also looks for a new version once a day.
- **Turning it off.** `npx impeccable telemetry off` or `DO_NOT_TRACK=1` stops the sharing, `IMPECCABLE_NO_UPDATE_CHECK=1` stops the update check, and `IMPECCABLE_OFFLINE=1` stops all of its network use.

To add the hook, run `npx impeccable install` and accept it when asked.

### Tokless (optional)

[tokless](https://github.com/HoangP8/tokless) (MIT) is a CLI, not a skill. It wires token-saving tools into each agent's own config: [rtk](https://github.com/rtk-ai/rtk), [codegraph](https://github.com/colbymchenry/codegraph), [context-mode](https://github.com/mksglu/context-mode), [headroom](https://github.com/headroomlabs-ai/headroom), [projectmem](https://github.com/riponcm/projectmem) and the principles, caveman and ponytail rule blocks.

It is **not installed by default**, because it changes how your agents run. Add `--with-tokless` to include it:

```sh
curl -fsSL https://raw.githubusercontent.com/senarais/agent-skills/main/install.sh | bash -s -- --with-tokless
```

That downloads the latest release to `~/.local/bin/tokless` and runs `tokless --agents <selected>` with its default full tool set.

It supports Claude Code, Codex, OpenCode, Cursor, GitHub Copilot, Amp, Droid, Cline, Kilo Code and Pi. Other selected agents are skipped for tokless only.

> [!IMPORTANT]
> That full set includes headroom, a local proxy (`127.0.0.1:8787`) that your agents' model traffic goes through, started at login. Turn it off with `tokless proxy down` and `tokless proxy autostart off`. To keep only some tools, run `tokless --tools rtk,codegraph,context-mode` (any subset of `rtk,caveman,ponytail,principles,codegraph,context-mode,headroom,projectmem`).

### Included with Claude Code (no install)

These come with Claude Code or with your claude.ai account. `install.sh` does not touch them.

- **Built into Claude Code:** `/code-review`, `/simplify`, `/security-review`, `/init`, `/loop`, `/schedule`, `/claude-api`, `/run`, `/update-config`, `/keybindings-help`, `/fewer-permission-prompts`, `dataviz`, `artifact-design` and more.
- **Synced from your claude.ai account** (`anthropic-skills:*`): `docx`, `pdf`, `pptx`, `xlsx`, `skill-creator`, `deep-research`, `docs`, `google-workspace` and more. Public versions of the document skills live in [anthropics/skills](https://github.com/anthropics/skills); add them to any agent with `npx skills add anthropics/skills -g`.

👉 **Every skill and command, with descriptions: [SKILLS.md](SKILLS.md)**

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Getting started

### Prerequisites

| Tool | Needed for | Install |
|---|---|---|
| [git](https://git-scm.com/downloads) | everything | your package manager |
| [Node.js](https://nodejs.org/) 18+ | every agent except Claude Code; apple-design, impeccable, find-skills, playwright, playwright-cli | [nodejs.org](https://nodejs.org/) or `nvm` |
| [Claude Code](https://docs.claude.com/en/docs/claude-code/setup) | Claude Code plugins | `curl -fsSL https://claude.ai/install.sh \| bash` |
| [uv](https://docs.astral.sh/uv/) | graphify, agent-reach | `curl -LsSf https://astral.sh/uv/install.sh \| sh` |
| [curl](https://curl.se/) | the one-line install; tokless, if you add it (it installs the Node.js and uv its tools need) | your package manager |

Only git is always required. If a tool is missing, the steps that need it are skipped and listed at the end.

Works on macOS, Linux and Windows via [WSL](https://learn.microsoft.com/windows/wsl/install).

### Installation

Install into every agent on this machine:

```sh
curl -fsSL https://raw.githubusercontent.com/senarais/agent-skills/main/install.sh | bash
```

Install into specific agents only:

```sh
curl -fsSL https://raw.githubusercontent.com/senarais/agent-skills/main/install.sh | bash -s -- --agents codex,opencode
```

Prefer to read the script first? Clone and run it locally:

```sh
git clone https://github.com/senarais/agent-skills.git
cd agent-skills
./install.sh --dry-run   # show the detected agents and every command, change nothing
./install.sh             # install
```

| Option | What it does |
|---|---|
| `--agents a,b` | Install to these agents only, using the names in [Supported agents](#supported-agents). Default: every detected agent. |
| `--with-tokless` | Also install [tokless](#tokless-optional). Off by default. |
| `--dry-run` | Print the commands without running them. `DRY_RUN=1` does the same. |
| `-h`, `--help` | Show usage. |

Then **restart your agents** so they load the new skills.

> [!TIP]
> In Claude Code, Ponytail and ECC have optional settings. Set them with `/plugin configure ponytail@ponytail` or `/plugin configure ecc@ecc`.

### Verify

```sh
claude plugin list          # Claude Code: 14 plugins, all enabled
npx skills ls -g            # every other agent: skills in ~/.agents/skills and the agents linked to them
tokless doctor              # only if you used --with-tokless: what is wired into each agent
```

Inside an agent, type `/` (or `$` in Codex) to browse the installed skills.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Usage

Most skills load on their own when the task fits. You can also call one by name.

**Claude Code** uses `/<plugin>:<skill>` for plugin skills and `/<skill>` for standalone ones:

```text
/superpowers:brainstorming        plan a feature before writing code
/ecc:code-review                  review the current diff
/caveman:caveman                  switch to terse replies
/ponytail:ponytail-audit          audit the whole repo
/design-skills:design-critique    critique a screen or mockup
/unslop:unslop                    give an AI-looking UI its own character
/impeccable audit                 check a page for design problems
/graphify .                       build a knowledge graph of this folder
```

**Other agents** get the same skills without the plugin prefix: `/brainstorming`, `/caveman`, `/ponytail-audit`, `/design-critique`. In Codex, call skills with `$` instead of `/`, for example `$brainstorming`. Agents without a skill menu load them when you describe the task.

See [SKILLS.md](SKILLS.md) for the full list.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Native integrations (optional)

Some projects ship more than skills for other agents: always-on modes, session hooks and commands. `install.sh` does not install these, because each one also bundles the same skills and they would show up twice. If you want one, install it from the project's own docs, then remove the duplicate skills with `npx skills remove <name> -g`.

| Project | Codex | OpenCode | Gemini CLI | Docs |
|---|---|---|---|---|
| Caveman | `npx -y github:JuliusBrussee/caveman -- --only codex` | `npx -y github:JuliusBrussee/caveman -- --only opencode` | `gemini extensions install https://github.com/JuliusBrussee/caveman` | [INSTALL.md](https://github.com/JuliusBrussee/caveman/blob/main/INSTALL.md) |
| Ponytail | `codex plugin marketplace add DietrichGebert/ponytail`, then `codex plugin add ponytail@ponytail` | `opencode plugin add @dietrichgebert/ponytail` | `gemini extensions install https://github.com/DietrichGebert/ponytail` | [INSTALL.md](https://github.com/DietrichGebert/ponytail/blob/main/INSTALL.md) |
| Superpowers | `/plugins` in Codex, search *superpowers* | [OpenCode guide](https://github.com/obra/superpowers/blob/main/docs/README.opencode.md) | `gemini extensions install https://github.com/obra/superpowers` | [README](https://github.com/obra/superpowers#installation) |

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Updating and uninstalling

**Update everything:** re-run the install command. Every installer it uses updates in place.

**Update parts:**

```sh
claude plugin marketplace update   # Claude Code plugins
npx skills update -g               # skills in every other agent
```

**Remove things:**

```sh
claude plugin uninstall ecc@ecc            # one Claude Code plugin
npx skills remove -g --skill brainstorming # one skill from every other agent
npx skills remove -g --all                 # every skill installed with the skills CLI
```

graphify and agent-reach also install a CLI, and impeccable keeps its engine in `~/.impeccable`. Remove the first two with `graphify uninstall` and `uv tool uninstall graphifyy agent-reach`, and delete that folder for the third.

If you installed tokless, with `--with-tokless` or with an older version of `install.sh` that included it, `tokless uninstall` removes its wiring and the tools it installed. Update it alone with `tokless update`; re-running `install.sh` without `--with-tokless` leaves it as it is.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Keeping this list current

[`SKILLS.md`](SKILLS.md) is generated from the Claude Code install on the machine that runs the script:

```sh
python3 scripts/catalog.py
```

To add a new source:

1. In [`install.sh`](install.sh), add its marketplace and plugin to `MARKETPLACES` and `PLUGINS` (Claude Code) and its repo to `SKILL_REPOS` (every other agent). For a standalone skill, add a `run` line.
2. Add it to the `PLUGINS` or `STANDALONE` map in [`scripts/catalog.py`](scripts/catalog.py).
3. Install it, run `python3 scripts/catalog.py`, and update the tables in this README.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## License

The scripts and docs in this repo are MIT licensed. See [`LICENSE`](LICENSE).

Every plugin and skill belongs to its authors and keeps its own license. Check the source repo before you reuse one.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Acknowledgments

Thanks to the authors of every project listed above, and to:

- [vercel-labs/skills](https://github.com/vercel-labs/skills) for the open Agent Skills CLI that makes the multi-agent install possible
- [Claude Code plugin docs](https://docs.claude.com/en/docs/claude-code/plugins) and [Agent Skills docs](https://docs.claude.com/en/docs/agents-and-tools/agent-skills/overview)
- [Best-README-Template](https://github.com/othneildrew/Best-README-Template) for the README structure
- [Shields.io](https://shields.io) for the badges

<p align="right">(<a href="#readme-top">back to top</a>)</p>
