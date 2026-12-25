#!/usr/bin/env bash
# Write the release of a tag on GitHub, with the built files.
#
# Usage: GH_TOKEN=... TAG=make-v1.2.3 scripts/write-release.sh <folder with the files> [<more options of gh release create>...]
#
# A release cannot be changed once it is out, so the files are added while it is still a draft (gh does that when
# it gets them in one call). Safe to run again: when the release is out, it says so.
set -euo pipefail

files="${1:?usage: write-release.sh <folder with the files>}"
shift
tag="${TAG:?set TAG to the release tag}"

state="$(gh release view "$tag" --json isDraft --jq .isDraft 2>/dev/null || echo none)"
if [[ "$state" == false ]]; then
  echo "the release $tag is already out"
  exit 0
fi
# A draft left by a run that broke off.
[[ "$state" == true ]] && gh release delete "$tag" --yes

gh release create "$tag" "$files"/* --verify-tag --title "$tag" --generate-notes "$@"
