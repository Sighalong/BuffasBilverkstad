#!/usr/bin/env bash
# Package a Linux or Windows (MSYS2 MINGW64) build (run ./build.sh first).
#   tools/package-generic.sh v1.0.0
#     Linux:   build/pkg/BuffasBilverkstad-v1.0.0-Linux-<arch>.tar.gz (+ .sha256)
#     Windows: build/pkg/BuffasBilverkstad-v1.0.0-Windows-<arch>.zip (+ .sha256), with the DLLs it needs
# Starts the packaged program once (--version) and checks that no local path or game file ended up in it.
set -euo pipefail

VER=${1:?usage: tools/package-generic.sh <version tag, e.g. v1.0.0>}
ROOT=$(cd "$(dirname "$0")/.." && pwd)
SVM=$ROOT/build/scummvm-2026.4.0
OUT=$ROOT/build/pkg
ARCH=$(uname -m)
case $(uname -s) in
	Linux) OS=Linux EXE=scummvm ;;
	MINGW64*) OS=Windows EXE=scummvm.exe ;;
	*) echo "only for Linux and the MSYS2 MINGW64 shell (macOS: tools/package-macos.sh)" >&2; exit 1 ;;
esac
[[ -x $SVM/$EXE ]] || { echo "build first: ./build.sh" >&2; exit 1; }
NAME=BuffasBilverkstad-$VER-$OS-$ARCH
D=$OUT/$NAME
rm -rf "$D" "$OUT/$NAME".*
mkdir -p "$D"

# ScummVM's own layout: program, themes, fonts, engine data, licences
(cd "$SVM" && rm -rf dist-generic && make dist-generic >/dev/null)
G=$SVM/dist-generic/scummvm
mv "$G/doc" "$D/scummvm-doc"
if [[ $OS == Windows ]]; then
	# Windows looks for its data next to the program
	mkdir "$D/Buffas Bilverkstad"
	mv "$G"/data/* "$D/Buffas Bilverkstad/"
	mv "$G/$EXE" "$D/Buffas Bilverkstad/Buffas Bilverkstad.exe"
	ldd "$D/Buffas Bilverkstad/Buffas Bilverkstad.exe" | awk '$3 ~ /^\/mingw64\//{print $3}' | sort -u |
		while read -r dll; do cp "$dll" "$D/Buffas Bilverkstad/"; done
	# Without MSYS2 on the PATH, as on a player's computer. A missing DLL or an error may open a window and wait.
	(cd "$D/Buffas Bilverkstad" && PATH=/c/Windows/System32:/c/Windows SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy \
		/usr/bin/timeout -k 5 60 ./Buffas\ Bilverkstad.exe --version < /dev/null) || {
		echo "the packaged program didn't start; it has these DLLs, and needs these:" >&2
		(cd "$D/Buffas Bilverkstad" && ls ./*.dll && objdump -p ./*.exe ./*.dll | sed -n 's/.*DLL Name: //p' | sort -fu) >&2
		exit 1
	}
else
	mv "$G/data" "$D/data"
	mv "$G/$EXE" "$D/data/scummvm"
	cp "$ROOT/tools/linux-start.sh" "$D/buffas-bilverkstad"
	cp "$ROOT/tools/copy-game-from-iso.sh" "$D/"
	chmod 755 "$D/buffas-bilverkstad" "$D/copy-game-from-iso.sh" "$D/data/scummvm"
	LIBS=$(readelf -d "$D/data/scummvm" | sed -n 's/.*(NEEDED).*\[\(.*\)\]/\1/p')
	echo "Libraries it needs:" $LIBS
	if grep -vE '^(libSDL2-2\.0|libz|libstdc\+\+|libm|libc|libgcc_s|libpthread|libdl|ld-linux.*)\.so' <<<"$LIBS"; then
		echo "the program needs a library (above) that many systems don't have" >&2
		exit 1
	fi
	SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy "$D/buffas-bilverkstad" --version # no screen needed
fi
rm -rf "$SVM/dist-generic"
cp "$ROOT"/{LICENSE,README.md,INSTALL.md,CHANGELOG.md} "$D/"
"$ROOT/tools/source-note.sh" "$VER" > "$D/SOURCE.txt"

ME=$(id -un)
[[ -z ${GITHUB_ACTIONS:-} ]] || ME=NO-NAME # the user there is "runner" or "root", ordinary words
if grep -rlaE "/User[s]/|/hom[e]/[a-z]|$ME" "$D" | grep -v 'scummvm-doc'; then
	echo "local path or user name found in the package (above); not packing" >&2
	exit 1
fi
if find "$D" -iname '*.dxr' -o -iname '*.cxt' -o -iname '*.cst' -o -iname '*.x32' -o -iname '*.iso' -o -iname 'mulle32*' | grep .; then
	echo "game file found in the package (above); not packing" >&2
	exit 1
fi

cd "$OUT"
if [[ $OS == Windows ]]; then F=$NAME.zip; zip -qr "$F" "$NAME"; else F=$NAME.tar.gz; tar czf "$F" "$NAME"; fi
sha256sum "$F" > "$F.sha256"
echo "Packaged build/pkg/$F"
cat "$F.sha256"
