#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd "$(dirname "$0")" && pwd)
SCRIPT_NAME=${0##*/}
OUTPUT=${1:-"$SCRIPT_DIR/ksuhotspot.zip"}

case "$OUTPUT" in
    /*) ;;
    *) OUTPUT="$(pwd)/$OUTPUT" ;;
esac

OUTPUT_NAME=${OUTPUT##*/}

if ! command -v zip >/dev/null 2>&1; then
    printf '%s\n' "Error: zip is required to build the module archive." >&2
    exit 1
fi

rm -f "$OUTPUT"
cd "$SCRIPT_DIR"

zip -r -q "$OUTPUT" . \
    -x "$SCRIPT_NAME" "*/$SCRIPT_NAME" \
       "$OUTPUT_NAME" "*/$OUTPUT_NAME" \
       '*.zip' '*/*.zip' \
       '.DS_Store' '*/.DS_Store' \
       '._*' '*/._*' \
       '.Spotlight-V100' '.Spotlight-V100/*' '*/.Spotlight-V100' '*/.Spotlight-V100/*' \
       '.Trashes' '.Trashes/*' '*/.Trashes' '*/.Trashes/*' \
       '.Trash' '.Trash/*' '*/.Trash' '*/.Trash/*' \
       '.fseventsd' '.fseventsd/*' '*/.fseventsd' '*/.fseventsd/*' \
       '__MACOSX' '__MACOSX/*' '*/__MACOSX' '*/__MACOSX/*' \
       '.git' '.git/*' '*/.git' '*/.git/*'

printf 'Created %s\n' "$OUTPUT"
