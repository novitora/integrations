# shellcheck shell=bash
# Sourced by the scripts beside it: what counts as a platform's folder, and which kind it is.

# Folders at the top that are not a platform.
readonly NOT_PLATFORMS=" scripts shared "

die() {
  echo "error: $*" >&2
  exit 1
}

# is_folder_name <name>: lower case, digits and hyphens, starting with a letter. Keeps a name from an event
# (a tag, a changed path) harmless before it is used as a path.
is_folder_name() {
  [[ "$1" =~ ^[a-z][a-z0-9]*(-[a-z0-9]+)*$ && "$NOT_PLATFORMS" != *" $1 "* ]]
}

# kind_of <folder>: node, python or php, by its package file. Prints nothing when it has none.
kind_of() {
  if [[ -f "$1/package.json" ]]; then
    echo node
  elif [[ -f "$1/pyproject.toml" ]]; then
    echo python
  elif [[ -f "$1/composer.json" ]]; then
    echo php
  fi
}

# version_of <folder>: the version in its package file.
version_of() {
  case "$(kind_of "$1")" in
  node) jq -er '.version' "$1/package.json" ;;
  python) python3 -I -c 'import sys, tomllib; print(tomllib.load(open(sys.argv[1], "rb"))["project"]["version"])' "$1/pyproject.toml" ;;
  php) jq -er '.version' "$1/composer.json" ;;
  *) return 1 ;;
  esac
}
