#!/usr/bin/env bash
set -euo pipefail

for arg in "$@"; do
  [[ $arg != -- ]] || break
  if [[ $arg == --keyfile || $arg == --keyfile=* || $arg =~ ^-[tv]*k ]]; then
    exec nvfetcher "$@"
  fi
done

set +x
if ! github_token=$(gh auth token --hostname github.com 2>/dev/null) || [[ -z $github_token ]]; then
  exec nvfetcher "$@"
fi

keyfile=$(mktemp "$PWD/.nvfetcher-keyfile.XXXXXXXXXX")
trap 'rm -f -- "$keyfile"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
printf '[keys]\n"github.com" = "%s"\n' "$github_token" > "$keyfile"
unset github_token

nvfetcher --keyfile "$keyfile" "$@"
