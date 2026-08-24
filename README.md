# Git Mirror Automation

[![Mirror repositories](https://github.com/erseco/git-mirror-automation/actions/workflows/mirror.yml/badge.svg)](https://github.com/erseco/git-mirror-automation/actions/workflows/mirror.yml)
[![GitHub last commit](https://img.shields.io/github/last-commit/erseco/git-mirror-automation)](https://github.com/erseco/git-mirror-automation/commits/main)

Keeps GitHub forks synchronized with their upstream repositories.

It mirrors all branches and tags, force-updates changed refs, and removes destination refs that no longer exist upstream.

## Mirrors

| Source | Destination |
| --- | --- |
| [`exelearning/exelearning`](https://github.com/exelearning/exelearning) | [`erseco/exelearning`](https://github.com/erseco/exelearning) |
| [`exelearning/moodle-mod_exelearning`](https://github.com/exelearning/moodle-mod_exelearning) | [`erseco/moodle-mod_exelearning`](https://github.com/erseco/moodle-mod_exelearning) |
| [`exelearning/wp-exelearning`](https://github.com/exelearning/wp-exelearning) | [`erseco/wp-exelearning`](https://github.com/erseco/wp-exelearning) |

The list is configured in [`mirrors.json`](mirrors.json).

## Usage

The workflow runs automatically every hour at minute `17` and can also be launched manually from:

[**Actions → Mirror repositories → Run workflow**](https://github.com/erseco/git-mirror-automation/actions/workflows/mirror.yml)

A repository secret named `MIRROR_TOKEN` is required. It must have `Contents: Read and write` permission on the destination repositories.

To add another mirror, add an entry to [`mirrors.json`](mirrors.json):

```json
{
  "name": "example",
  "source": "upstream-owner/repository",
  "destination": "erseco/repository",
  "enabled": true
}
```

> [!WARNING]
> Destination repositories are treated as read-only mirrors. Branches and tags not present in the source may be overwritten or deleted.

Only Git branches, tags, and their commit history are mirrored. Issues, pull requests, releases, repository settings, and other GitHub metadata are not synchronized.
