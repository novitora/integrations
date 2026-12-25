#!/usr/bin/env bash
# Test the scripts in scratch repositories, without the internet.
#
# Usage: scripts/tests/run.sh
set -euo pipefail
source_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "${work:?}"' EXIT
failed=0

check() { # check <what> <expected> <got>
  if [[ "$2" == "$3" ]]; then
    echo "ok   $1"
  else
    printf 'FAIL %s\n  expected: %s\n  got:      %s\n' "$1" "$2" "$3"
    failed=1
  fi
}

refuses() { # refuses <what> <words of the error> <command...>
  local what="$1" words="$2" output
  shift 2
  if output="$("$@" 2>&1)"; then
    check "$what" "a refusal" "it passed: $output"
  elif [[ "$output" == *"$words"* ]]; then
    echo "ok   $what"
  else
    check "$what" "$words" "$output"
  fi
}

commit() { git add -A && git commit -qm "$1" && git rev-parse HEAD; }

mkdir -p "$work/repo/scripts" "$work/repo/shared" "$work/repo/.github/workflows"
cp "$source_dir"/*.sh "$work/repo/scripts/"
cd "$work/repo"
git init -q -b main
git config user.name Test
git config user.email test@example.com
git config commit.gpgsign false
echo '{}' >shared/actions.json
mkdir alpha beta gamma
echo '{"version": "1.2.3"}' >alpha/package.json
printf '[project]\nname = "beta"\nversion = "0.4.0"\n' >beta/pyproject.toml
echo '{"version": "2.0.0"}' >gamma/composer.json
start="$(commit start)"
all='[{"folder":"alpha","kind":"node"},{"folder":"beta","kind":"python"},{"folder":"gamma","kind":"php"}]'

check "no base: every folder" "$all" "$(scripts/changed-folders.sh)"
check "a base of zeros: every folder" "$all" "$(scripts/changed-folders.sh 0000000000000000000000000000000000000000)"

echo x >beta/file && commit beta >/dev/null
check "one folder changed: that one" '[{"folder":"beta","kind":"python"}]' "$(scripts/changed-folders.sh "$start")"

base="$(git rev-parse HEAD)"
echo x >README.md && commit readme >/dev/null
check "a file at the top: none" '[]' "$(scripts/changed-folders.sh "$base")"

for path in shared/actions.json scripts/new.sh .github/workflows/ci.yml; do
  base="$(git rev-parse HEAD)"
  echo '{"a": 1}' >"$path" && commit "$path" >/dev/null
  check "$path changed: every folder" "$all" "$(scripts/changed-folders.sh "$base")"
done

base="$(git rev-parse HEAD)"
git mv alpha/package.json gamma/package.json && rm -rf alpha && commit move >/dev/null
check "a folder deleted, a file moved: the one that is left" '[{"folder":"gamma","kind":"node"}]' "$(scripts/changed-folders.sh "$base")"
git reset -q --hard "$base"

base="$(git rev-parse HEAD)"
mkdir delta && echo x >delta/file && commit delta >/dev/null
refuses "a folder without a package file" "delta has no package.json" scripts/changed-folders.sh "$base"
refuses "the same without a base" "delta has no package.json" scripts/changed-folders.sh
git reset -q --hard "$base"
# shellcheck disable=SC2016 # the name itself is the test
mkdir 'Bad$(id)' && echo '{}' >'Bad$(id)/package.json' && commit bad >/dev/null
refuses "a folder with a strange name" "a folder's name is lower case" scripts/changed-folders.sh "$base"
git reset -q --hard "$base"
refuses "a base that is not there" "not in this checkout" scripts/changed-folders.sh 1111111111111111111111111111111111111111

export MAIN=main
check "a tag of a node folder" $'folder=alpha\nkind=node\nversion=1.2.3' "$(TAG=alpha-v1.2.3 scripts/release-target.sh)"
if python3 -c 'import tomllib' 2>/dev/null; then
  check "a tag of a python folder" $'folder=beta\nkind=python\nversion=0.4.0' "$(TAG=beta-v0.4.0 scripts/release-target.sh)"
fi
check "a tag of a php folder" $'folder=gamma\nkind=php\nversion=2.0.0' "$(TAG=gamma-v2.0.0 scripts/release-target.sh)"
refuses "a version that is not in the package file" "says 1.2.3" env TAG=alpha-v1.2.4 scripts/release-target.sh
refuses "a tag without a folder" "is not <folder>-v<version>" env TAG=v1.2.3 scripts/release-target.sh
refuses "a tag of a folder that is not there" "there is no folder" env TAG=omega-v1.0.0 scripts/release-target.sh
refuses "a tag that climbs out" "is not a platform's folder" env TAG=../alpha-v1.2.3 scripts/release-target.sh
refuses "a tag of shared" "is not a platform's folder" env TAG=shared-v1.0.0 scripts/release-target.sh
git switch -qc side && echo y >alpha/file && commit side >/dev/null
refuses "a commit that is not on main" "is not on main" env TAG=alpha-v1.2.3 scripts/release-target.sh
git switch -q main

refuses "a folder without a README" "has no README.md" scripts/check-folder.sh alpha
echo x >alpha/README.md
refuses "a folder without a lock file" "has no package-lock.json" scripts/check-folder.sh alpha
refuses "check-folder with a path" "is not a platform's folder" scripts/check-folder.sh ../repo

# gh, as the two scripts call it.
mkdir "$work/bin"
cat >"$work/bin/gh" <<'GH'
#!/usr/bin/env bash
echo "$*" >>"$GH_LOG"
case "$1 $2" in
"api "*/deployment-branch-policies) echo "$GH_ADMITS" ;;
"api "*) [[ "$GH_ANSWER" != missing ]] && echo "$GH_ANSWER" ;;
"release view") [[ "$GH_ANSWER" != missing ]] && echo "$GH_ANSWER" ;;
esac
GH
chmod +x "$work/bin/gh"
export PATH="$work/bin:$PATH" GITHUB_REPOSITORY=o/r GH_LOG="$work/log" TAG=alpha-v1.2.3
mkdir built && touch built/a.zip built/b.zip
# npm, whose build leaves what $BUILD says.
cat >"$work/bin/npm" <<'NPM'
#!/usr/bin/env bash
[[ "$*" != "run build" ]] || { mkdir release && cd release && eval "$BUILD"; }
NPM
chmod +x "$work/bin/npm"
echo '{}' >alpha/package-lock.json
mkdir alpha/scripts && echo '#!/bin/sh' >alpha/scripts/publish.sh
refuses "a publish.sh that cannot run" "publish.sh is not executable" env BUILD="touch a.zip" scripts/check-folder.sh alpha
chmod +x alpha/scripts/publish.sh
refuses "a build that leaves nothing" "left nothing" env BUILD=true scripts/check-folder.sh alpha
refuses "a build that leaves a folder" "more than plain files" env BUILD="touch a.zip; mkdir dist" scripts/check-folder.sh alpha
refuses "a release folder that is a link" "more than plain files" env BUILD="cd ..; rmdir release; mkdir -p dist/sub; ln -s dist release" scripts/check-folder.sh alpha
refuses "a build that leaves a hidden file" "more than plain files" env BUILD="touch a.zip .env" scripts/check-folder.sh alpha
check "a build that leaves files" "alpha: all steps passed; a release would hold a.zip b.zip" "$(BUILD="touch a.zip b.zip" scripts/check-folder.sh alpha | tail -1)"

refuses "no environment" "does not exist yet" env GH_ANSWER=missing scripts/check-environment.sh alpha
refuses "an open environment" "any branch may use" env GH_ANSWER=false scripts/check-environment.sh alpha
for admits in "branch main" "tag *-v*" "tag beta-v*.*.*" "tag alpha-v*.*.*, branch main" ""; do
  refuses "an environment that admits \"$admits\"" "has to admit only the tags alpha-v" env GH_ANSWER=true GH_ADMITS="$admits" scripts/check-environment.sh alpha
done
check "a locked environment" "the environment alpha exists and admits only the tags alpha-v*.*.*" "$(GH_ANSWER=true GH_ADMITS="tag alpha-v*.*.*" scripts/check-environment.sh alpha)"
: >"$GH_LOG"
check "a release that is out stays" "the release alpha-v1.2.3 is already out" "$(GH_ANSWER=false scripts/write-release.sh built)"
check "nothing is written then" "0" "$(grep -c create "$GH_LOG" || true)"
GH_ANSWER=missing scripts/write-release.sh built --latest=false
check "a new release gets its files at once" "release create alpha-v1.2.3 built/a.zip built/b.zip --verify-tag --title alpha-v1.2.3 --generate-notes --latest=false" "$(grep create "$GH_LOG")"
: >"$GH_LOG"
GH_ANSWER=true scripts/write-release.sh built
check "a broken-off draft is replaced" "release delete alpha-v1.2.3 --yes" "$(grep delete "$GH_LOG")"

exit "$failed"
