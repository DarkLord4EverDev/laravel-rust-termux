#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

fail() { printf 'Error: %s\n' "$*" >&2; exit 1; }

[ -n "${PREFIX:-}" ] || fail 'PREFIX is unset; run this inside Termux.'
case "$PREFIX" in
  /data/data/com.termux/files/usr|/data/user/0/com.termux/files/usr) ;;
  *) fail "Unexpected PREFIX: $PREFIX. Run this script inside Termux." ;;
esac
[ "$(uname -s)" = Linux ] || fail 'Expected Linux kernel environment.'
ARCH="$(uname -m)"
case "$ARCH" in
  aarch64|arm64) ;;
  *) printf 'Warning: %s is not the currently tested architecture (aarch64).\n' "$ARCH" ;;
esac
command -v pkg >/dev/null 2>&1 || fail 'Termux pkg command not found.'
printf 'Termux environment detected.\nArchitecture: %s\nPrefix: %s\n' "$ARCH" "$PREFIX"
printf 'Note: native Android ARM64 is the currently tested target.\n'