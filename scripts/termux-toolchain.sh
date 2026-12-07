#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

fail() { printf '\nError: %s\n' "$*" >&2; exit 1; }
note() { printf '\n==> %s\n' "$*"; }
ok() { printf '  [ok] %s\n' "$*"; }

[ -n "${PREFIX:-}" ] || fail 'Run this installer inside Termux on Android.'
case "$PREFIX" in
  /data/data/com.termux/files/usr|/data/user/0/com.termux/files/usr) ;;
  *) fail "Unexpected Termux prefix: $PREFIX" ;;
esac
command -v pkg >/dev/null 2>&1 || fail 'Termux pkg is unavailable.'

ARCH="$(uname -m)"
case "$ARCH" in
  aarch64|arm64) ;;
  *) fail "Unsupported architecture: $ARCH. The current Termux target is Android ARM64." ;;
esac

printf '\nLaravel Rust · Termux installer\n'
printf '  Target: %s-linux-android\n  Prefix: %s\n' "$ARCH" "$PREFIX"

note 'Updating Termux package indexes'
pkg update -y

note 'Installing Laravel Rust prerequisites'
pkg install -y clang curl git libsqlite make nodejs-lts openssl pkg-config rust sqlite xz-utils

for command_name in git rustc cargo node npm curl tar xz; do
  command -v "$command_name" >/dev/null 2>&1 || fail "Required command is missing after installation: $command_name"
done

note 'Checking installed prerequisites'
printf '  Git:    %s\n' "$(git --version)"
printf '  Rust:   %s\n' "$(rustc --version)"
printf '  Cargo:  %s\n' "$(cargo --version)"
printf '  Node:   %s\n' "$(node --version)"
printf '  npm:    %s\n' "$(npm --version)"
ok 'Termux prerequisites are installed.'

note 'Checking for the official Laravel CLI'
if [ -x "$HOME/.laravel/bin/laravel" ] && "$HOME/.laravel/bin/laravel" --version 2>&1 | grep -qi 'Laravel CLI'; then
  ok "Official Laravel CLI is already installed: $("$HOME/.laravel/bin/laravel" --version 2>&1 | head -n 1)"
  exit 0
fi

API_URL='https://api.github.com/repos/laravel/cli-releases/releases/latest'
RELEASE_JSON="$(mktemp)"
INSTALLER="$(mktemp)"
cleanup() { rm -f "$RELEASE_JSON" "$INSTALLER"; }
trap cleanup EXIT

HTTP_STATUS="$(curl -sS --retry 2 -A 'Laravel-Rust-Termux-Installer' -H 'Accept: application/vnd.github+json' -o "$RELEASE_JSON" -w '%{http_code}' "$API_URL" || true)"
[ "$HTTP_STATUS" = '200' ] || fail "Could not query Laravel CLI releases (HTTP ${HTTP_STATUS:-unknown}). No CLI installation was attempted."

RELEASE_TAG="$(sed -nE 's/^[[:space:]]*"tag_name":[[:space:]]*"([^"]+)".*/\1/p' "$RELEASE_JSON" | head -n 1)"
[ -n "$RELEASE_TAG" ] || fail 'Could not determine the latest official Laravel CLI release tag.'

ANDROID_ASSET="laravel-cli-aarch64-linux-android.tar.xz"
if ! grep -Fq "\"name\": \"$ANDROID_ASSET\"" "$RELEASE_JSON"; then
  printf '\nLaravel CLI %s does not publish an Android ARM64 (Bionic) binary.\n' "$RELEASE_TAG" >&2
  printf 'The available Linux ARM64 GNU binary is not a native Termux replacement.\n' >&2
  printf 'No substitute laravel command has been installed.\n' >&2
  printf '\nTermux prerequisites are ready, but the official Laravel CLI is still required\n' >&2
  printf 'for the documented Laravel Rust workflow.\n' >&2
  exit 1
fi

note "Installing the official Laravel CLI $RELEASE_TAG"
INSTALLER_URL="https://github.com/laravel/cli-releases/releases/download/$RELEASE_TAG/laravel-cli-installer.sh"
curl -fL --retry 2 --progress-bar "$INSTALLER_URL" -o "$INSTALLER"
sh "$INSTALLER"

CLI="$HOME/.laravel/bin/laravel"
[ -x "$CLI" ] || fail "Laravel's installer finished, but $CLI was not created."
"$CLI" --version 2>&1 | grep -qi 'Laravel CLI' || fail 'The installed executable did not identify itself as the official Laravel CLI.'
ok "$("$CLI" --version 2>&1 | head -n 1)"

printf '\nInstallation complete. Open a new Termux session, then run:\n'
printf '  laravel --version\n'
