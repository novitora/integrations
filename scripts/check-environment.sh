#!/usr/bin/env bash
# Stop a release whose environment is missing or lets in more than its own release tags.
#
# Usage: GH_TOKEN=... GITHUB_REPOSITORY=owner/name scripts/check-environment.sh <folder>
#
# GitHub makes a missing environment by itself when a job names it, without any rule. So the job before the
# release looks first: the environment has to exist and admit the tags <folder>-v*.*.*, and nothing else.
set -euo pipefail

folder="${1:?usage: check-environment.sh <folder>}"
repository="${GITHUB_REPOSITORY:?set GITHUB_REPOSITORY}"

chosen_refs_only="$(gh api "repos/$repository/environments/$folder" --jq '.deployment_branch_policy.custom_branch_policies == true')" || {
  echo "error: the environment $folder does not exist yet; a maintainer has to make it before the first release" >&2
  exit 1
}
[[ "$chosen_refs_only" == true ]] || {
  echo "error: any branch may use the environment $folder; it has to admit only the tags $folder-v*.*.*" >&2
  exit 1
}
admitted="$(gh api "repos/$repository/environments/$folder/deployment-branch-policies" --jq '[.branch_policies[] | "\(.type) \(.name)"] | join(", ")')"
[[ "$admitted" == "tag $folder-v*.*.*" ]] || {
  echo "error: the environment $folder admits \"$admitted\"; it has to admit only the tags $folder-v*.*.*" >&2
  exit 1
}
echo "the environment $folder exists and admits only the tags $folder-v*.*.*"
