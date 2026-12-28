#!/bin/sh
# Publish curated reader files only on the owner's dedicated Netlify branch.
set -eu
[ "${CONTEXT:-}" = branch-deploy ] && [ "${BRANCH:-}" = main ] &&
    [ "${SITE_ID:-}" = e56cfbce-b35f-4997-b755-7f3d50b0b321 ] ||
    { echo "Unexpected deployment target" >&2; exit 1; }

for host in korn-reading.netlify.app main--korn-reading.netlify.app; do
    code=$(curl -q -sS --retry 2 --max-time 15 -o /dev/null -w '%{http_code}' "https://$host/")
    [ "$code" = 401 ] || { echo "Private access check failed ($code)" >&2; exit 1; }
done

out=netlify-public
images=assets/comic-storyboards
[ -d "$out" ] && [ ! -L "$out" ] || exit 1
mkdir -p "$out/$images"
set -- "$images"/SB-[0-9][0-9][0-9].webp
[ "$#" -ge 71 ] || exit 1
for file in index.html manifest.json THIRD-PARTY-NOTICES.txt "$@"; do
    [ -s "$file" ] && [ ! -L "$file" ] || exit 1
    cp "$file" "$out/$file"
done
