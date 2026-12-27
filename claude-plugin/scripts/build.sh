#!/usr/bin/env bash
# Packs the files of the plugin, without its tests, as release/novitora-claude-plugin-<version>.zip.
#
# Usage: npm run build
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

version="$(node -p 'JSON.parse(require("node:fs").readFileSync("package.json", "utf8")).version')"
mkdir -p release
zip -q -X -r "release/novitora-claude-plugin-$version.zip" .claude-plugin .mcp.json skills README.md LICENSE
