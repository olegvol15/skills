#!/bin/bash
# Links every skills/<name> folder into the skill folder of each agent it is for
# (metadata.agents in its SKILL.md: claude, codex, agy; all three when unset).
#   ./install.sh              link, and remove links of ours that are no longer wanted
#   ./install.sh --list       print our links (read-only)
#   ./install.sh --check      exit 1 if a link is missing, stale or extra (read-only)
#   ./install.sh --uninstall  remove our links
# Only links pointing into this repo are ever changed or removed.
# Keep this file self-contained: dotfiles runs it only after checking that it
# matches origin/main, so it must not execute any other file from the repo.
set -uo pipefail

MODE="${1:-install}"
case $MODE in install | --list | --check | --uninstall) ;; *)
  echo "usage: $0 [--list|--check|--uninstall]" >&2
  exit 2
  ;;
esac

REPO="$(cd "$(dirname "$0")" && pwd -P)"
SKILLS="$REPO/skills"
AGENTS="claude codex agy"
problems=0

target_dir() {
  case $1 in
  claude) printf '%s' "$HOME/.claude/skills" ;;
  codex) printf '%s' "$HOME/.agents/skills" ;;
  agy) printf '%s' "$HOME/.gemini/config/skills" ;;
  esac
}

say() { printf '%s\n' "$*"; }
warn() { printf 'skills: %s\n' "$*" >&2; }
short() { printf '%s' "${1/#$HOME/~}"; }

# The agents a skill is for: metadata.agents in its frontmatter, else all.
skill_agents() {
  local agents
  agents="$(awk '
    NR == 1 && $0 != "---" { exit }
    NR > 1 && $0 == "---" { exit }
    /^metadata:/ { meta = 1; next }
    meta && /^[^ ]/ { meta = 0 }
    meta && /^ +agents:/ { sub(/^ +agents: */, ""); gsub(/["'\'' ]/, ""); gsub(/,/, " "); print; exit }
  ' "$1/SKILL.md")"
  printf '%s' "${agents:-$AGENTS}"
}

ours() { # path
  [[ -L $1 ]] || return 1
  local dest
  dest="$(readlink "$1")"
  [[ $dest == "$SKILLS/"* ]]
}

# A folder we may write into: it and every parent below HOME are real folders
# (or don't exist yet), never a link someone else made.
safe_dir() { # dir
  local p="$1"
  while [[ $p == "$HOME"/* ]]; do
    if [[ -L $p ]]; then
      warn "$(short "$1"): $(short "$p") is a link, skipped"
      return 1
    fi
    p="$(dirname "$p")"
  done
  return 0
}

wanted() { # agent skill
  local s
  [[ -f $SKILLS/$2/SKILL.md ]] || return 1
  for s in $(skill_agents "$SKILLS/$2"); do
    [[ $s == "$1" ]] && return 0
  done
  return 1
}

for agent in $AGENTS; do
  dir="$(target_dir "$agent")"
  safe_dir "$dir" || {
    problems=$((problems + 1))
    continue
  }

  if [[ -d $dir ]]; then
    for link in "$dir"/*; do
      ours "$link" || continue
      name="$(basename "$link")"
      case $MODE in
      --list) say "$link -> $(readlink "$link")" ;;
      --uninstall) rm "$link" && say "removed $(short "$link")" ;;
      *)
        if ! wanted "$agent" "$name" || [[ $(readlink "$link") != "$SKILLS/$name" ]]; then
          if [[ $MODE == --check ]]; then
            say "extra: $(short "$link")"
            problems=$((problems + 1))
          else
            rm "$link" && say "removed $(short "$link")"
          fi
        fi
        ;;
      esac
    done
  fi
  [[ $MODE == install || $MODE == --check ]] || continue

  for skill in "$SKILLS"/*/; do
    name="$(basename "$skill")"
    wanted "$agent" "$name" || continue
    dst="$dir/$name"
    [[ -L $dst && $(readlink "$dst") == "$SKILLS/$name" ]] && continue
    if [[ $MODE == --check ]]; then
      say "missing: $(short "$dst")"
      problems=$((problems + 1))
      continue
    fi
    if [[ -d $dst && ! -L $dst ]] && rmdir "$dst" 2>/dev/null; then
      say "removed empty $(short "$dst")"
    fi
    if [[ -e $dst || -L $dst ]]; then
      warn "$(short "$dst") exists and isn't ours, skipped"
      problems=$((problems + 1))
      continue
    fi
    mkdir -p "$dir" && ln -s "$SKILLS/$name" "$dst" && say "linked $(short "$dst")"
  done
done

[[ $problems -eq 0 ]]
