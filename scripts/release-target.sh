#!/usr/bin/env bash
# Find out what a release tag stands for, and refuse one that must not be released.
#
# Usage: TAG=make-v1.2.3 scripts/release-target.sh
#
# Prints folder=, kind= and version= for $GITHUB_OUTPUT. The tag's version has to be the one in the folder's
# package file, and the tagged commit has to be on main, so nothing is released that skipped the checks.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
# shellcheck source=scripts/lib.sh
source scripts/lib.sh

tag="${TAG:?set TAG to the release tag}"
[[ "$tag" =~ ^(.+)-v([0-9]+\.[0-9]+\.[0-9]+)$ ]] || die "$tag is not <folder>-v<version>"
folder="${BASH_REMATCH[1]}"
version="${BASH_REMATCH[2]}"
is_folder_name "$folder" || die "$folder is not a platform's folder"
[[ -d "$folder" ]] || die "there is no folder $folder"

in_file="$(version_of "$folder")" || die "$folder has no version in its package file"
[[ "$in_file" == "$version" ]] || die "$tag, but the package file of $folder says $in_file"
git merge-base --is-ancestor HEAD "${MAIN:-origin/main}" || die "the commit of $tag is not on main"

printf 'folder=%s\nkind=%s\nversion=%s\n' "$folder" "$(kind_of "$folder")" "$version"
