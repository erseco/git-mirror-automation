# Git Mirror Skill

Use this skill when adding, removing, reviewing, or changing a repository mirror.

## Add a mirror

1. Identify the canonical public upstream repository.
2. Confirm force-updating matching destination branches and tags is acceptable.
3. Compare the destination default branch with the upstream default branch.
4. Decide whether destination-only refs must be preserved.
5. Add one entry to `mirrors.json`:

```json
{
  "name": "short-name",
  "source": "upstream-owner/repository",
  "destination": "destination-owner/repository",
  "enabled": true,
  "prune": false
}
```

6. Use `prune: false` when destination-only branches or tags must survive.
7. Use `prune: true` only when the destination should converge exactly to upstream refs.
8. Do not modify the workflow unless the generic mechanism itself needs to change.
9. Remind the operator that `MIRROR_TOKEN` must have write access to the new destination.

## Mirroring semantics

The implementation synchronizes:

```text
refs/heads/*
refs/tags/*
```

It always:

- force-updates rewritten upstream branches and tags;
- creates new upstream branches and tags;
- excludes GitHub internal refs such as pull-request refs.

Deletion is controlled by `prune`:

- `false`: destination-only branches and tags are preserved;
- `true`: destination-only branches and tags are deleted.

Do not replace the explicit refspecs with `git push --mirror`.

## Safety checks

Even with `prune: false`, matching destination refs can be force-updated. Do not use a mirror for a branch or tag whose destination version must diverge from upstream.

Before changing `scripts/mirror.sh`, preserve these properties unless the task explicitly requires otherwise:

- `set -euo pipefail`;
- temporary isolated bare repository;
- public unauthenticated source fetch;
- authenticated destination push using `MIRROR_TOKEN`;
- no token embedded in the remote URL;
- conditional destination `--prune` behavior;
- explicit branch and tag refspecs.

## Validation

For configuration-only changes:

```bash
jq empty mirrors.json
jq -e 'all(.[]; (.name | type == "string") and (.source | type == "string") and (.destination | type == "string") and (.enabled | type == "boolean") and (.prune | type == "boolean"))' mirrors.json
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
