#!/usr/bin/env bash
# Publishes the run's screenshots and test log as release assets, so the
# evidence can be downloaded without a signed-in browser session.
set -eu
TAG="${1:?tag}"
SRC="${2:-artifacts}"
export GH_TOKEN="${GH_TOKEN:-${GITHUB_TOKEN:-}}"
gh release create "$TAG" --title "Device evidence $TAG" --notes "Screenshots and test log from the device run." >/dev/null 2>&1 || true
FILES=()
for f in "$SRC"/test.log "$SRC"/logcat.txt "$SRC"/screens/*.png; do
  [ -f "$f" ] && FILES+=("$f")
done
if [ ${#FILES[@]} -gt 0 ]; then
  gh release upload "$TAG" "${FILES[@]}" --clobber || echo "upload had failures"
fi
echo "published $TAG: ${#FILES[@]} files"
