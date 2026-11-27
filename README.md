<a id="readme-top"></a>

<div align="center">

# agent-skills

**My whole Claude Code skill setup, installed with one command.**

500+ skills and slash commands from 16 open-source projects. Nothing is copied here: every item installs from its original source, so you always get upstream updates.

[![Claude Code](https://img.shields.io/badge/Claude_Code-plugins_%26_skills-D97757?style=flat-square)](https://docs.claude.com/en/docs/claude-code/overview)
[![Entries](https://img.shields.io/badge/skills_%2B_commands-506-2ea44f?style=flat-square)](SKILLS.md)
[![Platform](https://img.shields.io/badge/platform-macOS_%7C_Linux_%7C_WSL-555?style=flat-square)](#prerequisites)
[![License](https://img.shields.io/badge/license-MIT-blue?style=flat-square)](LICENSE)

[**Install**](#installation) · [**Full skill list**](SKILLS.md) · [**Sources**](#whats-inside) · [**Report a problem**](https://github.com/senarais/agent-skills/issues)

</div>

<details>
<summary>Table of contents</summary>

1. [About](#about)
2. [What's inside](#whats-inside)
3. [Getting started](#getting-started)
   - [Prerequisites](#prerequisites)
   - [Installation](#installation)
   - [Verify](#verify)
4. [Usage](#usage)
5. [Updating and uninstalling](#updating-and-uninstalling)
6. [Keeping this list current](#keeping-this-list-current)
7. [License](#license)
8. [Acknowledgments](#acknowledgments)

</details>

## About

Setting up Claude Code on a new laptop means hunting down a dozen marketplaces, plugins and skill installers again. This repo turns that into one line.

- **One command.** [`install.sh`](install.sh) adds 9 plugin marketplaces, installs 12 plugins and 6 standalone skills.
- **Safe to re-run.** Items already installed are skipped. One failed step never stops the rest; you get a summary at the end.
- **Always from the source.** Plugins come from their official marketplaces, standalone skills from their authors' own installers. No vendored copies, no stale forks.
- **Documented.** [`SKILLS.md`](SKILLS.md) lists every skill and command with what it does and a link to its source.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## What's inside

### Plugins

Installed with `claude plugin install <plugin>@<marketplace> --scope user`.

| Plugin | What it gives you | Entries | Source | License |
|---|---|---:|---|---|
| **Superpowers** | Dev workflow skills: brainstorming, planning, TDD, systematic debugging, code review, subagent-driven development | 15 | [obra/superpowers](https://github.com/obra/superpowers) | MIT |
| **Frontend Design** | Distinctive UI design direction, avoids templated defaults | 1 | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/frontend-design) | Apache-2.0 |
| **MCP Server Dev** | Build MCP servers, MCP apps and MCPB bundles | 3 | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/mcp-server-dev) | Apache-2.0 |
| **gopls LSP** | Go language server for code intelligence (no skills; needs `gopls`) | — | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/gopls-lsp) | Apache-2.0 |
| **Caveman** | Terse response modes that cut output tokens, plus commit, review and refactor helpers | 23 | [JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman) | Apache-2.0 |
| **Ponytail** | "Lazy senior dev" mode: smallest complete change, audits, debt ledger | 6 | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) | MIT |
| **Anti-Slop** | Filters generic AI output in code, UI, copy and mobile layouts | 6 | [miqdadbadjuber/anti-slop](https://github.com/miqdadbadjuber/anti-slop) | MIT |
| **PPT Master** | Generates editable native PowerPoint decks from documents or topics | 1 | [hugohe3/ppt-master](https://github.com/hugohe3/ppt-master) | MIT |
| **Monskills** | Building and deploying apps on the Monad blockchain | 11 | [therealharpaljadeja/monskills](https://github.com/therealharpaljadeja/monskills) | see repo |
| **Helipod** | Deploy apps, databases, domains, email and VPS on Helipod | 10 | [helipodapp/mcp](https://github.com/helipodapp/mcp) | MIT |
| **ECC** | Huge harness: language reviewers, build fixers, TDD, security, research, ops and 70+ subagents | 414 | [affaan-m/ECC](https://github.com/affaan-m/ECC) | MIT |
| **Design Skills** | UX research, critique, accessibility, journey maps, design systems, UX writing | 10 | [cuellarfr/design-skills](https://github.com/cuellarfr/design-skills) | MIT |

### Standalone skills

Installed into `~/.claude/skills/` by each project's own installer.

| Skill | What it does | Installed with | Source | License |
|---|---|---|---|---|
| **apple-design** | UI/UX review grounded in Apple's Human Interface Guidelines | `git clone` (pinned, see note) | [dickwu/apple-design-skill](https://github.com/dickwu/apple-design-skill) | see repo |
| **find-skills** | Finds and installs more skills on request | `npx skills add` | [vercel-labs/skills](https://github.com/vercel-labs/skills) | MIT |
| **playwright** | Drives a real browser from the terminal | `npx skills add` | [openai/skills](https://github.com/openai/skills/tree/main/skills/.curated/playwright) | see repo |
| **playwright-cli** | Browser automation and Playwright tests via `playwright-cli` | `npm` + `playwright-cli install --skills` | [microsoft/playwright-cli](https://github.com/microsoft/playwright-cli) | Apache-2.0 |
| **graphify** | Turns a codebase or folder into a queryable knowledge graph | `uv tool install graphifyy` | [Graphify-Labs/graphify](https://github.com/Graphify-Labs/graphify) | Apache-2.0 |
| **agent-reach** | Read-only access to X, Reddit, YouTube, GitHub, Bilibili and more | `uv tool install` from GitHub release | [Panniantong/Agent-Reach](https://github.com/Panniantong/Agent-Reach) | MIT |

> [!NOTE]
> `apple-design` is pinned to commit [`91e1566`](https://github.com/dickwu/apple-design-skill/commit/91e1566). The latest upstream `SKILL.md` has a duplicate `description` key, and the skills CLI rejects it.

### Included with Claude Code (no install)

These come with Claude Code or with your claude.ai account. `install.sh` does not touch them.

- **Built into Claude Code:** `/code-review`, `/simplify`, `/security-review`, `/init`, `/loop`, `/schedule`, `/claude-api`, `/run`, `/update-config`, `/keybindings-help`, `/fewer-permission-prompts`, `dataviz`, `artifact-design` and more.
- **Synced from your claude.ai account** (`anthropic-skills:*`): `docx`, `pdf`, `pptx`, `xlsx`, `skill-creator`, `deep-research`, `docs`, `google-workspace` and more. Public versions of the document skills live in [anthropics/skills](https://github.com/anthropics/skills).

👉 **Every skill and command, with descriptions: [SKILLS.md](SKILLS.md)**

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Getting started

### Prerequisites

| Tool | Needed for | Install |
|---|---|---|
| [Claude Code](https://docs.claude.com/en/docs/claude-code/setup) | everything | `curl -fsSL https://claude.ai/install.sh \| bash` |
| [git](https://git-scm.com/downloads) | marketplaces, apple-design | your package manager |
| [Node.js](https://nodejs.org/) 18+ | find-skills, playwright, playwright-cli | [nodejs.org](https://nodejs.org/) or `nvm` |
| [uv](https://docs.astral.sh/uv/) | graphify, agent-reach | `curl -LsSf https://astral.sh/uv/install.sh \| sh` |

Only Claude Code and git are required. If Node.js or uv is missing, the steps that need it are skipped and listed at the end.

Works on macOS, Linux and Windows via [WSL](https://learn.microsoft.com/windows/wsl/install).

### Installation

Run one command:

```sh
curl -fsSL https://raw.githubusercontent.com/senarais/agent-skills/main/install.sh | bash
```

Prefer to read the script first? Clone and run it locally:

```sh
git clone https://github.com/senarais/agent-skills.git
cd agent-skills
DRY_RUN=1 ./install.sh   # print every command, change nothing
./install.sh             # install
```

Then **restart Claude Code** so it loads the new plugins and skills.

> [!TIP]
> Ponytail and ECC have optional settings. Set them with `/plugin configure ponytail@ponytail` or `/plugin configure ecc@ecc` inside Claude Code.

### Verify

```sh
claude plugin list          # 12 plugins, all enabled
ls ~/.claude/skills         # agent-reach, apple-design, find-skills, graphify, playwright, playwright-cli
```

Inside Claude Code, type `/` to browse every skill and command.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Usage

Most skills load on their own when the task fits. You can also call any of them by name:

```text
/superpowers:brainstorming        plan a feature before writing code
/ecc:code-review                  review the current diff
/caveman:caveman                  switch to terse replies
/ponytail:ponytail-audit          audit the whole repo
/design-skills:design-critique    critique a screen or mockup
/graphify .                       build a knowledge graph of this folder
```

Plugin skills use the form `/<plugin>:<skill>`. Standalone skills use `/<skill>`. See [SKILLS.md](SKILLS.md) for the full list.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Updating and uninstalling

**Update everything:** re-run the install command. Plugins and skills move to their latest versions. You can also update plugins only:

```sh
claude plugin marketplace update   # refresh all marketplaces
```

**Remove one plugin:**

```sh
claude plugin uninstall ecc@ecc
```

**Remove a standalone skill:** delete its folder, for example `rm -rf ~/.claude/skills/graphify`. For graphify and agent-reach, also run `graphify uninstall` or `uv tool uninstall agent-reach` to remove the CLI.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Keeping this list current

[`SKILLS.md`](SKILLS.md) is generated from the skills installed on the machine that runs the script:

```sh
python3 scripts/catalog.py
```

To add a new source:

1. Add its marketplace and plugin to the `MARKETPLACES` and `PLUGINS` arrays in [`install.sh`](install.sh), or add a `run` line for a standalone skill.
2. Add it to the `PLUGINS` or `STANDALONE` map in [`scripts/catalog.py`](scripts/catalog.py).
3. Install it, run `python3 scripts/catalog.py`, and update the tables in this README.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## License

The scripts and docs in this repo are MIT licensed. See [`LICENSE`](LICENSE).

Every plugin and skill belongs to its authors and keeps its own license. Check the source repo before you reuse one.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Acknowledgments

Thanks to the authors of every project listed above, and to:

- [Claude Code plugin docs](https://docs.claude.com/en/docs/claude-code/plugins) and [Agent Skills docs](https://docs.claude.com/en/docs/agents-and-tools/agent-skills/overview)
- [vercel-labs/skills](https://github.com/vercel-labs/skills) for the `npx skills` installer
- [Best-README-Template](https://github.com/othneildrew/Best-README-Template) for the README structure
- [Shields.io](https://shields.io) for the badges

<p align="right">(<a href="#readme-top">back to top</a>)</p>
