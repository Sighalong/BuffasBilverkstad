#!/bin/sh
# Refuse to commit personal data: local paths, user/host names, keys, or a non-noreply author email.
# Repo-specific patterns (host names etc.) live in .privacy-patterns (gitignored, one ERE per line),
# so this script never contains them itself.
#   tools/privacy-check.sh          check staged files (used by .githooks/pre-commit)
#   tools/privacy-check.sh --all    check every tracked file
set -eu
cd "$(git rev-parse --show-toplevel)"
fail=0

email=$(git config user.email || true)
case "$email" in
	*@users.noreply.github.com) ;;
	*) echo "privacy: author email '$email' is not a GitHub noreply address" >&2; fail=1 ;;
esac

if [ "${1:-}" = "--all" ]; then files=$(git ls-files); else files=$(git diff --cached --name-only --diff-filter=ACMR); fi
pat="/Users/|/home/|$(id -un)|@icloud\.com|@me\.com|@gmail\.com|[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+|\.ts\.net|PRIVATE KEY"
if [ -f .privacy-patterns ]; then
	extra=$(grep -vE '^[[:space:]]*(#|$)' .privacy-patterns | paste -sd'|' -)
	[ -n "$extra" ] && pat="$pat|$extra"
else
	echo "privacy: .privacy-patterns missing (host/user names not checked)" >&2; fail=1
fi
for f in $files; do
	[ "$f" = tools/privacy-check.sh ] && continue
	hits=$( { git show ":$f" 2>/dev/null || cat "$f"; } | grep -naIiE "$pat" | grep -vE '127\.0\.0\.|0\.0\.0\.0|10\.0\.0\.0/8|172\.16\.0\.0/12|192\.168\.0\.0/16|169\.254\.0\.0/16|100\.64\.0\.0/10' || true)
	[ -z "$hits" ] || { echo "$hits" | sed "s|^|$f:|" >&2; fail=1; }
done

for f in $files; do
	case "$f" in
		*.sqlite|*.sqlite-*|*.db|data/*|*.log|deploy.env|CLAUDE.local.md|.privacy-patterns)
			echo "privacy: $f must not be committed" >&2; fail=1 ;;
	esac
done

[ $fail -eq 0 ] || { echo "privacy check failed (above); nothing committed" >&2; exit 1; }
