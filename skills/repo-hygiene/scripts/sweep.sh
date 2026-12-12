#!/usr/bin/env bash
# sweep.sh -- the broom pass before work leaves the room.
#
# Read-only. Walks the current git repo and reports candidates for the
# repo-hygiene skill: leaked secrets, personal data, attribution trailers,
# em-dashes, litter and README drift. It finds, it never fixes. The skill (or
# you) decides which findings are real.
#
# Usage:  sweep.sh [repo-root]        (defaults to the current directory)
# Exit:   always 0. Findings are information, not a build failure.
set -u
cd "${1:-.}" || { echo "cannot enter ${1:-.}"; exit 0; }
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "not a git repo"; exit 0; }
ROOT=$(git rev-parse --show-toplevel); cd "$ROOT" || exit 0

hits=0
EMD=$(printf '\342\200\224')   # the em-dash, built from bytes so this file stays free of it
section() { printf '\n== %s ==\n' "$1"; }
note()    { printf '  %s\n' "$1"; hits=$((hits+1)); }
none()    { printf '  clean\n'; }

# Text files only, tracked, minus lockfiles and this kind of noise.
tracked_text() {
  git ls-files -z | while IFS= read -r -d '' f; do
    [ -f "$f" ] || continue
    case "$f" in *.lock|*lock.json|*.min.js|*.svg|*.png|*.jpg|*.jpeg|*.gif|*.ico|*.woff*|*.zip|*.gz|*.pdf) continue;; esac
    grep -Iq . "$f" 2>/dev/null && printf '%s\0' "$f"
  done
}

section "1. Secrets and privacy"
found=0
while IFS= read -r f; do note "tracked secret-style file: $f"; found=1; done < <(
  git ls-files | grep -E '(^|/)(\.env(\..*)?|id_rsa.*|id_ed25519.*|.*\.pem|.*\.key|.*\.p12|.*\.pfx|secrets?/.*|credentials(\.json)?|\.netrc|\.npmrc)$' | grep -Ev '\.(example|sample|template)$')
PAT='-----BEGIN [A-Z ]*PRIVATE KEY-----|AKIA[0-9A-Z]{16}|gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|xox[baprs]-[A-Za-z0-9-]{10,}|sk-[A-Za-z0-9]{32,}|AIza[0-9A-Za-z_-]{35}|eyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}|https://hooks\.slack\.com/services/[A-Za-z0-9/]+|https://discord(app)?\.com/api/webhooks/[0-9]+/[A-Za-z0-9_-]+'
while IFS= read -r l; do note "token-shaped string: $l"; found=1; done < <(
  tracked_text | xargs -0 -r grep -HInE -e "$PAT" 2>/dev/null | cut -c1-160)
while IFS= read -r l; do note "possible hardcoded credential: $l"; found=1; done < <(
  tracked_text | xargs -0 -r grep -HInEi '(password|passwd|secret|api[_-]?key|token)[A-Za-z_]*[ \t]*[:=][ \t]*["'\'']?[A-Za-z0-9/+_.-]{10,}' 2>/dev/null \
  | grep -Evi '(example|changeme|your[_-]|<|\$\{|\$\(|\(|xxx|placeholder|process\.env|os\.environ|getenv|secrets/|_FILE|true|false|not-needed|X-[A-Za-z-]+Key|re\.compile|docker secret)' | cut -c1-160 | head -40)
while IFS= read -r l; do note "email address: $l"; found=1; done < <(
  tracked_text | xargs -0 -r grep -HInoE '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' 2>/dev/null \
  | grep -Evi '(example\.(com|org|net)|noreply|users\.noreply\.github|@(localhost|domain)|\.(png|jpg|svg|gif)|@[0-9]+x|git@github\.com)' | head -30)
while IFS= read -r l; do note "real-looking home path: $l"; found=1; done < <(
  tracked_text | xargs -0 -r grep -HInoE '/home/[a-z0-9_-]+/|/Users/[A-Za-z0-9_-]+/' 2>/dev/null \
  | grep -Evi '/home/(youruser|user|username|you|app|node|runner|i2pd|suwayomi|abc|steam)/|/Users/(you|user|username)/' | head -30)
lan=$(tracked_text | xargs -0 -r grep -IoE '\b192\.168\.[0-9]+\.[0-9]+\b' 2>/dev/null | grep -Ev '192\.168\.(0|1)\.' | wc -l)
[ "$lan" -gt 0 ] && echo "  note: $lan LAN address(es) outside the usual example ranges (192.168.0.x/1.x). Fine in a private-network config, a leak if it names a real home network."
staged=$(git diff --cached --name-only 2>/dev/null | wc -l)
[ "$staged" -gt 0 ] && note "$staged file(s) staged: read the staged diff, not the working tree (git diff --cached)"
[ $found -eq 0 ] && [ "$staged" -eq 0 ] && none

section "2. Commit and push discipline"
found=0
RANGE="-30"
up=$(git rev-parse --abbrev-ref '@{u}' 2>/dev/null) && RANGE="$up..HEAD"
git log $RANGE --format='%h %s%n%b' 2>/dev/null | awk '/^[0-9a-f]{7,} /{h=$1} /[Cc]o-[Aa]uthored-[Bb]y|Claude-Session|Generated with|claude\.ai\/code|Signed-off-by: Claude/{print h": attribution line: "$0}' | while read -r l; do note "$l"; done
n=$(git log $RANGE --format='%h %s%n%b' 2>/dev/null | grep -cE '[Cc]o-[Aa]uthored-[Bb]y|Claude-Session|Generated with|claude\.ai/code')
[ "$n" -gt 0 ] && found=1
while IFS= read -r l; do note "em-dash in commit: $l"; found=1; done < <(git log $RANGE --format='%h %s' 2>/dev/null | grep -F "$EMD" | head)
while IFS= read -r l; do note "long subject (>72): $l"; found=1; done < <(git log $RANGE --format='%h %s' 2>/dev/null | awk 'length($0)>80' | head)
br=$(git rev-parse --abbrev-ref HEAD 2>/dev/null); def=$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's|origin/||')
ahead=$(git rev-list --count "${up:-HEAD}..HEAD" 2>/dev/null || echo 0)
echo "  branch: $br${def:+ (default: $def)}, unpushed commits: $ahead"
[ $found -eq 0 ] && none

section "3. Structure and docs"
found=0
[ -f README.md ] || { note "no README.md"; found=1; }
[ -f .gitignore ] || { note "no .gitignore"; found=1; }
if [ -f .gitignore ]; then
  for p in '.env' '*.pem' 'node_modules' '__pycache__' '.DS_Store'; do
    grep -qxF "$p" .gitignore 2>/dev/null || grep -qF "$p" .gitignore 2>/dev/null || { note ".gitignore does not mention $p"; found=1; }
  done
fi
while IFS= read -r l; do note "em-dash in text: $l"; found=1; done < <(tracked_text | xargs -0 -r grep -InlF "$EMD" 2>/dev/null | head -20)
if [ -f README.md ]; then
  grep -oE '\]\((\./)?[A-Za-z0-9_./-]+\)' README.md | sed -E 's/^\]\((\.\/)?//; s/\)$//' | sort -u | while read -r p; do
    case "$p" in http*|\#*|mailto:*) continue;; esac
    [ -e "${p%%#*}" ] || echo "README links to missing path: $p"
  done | while read -r l; do note "$l"; found=1; done
fi
if [ -f README.md ]; then
  rl=$(wc -l < README.md)
  [ "$rl" -lt 40 ] && { note "README.md is only $rl lines: thin for a project (see the documentation standard)"; found=1; }
  for h in install usage config licen troubleshoot; do
    grep -qiE "^#+ .*$h" README.md || { note "README.md has no heading mentioning '$h'"; found=1; }
  done
fi
git ls-files | grep -E '\.(sh|py)$' | while read -r f; do
  [ -f "$f" ] || continue
  # A header is a prose comment, or a docstring, in the first lines.
  head -14 "$f" | grep -vE '^#!|^# *(-\*-|shellcheck|vim|pylint|noqa|SPDX)|^from __future__|^$' \
    | grep -qE '^(#|//)[ ]*[A-Za-z]|^[ ]*[rR]?"""' || echo "$f"
done | head -15 | while read -r l; do note "script lacks a header comment: $l"; found=1; done
for d in $(git ls-files | awk -F/ 'NF>1{print $1}' | sort -u); do
  n=$(git ls-files "$d" | wc -l)
  [ "$n" -ge 4 ] && ! git ls-files --error-unmatch "$d/README.md" >/dev/null 2>&1 && ! git ls-files "$d" | grep -qiE '(^|/)README(\.md)?$' && note "directory has $n files and no README: $d/"
done
big=$(git ls-files -z | xargs -0 -r du -k 2>/dev/null | awk '$1>2048{print $1"K "$2}' | head -10)
[ -n "$big" ] && { echo "$big" | while read -r l; do note "large tracked file: $l"; done; found=1; }
git ls-files | grep -E '\.(bak|orig|rej|swp|tmp|log)$|~$|(^|/)(\.DS_Store|Thumbs\.db|__pycache__|node_modules)(/|$)' | while read -r l; do note "litter tracked: $l"; done
ex=$(git ls-files | grep -E '\.(example|sample|template)$' | wc -l)
echo "  .example files: $ex"
[ $found -eq 0 ] && none

section "4. Litter and leftovers"
found=0
while IFS= read -r l; do note "untracked, not ignored: $l"; found=1; done < <(git ls-files --others --exclude-standard | head -30)
while IFS= read -r l; do note "extra branch: $l"; found=1; done < <(git for-each-ref --format='%(refname:short)' refs/heads | grep -vE "^(main|master|Master|${br:-x})$" | head -10)
st=$(git stash list | wc -l); [ "$st" -gt 0 ] && { note "$st stash entr(ies)"; found=1; }
# Containers are only this repo's business when the repo defines some.
if command -v docker >/dev/null 2>&1 && [ -n "$(find . -maxdepth 1 \( -name 'docker-compose*.y*ml' -o -name 'docker-stack*.y*ml' -o -name 'compose*.y*ml' \) -print -quit)" ]; then
  d=$(docker ps -a --filter status=exited --format '{{.Names}}' 2>/dev/null | grep -Ev '^[a-z0-9-]+_[a-z0-9-]+\.[0-9]+\.[a-z0-9]{25}$' | head -10)
  [ -n "$d" ] && { echo "$d" | while read -r l; do note "exited container (trial?): $l"; done; found=1; }
fi
[ $found -eq 0 ] && none

section "5. Hand-off"
echo "  uncommitted changes: $(git status --porcelain | wc -l) file(s)"
echo "  candidates reported above: $hits"
exit 0
