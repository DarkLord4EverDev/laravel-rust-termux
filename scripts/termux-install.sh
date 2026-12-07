#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

fail() { printf '\nError: %s\n' "$*" >&2; exit 1; }
note() { printf '\n==> %s\n' "$*"; }
warn() { printf '  [!] %s\n' "$*" >&2; }
ok() { printf '  [ok] %s\n' "$*"; }

bash scripts/termux-check.sh

APP_NAME="laravel-rust-skeleton"
APP_BIN="$ROOT/bin/$APP_NAME"

note 'Installing native Termux build dependencies'
pkg update -y
pkg install -y clang curl git libsqlite make nodejs-lts openssl pkg-config rust sqlite

for command_name in cargo rustc clang node npm git; do
  command -v "$command_name" >/dev/null 2>&1 || fail "Required command is missing: $command_name"
done

printf '  Rust:  %s\n' "$(rustc --version)"
printf '  Cargo: %s\n' "$(cargo --version)"
printf '  Node:  %s\n' "$(node --version)"
printf '  npm:   %s\n' "$(npm --version)"

if [ ! -f .env ]; then
  cp .env.example .env
  printf '\nCreated .env from .env.example.\n'
fi
mkdir -p storage/app bin

note 'Building the Laravel Rust application natively for Android'
printf 'This compiles the framework dependency and the official application skeleton for Termux.\n'
cargo build --release --bin "$APP_NAME"
[ -x "target/release/$APP_NAME" ] || fail 'Cargo finished without producing the application binary.'
install -m 700 "target/release/$APP_NAME" "$APP_BIN"
ok 'Native Android application binary built.'

if [ "${SKIP_FRONTEND:-0}" != 1 ]; then
  note 'Installing the official frontend dependencies'
  if npm ci; then
    if npm run build; then
      ok 'Vite Plus production frontend build completed.'
    else
      warn 'The Rust application is built, but the Vite Plus production build failed.'
      warn 'Capture the npm error output; frontend compatibility is not yet established.'
    fi
  else
    warn 'npm ci could not install the official frontend dependencies on this Termux environment.'
    warn 'The Rust application is built; frontend compatibility is not yet established.'
  fi
else
  warn 'Frontend installation skipped because SKIP_FRONTEND=1.'
fi

if grep -q '^APP_KEY=$' .env; then
  note 'Generating the application key'
  "$APP_BIN" key:generate
fi

note 'Running database migrations'
"$APP_BIN" migrate

printf '\nInstallation complete.\n'
printf 'Start the application with: bash scripts/termux-start.sh\n'
printf 'This installs/builds the Laravel Rust application skeleton; it does not install the separate Laravel CLI.\n'
