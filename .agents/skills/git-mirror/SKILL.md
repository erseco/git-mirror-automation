# Git Mirror Skill

Use this skill when adding, removing, reviewing, or changing a repository mirror.

## Add a mirror

1. Identify the canonical public upstream repository.
2. Confirm the destination is a fork or repository that can be treated as a disposable exact mirror.
3. Compare the destination default branch with the upstream default branch.
4. Check for destination-only branches or tags when there is any chance they contain work that must be preserved.
5. Add one entry to `mirrors.json`:

```json
{
  "name": "short-name",
  "source": "upstream-owner/repository",
  "destination": "destination-owner/repository",
  "enabled": true
}
```

6. Do not modify the workflow unless the generic mechanism itself needs to change.
7. Remind the operator that `MIRROR_TOKEN` must have write access to the new destination.

## Mirroring semantics

The current implementation synchronizes:

```text
refs/heads/*
refs/tags/*
```

It intentionally:

- force-updates rewritten branches and tags;
- creates new upstream branches and tags;
- deletes destination branches and tags removed upstream;
- excludes GitHub internal refs such as pull-request refs.

Do not replace the explicit refspecs with `git push --mirror`.

## Safety checks

A mirror is destructive by design. Do not add a repository if destination-only work should survive synchronization.

Before changing `scripts/mirror.sh`, preserve these properties unless the task explicitly requires otherwise:

- `set -euo pipefail`;
- temporary isolated bare repository;
- public unauthenticated source fetch;
- authenticated destination push using `MIRROR_TOKEN`;
- no token embedded in the remote URL;
- `--prune` behavior for deleted refs;
- explicit branch and tag refspecs.

## Validation

For configuration-only changes:

```bash
jq empty mirrors.json
jq -e 'all(.[]; (.name | type == "string") and (.source | type == "string") and (.destination | type == "string") and (.enabled | type == "boolean"))' mirrors.json
```

For shell changes:

```bash
bash -n scripts/mirror.sh
```

For workflow changes, review that both triggers remain available unless explicitly requested otherwise:

```yaml
schedule:
workflow_dispatch:
```

## Style

- Prefer the smallest possible change.
- Keep configuration declarative.
- Keep documentation concise.
- Use English for code, comments, documentation, and commit messages.
