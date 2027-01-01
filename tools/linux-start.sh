#!/usr/bin/env bash
# Start Buffas Bilverkstad. Without arguments the game list opens: click Add Game... and choose the game folder.
#   ./buffas-bilverkstad                     game list
#   ./buffas-bilverkstad /path/to/game       start the game directly
HERE=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
ARGS=(--themepath="$HERE/data" --extrapath="$HERE/data")
if [[ -d ${1:-} ]]; then
	GAME=$1
	shift
	exec "$HERE/data/scummvm" "${ARGS[@]}" --path="$GAME" "$@" garygadget1-win-sv
fi
exec "$HERE/data/scummvm" "${ARGS[@]}" "$@"
