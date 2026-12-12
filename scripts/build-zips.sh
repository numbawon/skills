#!/usr/bin/env bash
# build-zips.sh -- pack each skill as dist/<name>.zip for Claude.ai and Desktop.
#
# Those two take an upload, not a live folder, so this is the "pull" for them:
# rebuild after a change, upload the zip in Settings > Capabilities > Skills.
set -eu
HERE=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$HERE/dist"
python3 -I - "$HERE" <<'PY'
import sys, zipfile, pathlib
root = pathlib.Path(sys.argv[1])
for skill in sorted((root / "skills").iterdir()):
    if not (skill / "SKILL.md").is_file():
        continue
    out = root / "dist" / f"{skill.name}.zip"
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        for f in sorted(skill.rglob("*")):
            if f.is_file():
                z.write(f, f"{skill.name}/{f.relative_to(skill)}")
    print("built", out)
PY
