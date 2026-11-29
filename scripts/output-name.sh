#!/usr/bin/env bash
#
# Prints the name of the first [[output]] in ./Tectonic.toml. Tectonic writes
# that output to build/<name>/<name>.pdf.
#
# Usage (from a Tectonic workspace):
#   name=$(bash scripts/output-name.sh)

set -euo pipefail

name=$(
    tr -d '\r' <Tectonic.toml | awk '
        /^\[\[output\]\]/ { in_output = 1; next }
        /^\[/             { in_output = 0 }
        in_output && /^name[ \t]*=/ {
            sub(/^[^"]*"/, "")
            sub(/".*$/, "")
            print
            exit
        }'
)

[[ -n $name ]] || {
    echo "ERROR: no [[output]] name found in Tectonic.toml" >&2
    exit 1
}

echo "$name"
