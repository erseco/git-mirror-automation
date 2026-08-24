# AGENTS.md

## Purpose

This repository keeps destination GitHub repositories as exact mirrors of public upstream repositories.

## Repository layout

- `mirrors.json`: declarative list of mirrors.
- `.github/workflows/mirror.yml`: scheduled and manual GitHub Actions orchestration.
- `scripts/mirror.sh`: Git synchronization logic.
- `.agents/skills/git-mirror/SKILL.md`: detailed workflow for mirror-related changes.

## Rules

- Keep the implementation simple and generic.
- Add or remove mirrors in `mirrors.json`; do not duplicate workflows per repository.
- Treat destination repositories as disposable mirrors, not development forks.
- Never commit credentials. Authentication must use the `MIRROR_TOKEN` Actions secret.
- Source repositories are expected to be publicly readable.
- Preserve synchronization of `refs/heads/*` and `refs/tags/*` only.
- Preserve force-update and prune semantics: destination-only branches or tags may be deleted.
- Do not use `git push --mirror`; GitHub-specific refs must not be mirrored.
- Keep shell scripts compatible with Bash on GitHub-hosted Ubuntu runners.
- Keep code, comments, commit messages, and documentation in English.

## Before adding a mirror

Verify that:

1. the source repository is the real upstream;
2. the destination repository is intended to be an exact copy;
3. important destination-only branches or tags will not be lost;
4. the token has write access to the destination repository.

For detailed instructions, read `.agents/skills/git-mirror/SKILL.md`.
