# AGENTS.md

## Purpose

This repository synchronizes destination GitHub repositories with public upstream repositories.

## Repository layout

- `mirrors.json`: declarative list of mirrors and per-mirror options.
- `.github/workflows/mirror.yml`: scheduled and manual GitHub Actions orchestration.
- `scripts/mirror.sh`: Git synchronization logic.
- `.agents/skills/git-mirror/SKILL.md`: detailed workflow for mirror-related changes.

## Rules

- Keep the implementation simple and generic.
- Add or remove mirrors in `mirrors.json`; do not duplicate workflows per repository.
- Never commit credentials. Authentication must use the `MIRROR_TOKEN` Actions secret.
- Source repositories are expected to be publicly readable.
- Preserve synchronization of `refs/heads/*` and `refs/tags/*` only.
- Preserve force-update semantics for refs that exist upstream.
- Respect the per-mirror `prune` setting:
  - `false`: keep destination-only branches and tags;
  - `true`: delete destination-only branches and tags.
- Do not use `git push --mirror`; GitHub-specific refs must not be mirrored.
- Keep shell scripts compatible with Bash on GitHub-hosted Ubuntu runners.
- Keep code, comments, commit messages, and documentation in English.

## Before adding a mirror

Verify that:

1. the source repository is the real upstream;
2. force-updating matching destination branches and tags is acceptable;
3. `prune` is explicitly set to the intended behavior;
4. the token has write access to the destination repository.

For detailed instructions, read `.agents/skills/git-mirror/SKILL.md`.
