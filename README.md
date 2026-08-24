# Git Mirror Automation

Keep GitHub repositories synchronized as exact mirrors of upstream repositories.

The automation copies all branches and tags from each source repository to its destination and removes destination branches or tags that no longer exist upstream.

## Current mirrors

| Source | Destination |
| --- | --- |
| `exelearning/exelearning` | `erseco/exelearning` |

Mirrors are defined in [`mirrors.json`](mirrors.json).

## How it works

The scheduled workflow runs every hour at minute 17 and can also be started manually from GitHub Actions.

For each enabled entry in `mirrors.json`, the workflow:

1. Fetches every branch and tag from the source repository.
2. Force-updates the corresponding branches and tags in the destination.
3. Deletes destination branches and tags that no longer exist in the source.

Only `refs/heads/*` and `refs/tags/*` are mirrored. GitHub-specific internal refs, such as pull request refs, are intentionally excluded.

## Authentication

Create a fine-grained personal access token with access to every destination repository that this automation must update.

The token needs:

- Repository access: the destination repositories.
- Repository permissions: `Contents: Read and write`.

Store it in this repository as an Actions secret named:

```text
MIRROR_TOKEN
```

Go to:

```text
Settings → Secrets and variables → Actions → New repository secret
```

Do not commit the token to this repository.

## Adding another mirror

Add another object to `mirrors.json`:

```json
{
  "name": "example",
  "source": "upstream-owner/repository",
  "destination": "erseco/repository",
  "enabled": true
}
```

Example with multiple mirrors:

```json
[
  {
    "name": "exelearning",
    "source": "exelearning/exelearning",
    "destination": "erseco/exelearning",
    "enabled": true
  },
  {
    "name": "example",
    "source": "upstream-owner/example",
    "destination": "erseco/example",
    "enabled": true
  }
]
```

No workflow changes are required. Each enabled mirror becomes an independent matrix job.

Set `enabled` to `false` to temporarily disable a mirror without removing its configuration.

## Destination repository requirements

A destination repository should be treated as read-only for normal development. Local commits, branches, or tags may be overwritten or deleted by the next synchronization.

Branch rules must allow the token to:

- push directly to mirrored branches;
- force-push when the upstream history changes;
- delete branches that were removed upstream.

If branch protection or repository rules prevent one of these operations, the corresponding mirror job will fail rather than silently diverge from the source.

## Manual execution

Open:

```text
Actions → Mirror repositories → Run workflow
```

## Local testing

The mirror script can also be executed locally:

```bash
export MIRROR_TOKEN='your-token'
bash scripts/mirror.sh upstream-owner/repository destination-owner/repository
```

Be careful: this intentionally force-updates and prunes branches and tags in the destination repository.

## Scope

This project mirrors Git refs only:

- branches;
- tags;
- commit history reachable from those refs.

It does not mirror GitHub metadata such as:

- issues;
- pull requests;
- releases;
- repository settings;
- Actions secrets;
- branch protection or rulesets;
- GitHub Pages settings.

Git LFS objects are not currently mirrored. Repositories using Git LFS require additional synchronization logic.
