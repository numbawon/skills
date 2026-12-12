# skills

Skills I build and use across my coding harnesses. One repo, one folder per skill, pulled into each harness from here, so every tool follows the same habits.

| Skill | What it does |
|---|---|
| [repo-hygiene](skills/repo-hygiene/SKILL.md) | The last pass before work leaves the room: secrets and privacy sweep, commit and push discipline, repo structure and documentation, cleanup after trials. Reports first, fixes only what is approved. |

## Requirements

- `bash`, `git`, `grep`, `sed`, `awk` and `python3` (for the zip builder). Nothing else.
- Docker is optional. The scanner only looks at containers when the repo it is scanning has compose files.

## Install

```
git clone https://github.com/numbawon/skills ~/skills
~/skills/scripts/install.sh all
```

`install.sh` takes one or more targets: `claude`, `hermes` or `all` (default: `claude`).

| Target | How it installs | Where |
|---|---|---|
| `claude` | Symlink, so a `git pull` updates Claude Code at once | `~/.claude/skills/<skill>` |
| `hermes` | Copy, because the agent runs in a container that cannot follow a link out of its data folder | `~/.hermes/skills/devops/<skill>` |
| Claude.ai and Desktop | Upload a zip, built by `scripts/build-zips.sh` | `dist/<skill>.zip` |

### Configuration

| Variable | Default | Meaning |
|---|---|---|
| `CLAUDE_SKILLS_DIR` | `~/.claude/skills` | Where Claude Code looks for skills |
| `HERMES_SKILLS_DIR` | `~/.hermes/skills/<category>` | Point this at the skills folder inside your Hermes data directory |
| `HERMES_CATEGORY` | `devops` | The Hermes category folder the skill goes under |

Example for a Hermes whose data folder lives elsewhere:

```
HERMES_SKILLS_DIR=/path/to/hermes-data/skills/devops ~/skills/scripts/install.sh hermes
```

## Usage

Once installed, the harness loads the skill by itself when the task matches its description. You can also ask for it by name, for example `/repo-hygiene` in Claude Code or "run repo-hygiene on this repo".

### The scanner

`repo-hygiene` ships a read-only scanner you can run on its own from any git repo:

```
~/skills/skills/repo-hygiene/scripts/sweep.sh            # scan the current repo
~/skills/skills/repo-hygiene/scripts/sweep.sh /path/to/repo
```

It prints five sections (secrets and privacy, commit discipline, structure and docs, litter, hand-off) and always exits 0. A finding is a candidate, not a verdict: the skill, or you, decides which are real. It changes nothing.

## Updating

```
cd ~/skills && git pull
scripts/install.sh hermes     # Hermes holds copies, so re-run this after every pull
```

Claude Code needs nothing after a pull, since it follows the symlink. For Claude.ai and Desktop, rebuild with `scripts/build-zips.sh` and upload the new zip.

The installer prints one line per skill:

| Word | Meaning |
|---|---|
| `linked` or `copied` | Installed or refreshed |
| `same` | The copy already matches, nothing touched |
| `skip` | Something else is in the way (a different skill with that folder name, or a symlink in Hermes). Nothing was overwritten. |

## Troubleshooting

- **Claude Code does not see the skill.** Check that `~/.claude/skills/repo-hygiene` exists and points into this repo. Re-run `scripts/install.sh claude`, then start a new session.
- **Hermes does not list it.** Confirm the files are under the Hermes data folder's `skills/<category>/`, then run `hermes skills list`. A symlink there will not work inside the container, so remove it and run `scripts/install.sh hermes`.
- **Hermes copy is out of date.** Re-run `scripts/install.sh hermes`. It replaces the copy only when the folder holds the same skill.
- **`install.sh` says `skip`.** A different folder with the same name is already there. Look at it, move it aside if it is yours to move, and re-run.
- **The scanner is noisy.** Treat each finding as a candidate. LAN addresses, example email addresses and variables that merely hold a token's name are the usual false positives.
- **`build-zips.sh` fails.** It needs `python3` on the path.

## Layout

```
skills/<name>/SKILL.md      the skill (frontmatter: name, description)
skills/<name>/scripts/      helpers the skill can run, read-only unless stated
scripts/install.sh          install skills into each harness
scripts/build-zips.sh       zip skills for upload
dist/                       built zips (git-ignored)
```

## Adding a skill

1. Make `skills/<name>/SKILL.md` with `name` and `description` frontmatter. The description says when to use it, not how it works.
2. Put any helpers under `skills/<name>/scripts/`, each with a header comment saying what it does and why.
3. Run `scripts/install.sh all`, and try the skill in a real session.
4. Add a row to the table at the top of this README.

## Contributing

This is my personal toolbox, shared in case it helps. Issues and suggestions are welcome. Pull requests may sit a while.

## House rules

Every skill here follows the same rules: no attribution lines in commits, confirm before committing or pushing, no em-dashes or meta-commentary, documentation ships with the change, and anything personal or purely aesthetic stays in git-ignored local files.

## License

MIT. See [LICENSE](LICENSE).
