#!/bin/sh
# Fetches the files of the CSL project that the checks read, each repository at
# the commit that the tests are made for.
#
#   scripts/fetch-data.sh <directory>
#
# These files have their own licences, see docs/testing.md. Do not commit them.
set -eu

[ $# -eq 1 ] || { echo "usage: $0 <directory>" >&2; exit 2; }
mkdir -p "$1"

fetch() {
	git init --quiet "$1"
	git -C "$1" fetch --quiet --depth 1 "https://github.com/citation-style-language/${1##*/}" "$2"
	git -C "$1" checkout --quiet --detach FETCH_HEAD
	echo "$1 is at $(git -C "$1" rev-parse HEAD)"
}

fetch "$1/test-suite" 6eefc5b07c6969ab8999e48542acbcc131cba864
fetch "$1/styles" e49c8ee83e9a3ca08936010dcba24f6dc3987c20
fetch "$1/locales" 3d449eb4123edceeb380795f1e6137e6026801da
