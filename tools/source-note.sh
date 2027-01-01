#!/usr/bin/env bash
# Print the SOURCE.txt that goes in every package (the GPL's pointer to the source).
#   tools/source-note.sh <version tag>
set -euo pipefail
cat <<EOF
Buffas Bilverkstad $1: ScummVM 2026.4.0 (Director engine only) with the patches from
https://github.com/Sighalong/BuffasBilverkstad (tag $1), licensed GPL-3.0-or-later (see LICENSE).
Complete corresponding source: that tag, https://github.com/scummvm/scummvm/archive/refs/tags/v2026.4.0.tar.gz
and SDL2 (zlib license, https://libsdl.org); build with ./build.sh from the repository.
No game data is included. You need your own copy of Mulle Meck bygger bilar.
EOF
