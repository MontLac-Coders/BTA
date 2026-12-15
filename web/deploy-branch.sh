#!/usr/bin/env bash
# Rebuild the web version and publish it to GitHub Pages via the
# gh-pages branch (classic Pages source; no Actions workflow needed).
# The live site is https://montlac-coders.github.io/BTA/
set -euo pipefail
cd "$(dirname "$0")/.."

./web/build.sh

export GIT_INDEX_FILE="${TMPDIR:-/tmp}/bta-pages.index"
trap 'rm -f "$GIT_INDEX_FILE"' EXIT
rm -f "$GIT_INDEX_FILE"
git read-tree --empty
for f in web/dist/*; do
  [ -f "$f" ] || continue
  sha=$(git hash-object -w "$f")
  git update-index --add --cacheinfo "100644,$sha,$(basename "$f")"
done
tree=$(git write-tree)
commit=$(printf 'Deploy BTA web build (GitHub Pages)\n\nSource: %s\n' "$(git rev-parse --short HEAD)" | git commit-tree "$tree")
git update-ref refs/heads/gh-pages "$commit"
git push origin gh-pages
echo "Pushed gh-pages @ $commit — Pages rebuilds in about a minute."
