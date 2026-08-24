# Git Mirror Automation

[![Mirror repositories](https://github.com/erseco/git-mirror-automation/actions/workflows/mirror.yml/badge.svg)](https://github.com/erseco/git-mirror-automation/actions/workflows/mirror.yml)
[![GitHub last commit](https://img.shields.io/github/last-commit/erseco/git-mirror-automation)](https://github.com/erseco/git-mirror-automation/commits/main)
[![GitHub](https://img.shields.io/github/license/erseco/git-mirror-automation)](https://github.com/erseco/git-mirror-automation)

Automatically keep GitHub repositories synchronized with their upstream repositories.

The automation mirrors **all branches and tags**, force-updates rewritten refs, and removes destination branches or tags that no longer exist in the source.

## Current mirrors

| Source | Destination |
| --- | --- |
| [`exelearning/exelearning`](https://github.com/exelearning/exelearning) | [`erseco/exelearning`](https://github.com/erseco/exelearning) |

Mirrors are configured in [`mirrors.json`](mirrors.json).

## What it does

For every enabled mirror, the workflow:

1. Fetches all branches from the source repository.
2. Fetches all tags from the source repository.
3. Force-updates the destination branches and tags when required.
4. Creates new branches and tags that appear upstream.
5. Deletes destination branches and tags that no longer exist upstream.

Only these refs are synchronized:

```text
refs/heads/*
refs/tags/*
```

GitHub-specific internal refs such as pull request refs are intentionally excluded.

The result is that the destination repository converges to the same Git branch and tag state as the source repository.

## Schedule

The workflow runs automatically every hour at minute `17`:

```text
HH:17
```

It can also be launched manually at any time.

## Run manually

Open the workflow:

[**Actions → Mirror repositories**](https://github.com/erseco/git-mirror-automation/actions/workflows/mirror.yml)

Then select:

```text
Run workflow
```

The workflow uses `workflow_dispatch`, so no commit or schedule trigger is required for a manual run.

## Authentication

The automation needs a token that can write to the destination repositories.

Create a **fine-grained personal access token** with access only to the repositories that will be used as mirror destinations.

Required permission:

```text
Repository permissions
└── Contents: Read and write
```

Store the token in this repository as an Actions secret named:

```text
MIRROR_TOKEN
```

Configure it at:

```text
Settings
└── Secrets and variables
    └── Actions
        └── New repository secret
```

Never commit the token to the repository.

## Add another mirror

Add another entry to [`mirrors.json`](mirrors.json):

```json
{
  "name": "example",
  "source": "upstream-owner/repository",
  "destination": "erseco/repository",
  "enabled": true
}
```

For example:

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

No workflow changes are required. The workflow dynamically builds a matrix from all enabled entries.

Each mirror runs as an independent GitHub Actions job, so a failure in one repository does not prevent the others from running.

To temporarily disable a mirror without deleting its configuration:

```json
"enabled": false
```

## Destination repository requirements

Mirror destinations should be considered **read-only copies**.

Any local branch, tag, or commit not present in the source may be overwritten or removed during the next synchronization.

Repository rules must allow the mirror token to:

- push directly to mirrored branches;
- force-push when upstream rewrites history;
- delete branches removed upstream.

If branch protection or a repository ruleset blocks an operation, the job fails instead of silently leaving the destination out of sync.

## Local execution

The synchronization script can also be run manually:

```bash
export MIRROR_TOKEN='your-token'
bash scripts/mirror.sh upstream-owner/repository destination-owner/repository
```

This command intentionally force-updates and prunes branches and tags in the destination repository.

## Repository structure

```text
.
├── .github/
│   └── workflows/
│       └── mirror.yml
├── scripts/
│   └── mirror.sh
├── mirrors.json
└── README.md
```

- `mirrors.json` contains the list of repositories to synchronize.
- `mirror.yml` schedules and executes the mirrors using a GitHub Actions matrix.
- `mirror.sh` contains the Git synchronization logic.

## Scope

The project mirrors Git data reachable from branches and tags:

- branches;
- tags;
- commit history.

It does **not** mirror GitHub metadata such as:

- issues;
- pull requests;
- releases;
- repository settings;
- Actions secrets;
- branch protection rules or rulesets;
- GitHub Pages configuration.

Git LFS objects are not currently synchronized. Repositories that use Git LFS need additional mirroring logic.
