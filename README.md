# Git Mirror Automation

[![Mirror repositories](https://github.com/erseco/git-mirror-automation/actions/workflows/mirror.yml/badge.svg)](https://github.com/erseco/git-mirror-automation/actions/workflows/mirror.yml)
[![GitHub last commit](https://img.shields.io/github/last-commit/erseco/git-mirror-automation)](https://github.com/erseco/git-mirror-automation/commits/main)

Keeps GitHub forks synchronized with their upstream repositories.

It mirrors all branches and tags and force-updates changed refs. Deletion of destination-only refs is controlled per mirror with `prune`.

## Mirrors

| Source | Destination | Prune |
| --- | --- | :---: |
| [`exelearning/exelearning`](https://github.com/exelearning/exelearning) | [`erseco/exelearning`](https://github.com/erseco/exelearning) | `false` |
| [`exelearning/moodle-mod_exelearning`](https://github.com/exelearning/moodle-mod_exelearning) | [`erseco/moodle-mod_exelearning`](https://github.com/erseco/moodle-mod_exelearning) | `false` |
| [`exelearning/wp-exelearning`](https://github.com/exelearning/wp-exelearning) | [`erseco/wp-exelearning`](https://github.com/erseco/wp-exelearning) | `false` |
| [`NeoRazorX/facturascripts`](https://github.com/NeoRazorX/facturascripts) | [`erseco/facturascripts`](https://github.com/erseco/facturascripts) | `false` |

The list is configured in [`mirrors.json`](mirrors.json).

## Usage

The workflow runs automatically every hour at minute `17` and can also be launched manually from:

[**Actions → Mirror repositories → Run workflow**](https://github.com/erseco/git-mirror-automation/actions/workflows/mirror.yml)

A repository secret named `MIRROR_TOKEN` is required. It must have `Contents: Read and write` permission on the destination repositories.

To add another mirror:

```json
{
  "name": "example",
  "source": "upstream-owner/repository",
  "destination": "erseco/repository",
  "enabled": true,
  "prune": false
}
```

- `prune: false`: update/create upstream branches and tags, but keep destination-only branches and tags.
- `prune: true`: also delete destination-only branches and tags.

> [!WARNING]
> Existing destination branches or tags with the same name as upstream refs can still be force-updated. Use destination repositories as managed mirrors.

Only Git branches, tags, and their commit history are mirrored. Issues, pull requests, releases, repository settings, and other GitHub metadata are not synchronized.
