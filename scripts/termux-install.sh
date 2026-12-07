#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

fail() { printf '\nError: %s\n' "$*" >&2; exit 1; }
note() { printf '\n==> %s\n' "$*"; }
ok() { printf '  [ok] %s\n' "$*"; }

bash scripts/termux-check.sh
[ "$(uname -m)" = aarch64 ] || fail 'Prebuilt releases currently target aarch64 Android only.'

APP_NAME="laravel-rust-skeleton"
APP_BIN="$ROOT/bin/$APP_NAME"
ASSET="laravel-rust-termux-aarch64-linux-android.tar.gz"
RELEASE_URL="https://github.com/DarkLord4EverDev/laravel-rust-termux/releases/latest/download/$ASSET"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

note 'Installing runtime dependencies'
pkg update -y
pkg install -y ca-certificates curl sqlite

note 'Downloading the CI-built Android ARM64 release'
if ! curl -fL --retry 2 --progress-bar "$RELEASE_URL" -o "$TMP_DIR/$ASSET"; then
  fail "No published Android release asset was found. Check GitHub Actions and releases: https://github.com/DarkLord4EverDev/laravel-rust-termux/releases"
fi

note 'Installing application binary and frontend assets'
tar -tzf "$TMP_DIR/$ASSET" >/dev/null || fail 'Downloaded release archive is invalid.'
tar -xzf "$TMP_DIR/$ASSET" -C "$TMP_DIR"
[ -x "$TMP_DIR/bin/$APP_NAME" ] || fail 'Release archive does not contain the Android application binary.'
mkdir -p "$ROOT/bin" "$ROOT/public"
install -m 700 "$TMP_DIR/bin/$APP_NAME" "$APP_BIN"
[ -d "$TMP_DIR/public/build" ] || fail 'Release archive does not contain the compiled frontend assets.'
rm -rf "$ROOT/public/build"
cp -a "$TMP_DIR/public/build" "$ROOT/public/build"
ok 'Installed CI-built aarch64-linux-android application and frontend assets.'

if [ ! -f .env ]; then
  cp .env.example .env
  printf 'Created .env from .env.example.\n'
fi
mkdir -p storage/app

if grep -q '^APP_KEY=$' .env; then
  note 'Generating application key'
  "$APP_BIN" key:generate
fi

note 'Running database migrations'
"$APP_BIN" migrate

printf '\nInstallation complete.\n'
printf 'Start the application with: bash scripts/termux-start.sh\n'
printf 'Builds are produced by GitHub Actions; this device did not compile the application.\n'
