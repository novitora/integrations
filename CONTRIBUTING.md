# Contributing

Bug reports and pull requests are welcome. For anything larger than a fix, open an issue first so we can agree on the approach.

## A folder for each platform

Each folder stands on its own: nothing in it may import from another folder. The name is the platform's, in lower case with hyphens, and it is also the first part of the folder's release tags.

A folder has:

- a `README.md`: what the integration does, how to set it up, how to work on it
- one package file with the version, and its lock file
- tests that run without a key and without the internet
- the three steps below

| Package file and lock file | Lint | Test | Build |
|---|---|---|---|
| `package.json`, `package-lock.json` | `npm run lint` | `npm test` | `npm run build` |
| `pyproject.toml`, `uv.lock` | `uv run --locked ruff check .` | `uv run --locked pytest` | `scripts/build.sh` in the folder |
| `composer.json`, `composer.lock` | `composer run lint` | `composer run test` | `composer run build` |

The build leaves the files a release consists of in `release/` inside the folder: plain files, no folders and no hidden ones, and nothing else. Packages are installed without their install scripts.

`shared/` is the one place for the names and texts of our actions, the logos and the addresses of the sample files. A folder copies what it needs from there when it is built.

Run what the checks run, from the top folder:

```sh
scripts/check-folder.sh <folder>
scripts/tests/run.sh
```

A pull request runs the steps of the folders it changes. A change in `shared/`, `scripts/` or the workflows runs all of them.

A new folder also gets its line in `.github/dependabot.yml`.

## Commits and releases

Commit messages and the titles of pull requests follow [Conventional Commits](https://www.conventionalcommits.org/) with the folder as the scope, such as `fix(make): send the file name`.

A release starts with a tag on a commit of `main`: `<folder>-v<version>`, the same version as in the package file. The tag cannot be moved or deleted afterwards. The release job checks the folder again, builds it, runs the folder's own `scripts/publish.sh` when there is one, and writes the release on GitHub with the built files. It runs in the environment named after the folder, which only that folder's tags may use, so a folder can be released once its environment exists.

A store that takes GitHub's own short sign-in (OIDC) needs no key, and that is the first choice. Any other key is a secret of the folder's environment, and `scripts/publish.sh` gets it only when the step "Publish to the platform's store" in `.github/workflows/release.yml` names it. The names there today: `CHROME_SERVICE_ACCOUNT_KEY`, `EDGE_CLIENT_ID`, `EDGE_API_KEY`, `WEB_EXT_API_KEY` and `WEB_EXT_API_SECRET` for `browser-extension`, `OVSX_PAT` for `vscode`, `SVN_USERNAME` and `SVN_PASSWORD` for `wordpress`. Add another name there before the folder's first tag, because a tag always runs the workflow as it was at that commit. Let the script stop at once when its key is empty: `: "${OVSX_PAT:?}"`.

`scripts/publish.sh` gets the folder `release/` and has to be safe to run twice: a second run for a version that is already in the store says so and ends well.
