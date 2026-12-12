# skills

Skills I build and use across my coding harnesses. One repo, one folder per skill, pulled into each harness from here.

| Skill | What it does |
|---|---|
| [repo-hygiene](skills/repo-hygiene/SKILL.md) | The last pass before work leaves the room: secrets and privacy sweep, commit and push discipline, repo structure and docs, cleanup after trials. Reports first, fixes only what is approved. |

## Install

```
git clone <this repo> ~/skills
~/skills/scripts/install.sh all
```

- **Claude Code:** links each skill into `~/.claude/skills`. `git pull` updates it.
- **Hermes:** copies into `$HERMES_SKILLS_DIR` (default `~/.hermes/skills/devops`), because the agent runs in a container that cannot follow a link out of its data folder. Point it at your Hermes data folder's `skills/<category>`, and re-run `scripts/install.sh hermes` after every `git pull`. It only replaces a folder that holds the same skill, and reports `same` when nothing changed.
- **Claude.ai and Desktop:** these take uploads. Run `scripts/build-zips.sh`, then upload `dist/<skill>.zip`.

## Layout

```
skills/<name>/SKILL.md      the skill (frontmatter: name, description)
skills/<name>/scripts/      helpers the skill can run, read-only unless stated
scripts/install.sh          symlink skills into each harness
scripts/build-zips.sh       zip skills for upload
```

## Adding a skill

Make `skills/<name>/SKILL.md` with `name` and `description` frontmatter, put helpers under `scripts/`, and re-run the installer. Keep the description to when to use it, not how it works.

## House rules

Every skill here follows the same rules: no attribution lines in commits, confirm before committing or pushing, no em-dashes or meta-commentary, and anything personal or purely aesthetic stays in git-ignored local files.
