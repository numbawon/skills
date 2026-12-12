#!/usr/bin/env bash
# install.sh -- hang every skill in this repo where each harness looks.
#
# Symlinks, so a `git pull` here updates every harness at once. Re-run safely:
# existing links are refreshed, real folders of the same name are never
# overwritten (the script says so and moves on).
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

for t in "${targets[@]}"; do
  case "$t" in
    claude) link_into "${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}";;
    hermes) link_into "${HERMES_SKILLS_DIR:-$HOME/.hermes/skills/${HERMES_CATEGORY:-devops}}";;
    *) echo "unknown target: $t (use claude, hermes, all)"; exit 1;;
  esac
done
echo "Done. Claude.ai and Desktop take uploads: run scripts/build-zips.sh and upload dist/<skill>.zip"
