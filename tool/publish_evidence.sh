#!/usr/bin/env bash
# Publishes the run's screenshots and test log to a dedicated branch so the
# evidence is readable from outside CI (artifacts need a signed-in download).
set -eu
BRANCH="${1:?branch}"
SRC="${2:-artifacts}"
git config user.name "device-tests"
git config user.email "device-tests@users.noreply.github.com"
STAGE=$(mktemp -d)
cp -r "$SRC" "$STAGE/evidence"
git checkout --orphan "tmp-$BRANCH"
git rm -rq --cached . >/dev/null 2>&1 || true
rm -rf ./* ./.[!.]* 2>/dev/null || true
cp -r "$STAGE/evidence/." .
printf 'device run %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" > RUN.txt
git add -A
git commit -qm "device evidence: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
git push -f origin "HEAD:$BRANCH"
