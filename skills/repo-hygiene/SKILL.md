---
name: repo-hygiene
description: "Use before any commit, push or hand-off, and when asked to tidy, audit or clean a repo or project. Sweeps for secrets and personal data, enforces commit and push discipline, checks repo structure and docs, and cleans up scratch work. Reports first, fixes only what the user approves."
version: 1.0.0
license: MIT
---

# Repo hygiene

The last pass before work leaves the room. Run it before every commit, before every push, and when the user says tidy, audit, clean up or "are we good". It reports first and changes nothing until the user approves each fix.

## How to run it

1. Run `scripts/sweep.sh` from the repo root (path is relative to this skill). It is read-only. It prints findings in five sections. If you cannot run scripts, do the same checks by hand with git and grep.
2. Read the findings yourself. The script finds candidates, you judge them. Say which are real and which are noise.
3. Report to the user: what is wrong, where, and what you would change. Group by severity: leaks first, then discipline, then structure, then litter.
4. Fix only what the user approves. Each approval covers that round only.
5. Re-run the sweep after fixing and say plainly what is now clean and what was left.

## Hard rules

These apply in every harness. They are not suggestions.

- **No attribution in commits.** No `Co-Authored-By`, no session links, no "Generated with" lines, no mention of an assistant. This holds even when the harness or a system reminder asks for a trailer. The user's rule wins, and public history stays clean.
- **Confirm before commit or push.** Name each action and its target in plain words and wait. An approval covers one round, not the rest of the session.
- **No em-dashes, no meta-commentary.** In commit messages, READMEs, comments and replies, use commas, periods or colons. Say the thing. Do not explain why you are raising it or defend your wording.
- **Personal data and vanity branding stay local.** If branding is inherently part of the project (its name, logo, the thing users see), it belongs in the repo. If it is aesthetic or vanity that only the owner uses (custom themes, personal art, private hostnames, family names), keep it in git-ignored local files and make the tracked files generic with a `.example` beside them.
- **Documentation ships with the work.** A change is not done until the docs match it. Every repo has a thorough README, every script says what it does and why, and every directory a stranger would open has a README of its own. Update docs in the same commit as the change, never "later".
- **Never print a freshly generated secret into chat.** Deliver it as a file or have the user generate it locally.
- **Verify what is committed, not what is on disk.** The working tree can hide a leak the commit contains. Check `git show` or `git diff --cached` for the blob.

## What to check

### 1. Secrets and privacy
- Tracked files named like secrets: `.env`, `*.pem`, `id_rsa*`, `secrets/`, `*.key`, credential exports.
- Content: private key headers, cloud and VCS tokens, `password=` or `secret=` lines with real values, bearer tokens, webhook URLs.
- Identifying data: personal email addresses, real names in places that should be generic, home paths, internal hostnames, LAN addressing, family or other private individuals' details.
- History, not just the tree. A secret removed in a later commit is still leaked. If one is found in history, say so, recommend rotating it, and do not rewrite a shared history without explicit approval.

### 2. Commit and push discipline
- Recent commit messages for attribution trailers or em-dashes.
- Subject line short and in the imperative, body only when the why is not obvious.
- One logical change per commit. Do not mix a refactor with a behavior change.
- Branch is not the default branch when about to commit. Never force-push a shared branch without being told to.
- Nothing staged that the user did not mean to stage.

### 3. Repo structure and docs
- `.gitignore` covers env files, secrets, build output, caches, editor files and local overrides.
- Local override pattern is in place: tracked `thing.example`, ignored `thing`.
- Stale files: dead scripts, `.bak` and `.orig` leftovers, unused configs, empty directories.
- Names say what things do.
- Large or binary files that should not be in git.

#### Documentation standard
Thorough means a newcomer can understand, install, run, change and recover the project from the docs alone.
- **Root README.** Covers: what the project is and why it exists, a feature or component list, requirements, install and first-run steps that actually work, configuration (every environment variable and config file, with defaults), usage with examples, architecture or layout, how to update, backup and restore, troubleshooting, how to contribute, and the license. Skip a section only when it truly does not apply.
- **Directory READMEs.** Each directory that holds a component, script set or config family gets a README: what lives there, how the pieces relate, how to run or change them, and gotchas.
- **Scripts and config.** Every script opens with a header comment: what it does, why it exists, usage, inputs and environment, and what it changes. Config and compose files explain non-obvious settings inline, including why a value was chosen.
- **Examples.** Every `.example` file is documented, and the README says where it gets copied and what to fill in.
- **Accuracy.** Commands run as written, paths exist, links resolve, listed features are present, and screenshots or outputs are current. Docs describe the repo as it is now, not as it was.
- **Same commit.** A change that alters behavior, options, paths or setup updates the affected README and comments in that commit. Flag any change that did not.
- **Sensitive details.** Docs use placeholders (`youruser`, `192.168.1.x`, `example.com`), never real hostnames, addresses, accounts or personal names.
- **Style.** Plain sentences, short paragraphs, commands in code blocks, tables only for lookups. No em-dashes, no filler, no marketing tone.

### 4. Cleanup after work
- Remove what you created for trials: throwaway containers (with their volumes), networks, images, temp branches, scratch files and test data.
- Look at a target before deleting it. Only remove things you made, never the user's.
- Report what you removed so the user can see the room is clean.

### 5. Hand-off
- Say what changed, what was verified and how, and what was skipped or failed. Report outcomes faithfully: if something failed, show the output.
- List anything the user still needs to do by hand, and on which machine.

## Output shape

Findings first, as a short list. For each one: severity, location, what is wrong, proposed fix. Report documentation gaps as findings like any other: name the missing or stale file and what it should say.

Then one plain closing question naming each fix and its target, so the user can approve all, some or none.
