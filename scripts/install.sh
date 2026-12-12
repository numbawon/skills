#!/usr/bin/env bash
# install.sh -- put every skill in this repo where each harness looks.
#
# claude: symlinks, so a `git pull` here updates Claude Code at once.
# hermes: COPIES, because Hermes runs in a container that cannot follow a link
#         back out to this folder. Re-run after every `git pull` to sync it.
#
# Re-run safely. Existing links are refreshed. A copy is only replaced when
# the folder already holds the same skill (its SKILL.md has the same `name:`);
# any other folder with that name is left alone and reported. Unchanged copies
# are reported as such and not touched.
#
# Usage:  scripts/install.sh [claude] [hermes] [all]      (default: claude)
# Env:    CLAUDE_SKILLS_DIR  default ~/.claude/skills
#         HERMES_SKILLS_DIR  default ~/.hermes/skills/<category>, set it to the
#                            skills folder of your Hermes data directory
#         HERMES_CATEGORY    default "devops"
set -eu
HERE=$(cd "$(dirname "$0")/.." && pwd)
targets=("${@:-claude}"); [ "${targets[0]}" = all ] && targets=(claude hermes)

link_into() {  # link_into <dest-dir>
  local dest=$1 s name
  mkdir -p "$dest"
  for s in "$HERE"/skills/*/; do
    name=$(basename "$s")
    if [ -e "$dest/$name" ] && [ ! -L "$dest/$name" ]; then
      echo "skip   $dest/$name (a real folder is already there)"; continue
    fi
    ln -sfn "${s%/}" "$dest/$name" && echo "linked $dest/$name"
  done
}

skill_name() { sed -n "s/^name:[[:space:]]*//p" "$1/SKILL.md" 2>/dev/null | head -1 | tr -d "\"'"; }

copy_into() {  # copy_into <dest-dir>
  local dest=$1 s name
  mkdir -p "$dest"
  for s in "$HERE"/skills/*/; do
    s=${s%/}; name=$(basename "$s")
    if [ -L "$dest/$name" ]; then
      echo "skip   $dest/$name (a symlink, which a container cannot follow; remove it and re-run)"; continue
    fi
    if [ -e "$dest/$name" ]; then
      if [ "$(skill_name "$dest/$name")" != "$(skill_name "$s")" ]; then
        echo "skip   $dest/$name (a different skill is already there)"; continue
      fi
      if diff -rq "$s" "$dest/$name" >/dev/null 2>&1; then
        echo "same   $dest/$name"; continue
      fi
      rm -rf "$dest/$name"
    fi
    cp -R --preserve=mode "$s" "$dest/$name" && echo "copied $dest/$name"
  done
}

for t in "${targets[@]}"; do
  case "$t" in
    claude) link_into "${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}";;
    hermes) copy_into "${HERMES_SKILLS_DIR:-$HOME/.hermes/skills/${HERMES_CATEGORY:-devops}}";;
    *) echo "unknown target: $t (use claude, hermes, all)"; exit 1;;
  esac
done
echo "Done. Claude.ai and Desktop take uploads: run scripts/build-zips.sh and upload dist/<skill>.zip"
