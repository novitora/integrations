# AGENTS.md

`novitora/integrations`: the source of Novitora's integrations, one folder for each platform. Several people and agents work here at the same time, each in one folder.

## Commands

- `scripts/check-folder.sh <folder>`: install, lint, test and build one folder, as the checks do.
- `scripts/tests/run.sh`: the tests of the scripts themselves.
- `actionlint`, `shellcheck scripts/*.sh scripts/tests/*.sh` and `zizmor --offline .` after a change to a workflow or a script.

## Rules

- [CONTRIBUTING.md](CONTRIBUTING.md) says what a folder has to have and how a release works. Stay in your folder; a change to `shared/`, `scripts/` or a workflow is a pull request of its own.
- Names, texts and first fields of the actions come from `shared/actions.json`. Do not invent others: the same tool has the same name on every platform.
- `main` changes only by pull request with the check `CI` green, and only by squash merge. The title of the pull request becomes the commit.
- Tests call only a local address and use made-up keys. No API key, token or customer's file in the repository, a test or a log.
- Values from an event (a tag, a branch, a title) reach a script through `env:`, never inside `run:`.
- Actions are pinned to a full commit, with the version as a comment. Only GitHub's own actions and `astral-sh/setup-uv` are allowed here.
- The table in `README.md` lists what is live. A row appears when the listing is public, never before.
- Everything here is public: plain words, no internal notes, no names of people.

## Ownership

Published by Uptraff Ltd (https://novitora.com). The licence covers this code and its documentation, not the Novitora service, its API, name or logos: [NOTICE](NOTICE).
