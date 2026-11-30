#!/bin/sh
# Pin every workflow template to the commit of a release tag of this repo.
#
#   scripts/pin-templates.sh v1.0.0
#
# It rewrites each "uses: McIndi/.github/...@REF" line in
# workflow-templates/ to "@<commit SHA> # v1.0.0". Run it after you push
# the tag, then commit the result through a PR.
set -eu

tag=${1:?usage: scripts/pin-templates.sh vX.Y.Z}
case $tag in
  v[0-9]*.[0-9]*.[0-9]*) ;;
  *) echo "Use a full version tag such as v1.0.0, not $tag" >&2; exit 1 ;;
esac

sha=$(git rev-parse --verify "refs/tags/$tag^{commit}")

for f in workflow-templates/*.yml; do
  sed -i.bak -E "s#(uses: McIndi/\.github/\.github/workflows/[A-Za-z0-9_.-]+\.yml)@[^ ]+( \#.*)?\$#\1@$sha \# $tag#" "$f"
  rm -f "$f.bak"
done

grep -n 'uses: McIndi/' workflow-templates/*.yml
