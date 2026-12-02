#!/bin/bash
# Build a dog-sitter sheet edition: ./build.sh winter   (or summer)
# Reads editions/<edition>.txt and writes build/Dog_Sitter_Info_Sheet-<edition>.md and .pdf
set -euo pipefail
cd "$(dirname "$0")"

EDITION="${1:?usage: ./build.sh <edition>   (e.g. winter, summer)}"
LIST="editions/$EDITION.txt"
[[ -f "$LIST" ]] || { echo "No such edition: $LIST" >&2; exit 1; }

mkdir -p build
OUT="build/Dog_Sitter_Info_Sheet-$EDITION"
: > "$OUT.md"

while IFS= read -r line; do
    name="${line%%#*}"              # strip comments
    name="$(echo "$name" | xargs)"  # trim whitespace
    [[ -z "$name" ]] && continue
    f="sections/$name.md"
    [[ -f "$f" ]] || { echo "Missing section: $f" >&2; exit 1; }
    cat "$f" >> "$OUT.md"
    printf '\n' >> "$OUT.md"
    echo "  + $name"
done < "$LIST"

pandoc "$OUT.md" -o "$OUT.pdf"
echo "Built $OUT.pdf"
