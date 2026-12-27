#!/usr/bin/env bash
# Build the patched ofono-binder-plugin and NetworkManager wwan library into overlay/. Needs docker and git.
set -euo pipefail
ROOT=$(dirname "$(dirname "$(readlink -f "$0")")")
W=$ROOT/workdir/libs
rm -rf "$W"; mkdir -p "$W"; cp -r "$ROOT/patches" "$ROOT/libs/compile.sh" "$W"/
fetch() { # $1 = directory, $2 = url, $3 = commit
    git init -q "$W/$1"
    git -C "$W/$1" fetch -q --depth 1 "$2" "$3"
    git -C "$W/$1" checkout -q FETCH_HEAD
}
UB=https://gitlab.com/ubports/development/core/packaging
fetch ofono-binder-plugin https://github.com/mer-hybris/ofono-binder-plugin.git b926054213738d758d6e7dd7b8bc03c2fb113db1
fetch ofono-packaging $UB/ofono-binder-plugin.git 2b07695005935c0cd942bbce9b3b1f664973343c
fetch network-manager $UB/network-manager.git e852fbdcd27e67a2fd428fd6792831f5224878d2
docker build -q -t fogos-libs "$ROOT/libs"
docker run --rm -u "$(id -u):$(id -g)" -e HOME=/tmp -v "$ROOT:$ROOT" fogos-libs sh "$W/compile.sh" "$W" "$ROOT/overlay/system"
