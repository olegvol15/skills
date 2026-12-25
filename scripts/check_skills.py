"""Checks every skills/<name>/SKILL.md against the Agent Skills rules and the
claude.ai upload limits, plus this repo's third-party rule. Stdlib only."""

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
KEYS = {"name", "description", "license", "compatibility", "metadata", "allowed-tools"}
AGENTS = {"claude", "codex", "agy"}
NAME = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")

errors = []


def err(path, msg):
    errors.append(f"{path.relative_to(ROOT)}: {msg}")


def unquote(v):
    v = v.strip()
    if len(v) >= 2 and v[0] == v[-1] and v[0] in "\"'":
        return v[1:-1]
    return v


def frontmatter(path, text):
    """Top-level key: value pairs, and metadata's indented key: value pairs."""
    lines = text.split("\n")
    if lines[0] != "---" or "---" not in lines[1:]:
        err(path, "no frontmatter (--- lines) at the top")
        return None, None
    end = lines.index("---", 1)
    top, meta, in_meta = {}, {}, False
    for line in lines[1:end]:
        if not line.strip():
            continue
        if line.startswith(" "):
            if not in_meta:
                err(path, f"unexpected indented line: {line.strip()}")
                continue
            k, sep, v = line.strip().partition(":")
            if not sep:
                err(path, f"metadata line without a key: {line.strip()}")
                continue
            meta[k.strip()] = unquote(v)
            continue
        k, sep, v = line.partition(":")
        if not sep:
            err(path, f"line without a key: {line}")
            continue
        k = k.strip()
        in_meta = k == "metadata"
        if in_meta and v.strip():
            err(path, "metadata must be a block of key: value lines")
        top[k] = unquote(v)
    return top, meta


third_party = (ROOT / "THIRD_PARTY.md").read_text() if (ROOT / "THIRD_PARTY.md").exists() else ""

skills = sorted(p for p in (ROOT / "skills").iterdir() if p.is_dir())
if not skills:
    errors.append("skills/: no skills")

for skill in skills:
    md = skill / "SKILL.md"
    if not md.is_file():
        err(skill, "no SKILL.md")
        continue
    text = md.read_text()
    top, meta = frontmatter(md, text)
    if top is None:
        continue
    for k in sorted(set(top) - KEYS):
        err(md, f"'{k}' isn't a standard frontmatter key (put it under metadata)")
    name = top.get("name", "")
    if name != skill.name:
        err(md, f"name '{name}' must match the folder '{skill.name}'")
    if not NAME.match(name) or len(name) > 64:
        err(md, "name: lowercase letters, digits and single hyphens, at most 64 characters")
    desc = top.get("description", "")
    if not desc:
        err(md, "no description")
    if len(desc) > 1024:
        err(md, f"description is {len(desc)} characters, at most 1024")
    for k, v in top.items():
        if "<" in v or ">" in v:
            err(md, f"'{k}' contains < or > (claude.ai rejects them)")
    if len(top.get("compatibility", "")) > 500:
        err(md, "compatibility: at most 500 characters")
    lines = text.count("\n") + 1
    if lines > 500:
        err(md, f"SKILL.md has {lines} lines, at most 500 (move detail into references/)")
    agents = set(meta.get("agents", ",".join(AGENTS)).replace(" ", "").split(","))
    if not agents or agents - AGENTS:
        err(md, f"metadata.agents: a comma list of {', '.join(sorted(AGENTS))}")
    if meta.get("surface", "any") not in ("any", "agent"):
        err(md, "metadata.surface: 'agent' (needs a terminal or other agents) or left out")
    upstream = meta.get("upstream")
    if upstream:
        if f"`{skill.name}`" not in third_party or upstream not in third_party:
            err(md, "imported skill: needs a THIRD_PARTY.md row with its name and upstream URL")
        if not any(skill.glob("LICENSE*")):
            err(md, "imported skill: keep the upstream LICENSE file in its folder")

if errors:
    print("\n".join(errors))
    sys.exit(1)
print(f"{len(skills)} skills OK")
