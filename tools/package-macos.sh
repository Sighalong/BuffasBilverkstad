#!/usr/bin/env bash
# Package the macOS build as "Buffas Bilverkstad.app" in a zip (run ./build.sh first).
#   tools/package-macos.sh v0.1.0   ->  build/pkg/BuffasBilverkstad-v0.1.0-macOS-<arch>.zip (+ .sha256)
# Checks that no local path or user name ended up in the package.
set -euo pipefail

VER=${1:?usage: tools/package-macos.sh <version tag, e.g. v0.1.0>}
ROOT=$(cd "$(dirname "$0")/.." && pwd)
SVM=$ROOT/build/scummvm-2026.4.0
[[ -x $SVM/scummvm ]] || { echo "build first: ./build.sh" >&2; exit 1; }
# The oldest macOS the app must open on (build.sh's default target)
MIN_OS=${MACOSX_DEPLOYMENT_TARGET:-11.0}
MINOS=$(vtool -show-build "$SVM/scummvm" | awk '/minos/{print $2}' | sort -V | tail -1)
[[ -n $MINOS && $(printf '%s\n%s\n' "$MINOS" "$MIN_OS" | sort -V | tail -1) == "$MIN_OS" ]] || {
	echo "the binary needs macOS ${MINOS:-unknown}, wanted $MIN_OS or older; rebuild with ./build.sh" >&2; exit 1; }
if otool -L "$SVM/scummvm" | tail -n +2 | grep -vE '^[[:space:]]*(/usr/lib/|/System/)'; then
	echo "the binary needs a library (above) that other Macs don't have" >&2; exit 1
fi
ARCH=$(lipo -archs "$SVM/scummvm")
NAME=BuffasBilverkstad-$VER-macOS-${ARCH// /-}
OUT=$ROOT/build/pkg
D=$OUT/$NAME
APP=$D/Buffas\ Bilverkstad.app

rm -rf "$D" "$OUT/$NAME.zip" "$OUT/$NAME.zip.sha256"
mkdir -p "$D/tools"

# ScummVM's own bundle layout (themes, fonts, engine data), with our binary
(cd "$SVM" && rm -rf ScummVM.app && make bundle-pack >/dev/null 2>&1 || true)
[[ -d $SVM/ScummVM.app/Contents/Resources ]] || { echo "bundle-pack failed" >&2; exit 1; }
mv "$SVM/ScummVM.app" "$APP"
mkdir -p "$APP/Contents/MacOS"
cp "$SVM/scummvm" "$APP/Contents/MacOS/scummvm"
chmod 755 "$APP/Contents/MacOS/scummvm"
strip "$APP/Contents/MacOS/scummvm"
P=$APP/Contents/Info.plist
plutil -replace CFBundleIdentifier -string io.github.sighalong.buffasbilverkstad "$P"
plutil -replace CFBundleName -string "Buffas Bilverkstad" "$P"
plutil -replace CFBundleDisplayName -string "Buffas Bilverkstad" "$P" 2>/dev/null ||
	plutil -insert CFBundleDisplayName -string "Buffas Bilverkstad" "$P"
plutil -replace LSMinimumSystemVersion -string "$MIN_OS" "$P"
codesign -s - --deep --force "$APP"

cp "$ROOT"/{LICENSE,README.md,INSTALL.md,CHANGELOG.md,run.sh} "$D/"
cp "$ROOT/tools/cap-log.pl" "$D/tools/"
cp "$ROOT/tools/copy-game-from-iso.sh" "$D/Copy game from ISO.command"
chmod 755 "$D/Copy game from ISO.command"
"$ROOT/tools/source-note.sh" "$VER" > "$D/SOURCE.txt"

# Nothing personal or local may ship
ME=$(id -un)
[[ -z ${GITHUB_ACTIONS:-} ]] || ME=NO-NAME # the user there is "runner" or "root", ordinary words
if grep -rlaE "/User[s]/|/hom[e]/|$ME" "$D"; then
	echo "local path or user name found in the package (above); not zipping" >&2
	exit 1
fi

(cd "$OUT" && ditto -c -k --keepParent "$NAME" "$NAME.zip" && shasum -a 256 "$NAME.zip" > "$NAME.zip.sha256")
echo "Packaged $OUT/$NAME.zip"
cat "$OUT/$NAME.zip.sha256"
