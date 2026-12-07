#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
bash scripts/termux-check.sh

APP_NAME="laravel-rust-skeleton"
APP_BIN="$ROOT/bin/$APP_NAME"
RELEASE_ASSET="${APP_NAME}-aarch64-linux-android"
RELEASE_URL="https://github.com/DarkLord4EverDev/laravel-rust-termux/releases/latest/download/$RELEASE_ASSET"

printf '\nPreparing Termux dependencies...\n'
pkg update
pkg install -y curl openssl sqlite

if [ ! -f .env ]; then
  cp .env.example .env
  printf 'Created .env from .env.example.\n'
fi
mkdir -p storage/app bin

choose_build_mode() {
  if [ "${LARAVEL_RUST_BUILD_MODE:-}" = source ] || [ "${LARAVEL_RUST_BUILD_MODE:-}" = binary ]; then
    printf '%s' "$LARAVEL_RUST_BUILD_MODE"
    return
  fi
  printf '\nChoose how to install the application:\n'
  printf '  1) Use a prebuilt Android ARM64 binary (if published)\n'
  printf '  2) Compile on this device with Cargo\n'
  printf 'Select [1/2] (default: 2): '
  if [ ! -r /dev/tty ]; then printf 'source\n'; return; fi
  local choice
  read -r choice </dev/tty
  case "$choice" in
    1) printf 'binary\n' ;;
    2|'') printf 'source\n' ;;
    *) printf 'Invalid selection.\n' >&2; return 1 ;;
  esac
}

MODE="$(choose_build_mode)"
case "$MODE" in
  binary)
    printf '\nLooking for the latest Android ARM64 release asset...\n'
    if curl -fL --retry 2 --progress-bar "$RELEASE_URL" -o "$APP_BIN.tmp"; then
      mv "$APP_BIN.tmp" "$APP_BIN"
      chmod 700 "$APP_BIN"
      printf 'Installed prebuilt binary: %s\n' "$RELEASE_ASSET"
    else
      rm -f "$APP_BIN.tmp"
      printf '\nNo compatible prebuilt binary is published yet.\n'
      printf 'Falling back to on-device compilation.\n'
      MODE=source
    fi
    ;;
  source) ;;
  *) printf 'Unknown LARAVEL_RUST_BUILD_MODE: %s (use source or binary).\n' "$MODE" >&2; exit 1 ;;
esac

if [ "$MODE" = source ]; then
  printf '\nInstalling on-device build dependencies...\n'
  pkg install -y rust clang make pkg-config
  printf '\nCompiling for this Termux device (this may take a while)...\n'
  cargo build --release --bin "$APP_NAME"
  cp "target/release/$APP_NAME" "$APP_BIN"
  chmod 700 "$APP_BIN"
fi

if grep -q '^APP_KEY=$' .env; then
  printf '\nGenerating application key...\n'
  "$APP_BIN" key:generate
fi

printf '\nRunning database migrations...\n'
"$APP_BIN" migrate
printf '\nInstallation complete. Start with: bash scripts/termux-start.sh\n'
