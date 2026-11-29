#!/usr/bin/env bash
#
# Fails if two Tectonic workspaces in the repo share an [[output]] name, if a
# workspace has none, or if its entry file is not src/<output name>.tex.
# Output names must be unique because they name the uploaded CI artifacts, and
# the entry file must match because LaTeX Workshop, diff.sh and badness all
# derive the PDF name from the root file name.
#
# Usage (from anywhere in the repo):
#   bash scripts/check-output-names.sh

set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
root=$PWD

# one "<output name><TAB><workspace dir>" line per workspace
list=""
status=0

for f in $(git ls-files '*Tectonic.toml'); do
    dir=$(dirname "$f")
    if name=$(cd "$dir" && bash "$root/scripts/output-name.sh" 2>/dev/null); then
        list+="$name"$'\t'"$dir"$'\n'
        if [[ ! -f $dir/src/$name.tex ]]; then
            echo "ERROR: $f: entry file $dir/src/$name.tex not found" >&2
            echo "  the entry file must be named after the output ('$name')" >&2
            status=1
        elif ! grep -q "\"$name.tex\"" "$f"; then
            echo "ERROR: $f: inputs must contain \"$name.tex\"" >&2
            status=1
        fi
    else
        echo "ERROR: $f: no [[output]] name found" >&2
        status=1
    fi
done

for name in $(cut -f1 <<<"$list" | sort | uniq -d); do
    echo "ERROR: output name '$name' is used by more than one workspace:" >&2
    awk -F'\t' -v n="$name" '$1 == n { print "  " $2 }' <<<"$list" >&2
    status=1
done

exit "$status"
