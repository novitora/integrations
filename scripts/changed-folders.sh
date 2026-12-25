#!/usr/bin/env bash
# Print the platform folders a change touches, as a JSON array of {folder, kind} for the job matrix.
#
# Usage: scripts/changed-folders.sh [<base commit>]
#   scripts/changed-folders.sh            every folder
#   scripts/changed-folders.sh "$BASE"    the folders changed since the base
#
# A change in shared/, scripts/ or the workflows can break any folder, so it prints them all. A folder without a
# package file is an error: nothing would check it.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
# shellcheck source=scripts/lib.sh
source scripts/lib.sh

all_folders() {
  local path name
  for path in */; do
    name="${path%/}"
    [[ -d "$name" && "$NOT_PLATFORMS" != *" $name "* ]] && echo "$name"
  done
  return 0
}

base="${1:-}"
[[ "$base" =~ ^0+$ ]] && base=""
if [[ -z "$base" ]]; then
  folders="$(all_folders)"
else
  git cat-file -e "$base^{commit}" 2>/dev/null || die "commit $base is not in this checkout"
  changed="$(git -c core.quotePath=false diff --name-only --no-renames "$base"...HEAD)"
  if grep -qE '^(shared|scripts|\.github/workflows)/' <<<"$changed"; then
    folders="$(all_folders)"
  else
    folders="$(sed -n 's|^\([^/]*\)/.*|\1|p' <<<"$changed" | sort -u)"
  fi
fi

result='[]'
while IFS= read -r name; do
  # .github, or a folder this change deletes.
  [[ -n "$name" && "$name" != .* && -d "$name" ]] || continue
  is_folder_name "$name" || die "$name: a folder's name is lower case, with digits and hyphens"
  kind="$(kind_of "$name")"
  [[ -n "$kind" ]] || die "$name has no package.json, pyproject.toml or composer.json"
  result="$(jq -c --arg folder "$name" --arg kind "$kind" '. + [{folder: $folder, kind: $kind}]' <<<"$result")"
done <<<"$folders"
echo "$result"
