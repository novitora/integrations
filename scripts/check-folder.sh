#!/usr/bin/env bash
# Install, lint, test and build one platform's folder. The checks and the release job run the same.
#
# Usage: scripts/check-folder.sh <folder>
#
# The build has to leave the files of a release in <folder>/release/. Install scripts of packages never run.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
# shellcheck source=scripts/lib.sh
source scripts/lib.sh

folder="${1:?usage: check-folder.sh <folder>}"
is_folder_name "$folder" || die "$folder is not a platform's folder"
[[ -d "$folder" ]] || die "there is no folder $folder"
[[ -f "$folder/README.md" ]] || die "$folder has no README.md"

kind="$(kind_of "$folder")"
case "$kind" in
node) lock=package-lock.json ;;
python) lock=uv.lock ;;
php) lock=composer.lock ;;
*) die "$folder has no package.json, pyproject.toml or composer.json" ;;
esac
[[ -f "$folder/$lock" ]] || die "$folder has no $lock"
version_of "$folder" >/dev/null || die "$folder has no version in its package file"
[[ ! -e "$folder/scripts/publish.sh" || -x "$folder/scripts/publish.sh" ]] || die "$folder/scripts/publish.sh is not executable"

step() {
  echo "::group::$folder: $*"
  "$@"
  echo "::endgroup::"
}

cd "$folder"
rm -rf release
case "$kind" in
node)
  step npm ci --ignore-scripts --no-audit --no-fund
  step npm run lint
  step npm test
  step npm run build
  ;;
python)
  step uv sync --locked
  step uv run --locked ruff check .
  step uv run --locked pytest
  step scripts/build.sh
  ;;
php)
  step composer install --no-interaction --no-progress --no-scripts --no-plugins
  step composer run lint
  step composer run test
  step composer run build
  ;;
esac

[[ -d release && -n "$(ls -A release)" ]] || die "the build of $folder left nothing in $folder/release/"
# GitHub takes only files into a release, and a hidden one would be left out without a word.
[[ -z "$(find release/ -mindepth 1 -maxdepth 1 \( ! -type f -o -name '.*' \))" ]] || die "the build of $folder left more than plain files in $folder/release/"
echo "$folder: all steps passed; a release would hold $(find release/ -mindepth 1 -maxdepth 1 -exec basename {} \; | sort | paste -sd ' ' -)"
