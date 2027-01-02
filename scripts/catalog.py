#!/usr/bin/env python3
"""Generate SKILLS.md from the skills installed on this machine.

Reads Claude Code's plugin registry (~/.claude/plugins/installed_plugins.json),
standalone skills (~/.claude/skills), and claude.ai-synced skills, then writes
a catalog with each skill's name, slash command, description and source.

Usage: python3 scripts/catalog.py [output]   (default: SKILLS.md)
"""
import glob
import json
import os
import re
import sys

HOME = os.path.expanduser("~")
CLAUDE = os.path.join(HOME, ".claude")

# Plugin id -> (display name, upstream repo URL). Order = order in SKILLS.md.
PLUGINS = {
    "superpowers@claude-plugins-official": ("Superpowers", "https://github.com/obra/superpowers"),
    "frontend-design@claude-plugins-official": ("Frontend Design", "https://github.com/anthropics/claude-plugins-official/tree/main/plugins/frontend-design"),
    "mcp-server-dev@claude-plugins-official": ("MCP Server Dev", "https://github.com/anthropics/claude-plugins-official/tree/main/plugins/mcp-server-dev"),
    "caveman@caveman": ("Caveman", "https://github.com/JuliusBrussee/caveman"),
    "ponytail@ponytail": ("Ponytail", "https://github.com/DietrichGebert/ponytail"),
    "antislop@anti-slop": ("Anti-Slop", "https://github.com/miqdadbadjuber/anti-slop"),
    "ppt-master@ppt-master": ("PPT Master", "https://github.com/hugohe3/ppt-master"),
    "monskills@monskills": ("Monskills (Monad)", "https://github.com/therealharpaljadeja/monskills"),
    "helipod@mcp": ("Helipod", "https://github.com/helipodapp/mcp"),
    "ecc@ecc": ("ECC (Everything Claude Code)", "https://github.com/affaan-m/ECC"),
    "design-skills@design-skills": ("Design Skills", "https://github.com/cuellarfr/design-skills"),
    "unslop@heydamir": ("Unslop", "https://github.com/heydamir/unslop"),
    "huashu-design@huashu-design": ("Huashu Design", "https://github.com/alchaincyf/huashu-design"),
}

# Standalone skill dir name -> upstream URL.
STANDALONE = {
    "agent-reach": "https://github.com/Panniantong/Agent-Reach",
    "apple-design": "https://github.com/dickwu/apple-design-skill",
    "find-skills": "https://github.com/vercel-labs/skills/tree/main/skills/find-skills",
    "graphify": "https://github.com/Graphify-Labs/graphify",
    "impeccable": "https://github.com/pbakaus/impeccable",
    "playwright": "https://github.com/openai/skills/tree/main/skills/.curated/playwright",
    "playwright-cli": "https://github.com/microsoft/playwright-cli",
}

SYNCED_DESIGN = glob.glob(os.path.join(CLAUDE, "plugins", "synced", "*", "*", ".claude-plugin", "plugin.json"))


def frontmatter(path):
    """Return (name, description) from a SKILL.md / command .md YAML header."""
    with open(path, encoding="utf-8", errors="replace") as f:
        text = f.read()
    m = re.match(r"---\s*\n(.*?)\n---", text, re.S)
    if not m:
        return None, ""
    lines = m.group(1).splitlines()
    out = {}
    for i, line in enumerate(lines):
        kv = re.match(r"^(name|description):\s*(.*)$", line)
        if not kv:
            continue
        key, val = kv.groups()
        if val in (">", "|", ">-", "|-", ""):  # block scalar: gather indented lines
            block = []
            for nxt in lines[i + 1:]:
                if nxt and not nxt[0].isspace():
                    break
                block.append(nxt.strip())
            val = " ".join(b for b in block if b)
        out[key] = val.strip().strip('"').strip("'")
    return out.get("name"), out.get("description", "")


def short(desc, limit=180):
    desc = re.sub(r"\s+", " ", desc).replace("|", "\\|")
    if len(desc) <= limit:
        return desc
    cut = desc[:limit]
    return cut[: cut.rfind(" ")] + " …"


def plugin_entries(install_path, prefix):
    """Skills and commands a plugin exposes, as Claude Code lists them."""
    pj = os.path.join(install_path, ".claude-plugin", "plugin.json")
    cfg = json.load(open(pj)) if os.path.exists(pj) else {}
    skill_dirs = cfg.get("skills", ["./skills/"])
    if isinstance(skill_dirs, str):
        skill_dirs = [skill_dirs]
    rows = {}
    for d in skill_dirs:
        base = os.path.normpath(os.path.join(install_path, d))
        files = [os.path.join(base, "SKILL.md")] if os.path.exists(os.path.join(base, "SKILL.md")) \
            else glob.glob(os.path.join(base, "*", "SKILL.md"))
        for f in files:
            name, desc = frontmatter(f)
            name = name or os.path.basename(os.path.dirname(f))
            user_only = "disable-model-invocation: true" in open(f, encoding="utf-8", errors="replace").read()
            rows[name] = ("command" if user_only else "skill", desc)
    for f in glob.glob(os.path.join(install_path, "commands", "*.md")):
        name = os.path.splitext(os.path.basename(f))[0]
        rows.setdefault(name, ("command", frontmatter(f)[1]))
    return [(f"/{prefix}:{n}", t, d) for n, (t, d) in sorted(rows.items())]


def table(rows):
    lines = ["| Invoke | Type | What it does |", "|---|---|---|"]
    lines += [f"| `{inv}` | {typ} | {short(desc) or '—'} |" for inv, typ, desc in rows]
    return "\n".join(lines)


def main():
    out_path = sys.argv[1] if len(sys.argv) > 1 else "SKILLS.md"
    registry = json.load(open(os.path.join(CLAUDE, "plugins", "installed_plugins.json")))["plugins"]
    parts, toc, total = [], [], 0

    for pid, (title, url) in PLUGINS.items():
        if pid not in registry:
            if pid.startswith("design-skills@") and SYNCED_DESIGN:
                continue  # listed below from the claude.ai-synced copy
            print(f"warning: {pid} not installed, skipped", file=sys.stderr)
            continue
        rec = registry[pid][0]
        rows = plugin_entries(rec["installPath"], pid.split("@")[0])
        total += len(rows)
        anchor = re.sub(r"[^a-z0-9 -]", "", title.lower()).replace(" ", "-")
        toc.append(f"- [{title}](#{anchor}) — {len(rows)}")
        body = table(rows)
        if len(rows) > 40:
            body = f"<details>\n<summary>Show all {len(rows)} entries</summary>\n\n{body}\n\n</details>"
        parts.append(f"## {title}\n\nPlugin `{pid}` · v{rec['version']} · [source]({url})\n\n{body}")

    # design-skills can also come from a claude.ai account: then it is synced, not in the registry.
    for d in SYNCED_DESIGN if "design-skills@design-skills" not in registry else []:
        meta = json.load(open(d))
        rows = plugin_entries(os.path.dirname(os.path.dirname(d)), meta["name"])
        total += len(rows)
        toc.append(f"- [Design Skills](#design-skills) — {len(rows)}")
        parts.append(f"## Design Skills\n\nPlugin `{meta['name']}@{meta['name']}` · v{meta['version']} · "
                     f"[source]({meta['repository']})\n\n{table(rows)}")

    rows = []
    for name, url in STANDALONE.items():
        f = os.path.join(CLAUDE, "skills", name, "SKILL.md")
        if not os.path.exists(f):
            print(f"warning: standalone skill {name} missing, skipped", file=sys.stderr)
            continue
        rows.append((f"/{name}", f"[source]({url})", frontmatter(f)[1]))
    total += len(rows)
    toc.append(f"- [Standalone skills](#standalone-skills) — {len(rows)}")
    parts.append("## Standalone skills\n\nInstalled into `~/.claude/skills/` by their own installers.\n\n"
                 + table(rows).replace("| Type |", "| Source |"))

    # tokless ships no SKILL.md: it wires tools into each agent's config, so it is listed but not counted.
    toc.append("- [Tokless](#tokless) — optional CLI, not counted")
    parts.append("## Tokless\n\nOptional: only installed with `install.sh --with-tokless`. CLI from [HoangP8/tokless](https://github.com/HoangP8/tokless). Wires token-saving "
                 "tools into each agent's own config: [rtk](https://github.com/rtk-ai/rtk) (compresses command "
                 "output), [codegraph](https://github.com/colbymchenry/codegraph) (`codegraph_explore`), "
                 "[context-mode](https://github.com/mksglu/context-mode) (`ctx_*` sandbox tools), "
                 "[headroom](https://github.com/headroomlabs-ai/headroom) (local prompt-compressing proxy), "
                 "[projectmem](https://github.com/riponcm/projectmem) (per-project memory) and the principles, "
                 "caveman and ponytail rule blocks. They run on their own once wired.\n\n"
                 "| Command | What it does |\n|---|---|\n"
                 "| `tokless` | Install and wire everything; safe to re-run |\n"
                 "| `tokless doctor` | Show what is wired and warn about anything broken |\n"
                 "| `tokless index` | Build the codegraph index for the current project |\n"
                 "| `tokless proxy up \\| down \\| status` | Manage the headroom proxy |\n"
                 "| `tokless update` | Update the CLI and its tools |\n"
                 "| `tokless uninstall` | Remove all wiring and the tools tokless installed |")

    synced = glob.glob(os.path.join(CLAUDE, "skills", "synced", "*", "*", "SKILL.md"))
    rows = sorted((f"/anthropic-skills:{frontmatter(f)[0] or os.path.basename(os.path.dirname(f))}",
                   "account", frontmatter(f)[1]) for f in synced)
    toc.append(f"- [Anthropic account skills](#anthropic-account-skills) — {len(rows)} (no install)")
    parts.append("## Anthropic account skills\n\nSynced automatically from your claude.ai account when you log in "
                 "to Claude Code. Not installed by `install.sh`. Public versions of `docx`, `pdf`, `pptx`, `xlsx` "
                 "and `skill-creator` live in [anthropics/skills](https://github.com/anthropics/skills).\n\n"
                 + table(rows))

    doc = (f"# Skills Catalog\n\nEvery skill and slash command this setup provides, generated by "
           f"[`scripts/catalog.py`](scripts/catalog.py). **{total}** entries installable via `install.sh`.\n\n"
           f"Type `skill` = model-invoked skill (the agent loads it when relevant). Type `command` = slash command "
           f"you run by hand.\n\n"
           f"**Calling a skill.** In Claude Code use the `/plugin:name` shown. Every other agent gets plugin skills "
           f"without the plugin prefix, in `~/.agents/skills/<name>`: call `/name` where the agent supports slash "
           f"skills, `$name` in Codex, or just describe the task. `command` entries are Claude Code only. "
           f"`monskills:wallet` is Claude Code only too: its upstream `SKILL.md` has YAML the skills CLI rejects.\n\n"
           + "\n".join(toc) + "\n\n" + "\n\n".join(parts) + "\n")
    with open(out_path, "w", encoding="utf-8") as f:
        f.write(doc)
    print(f"wrote {out_path}: {total} installable entries")


if __name__ == "__main__":
    main()
