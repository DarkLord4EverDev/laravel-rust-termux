#!/usr/bin/env bash
set -Eeuo pipefail
fail() { printf '\nError: %s\n' "$*" >&2; exit 1; }
[ -n "${PREFIX:-}" ] || fail "Run this script inside Termux."
case "$PREFIX" in /data/data/com.termux/files/usr|/data/user/0/com.termux/files/usr) ;; *) fail "Unexpected Termux prefix: $PREFIX" ;; esac
[ "$(uname -m)" = aarch64 ] || fail "Only Android ARM64 is supported."
command -v cargo >/dev/null 2>&1 || fail "Install Rust first: pkg install rust."
command -v git >/dev/null 2>&1 || fail "Install Git first: pkg install git."
command -v pkg >/dev/null 2>&1 || fail "Termux pkg is unavailable."

APP_NAME="${1:-laravel-rust-app}"
case "$APP_NAME" in ""|.*|*/*) fail "Pass a simple new directory name without slashes." ;; esac
APP_DIR="$PWD/$APP_NAME"
[ ! -e "$APP_DIR" ] || fail "$APP_DIR already exists; refusing to overwrite it."

printf 'Preparing the native Bionic build dependencies.\\n'
pkg install -y clang make openssl pkg-config sqlite

printf 'Laravel Rust · native Termux source build\nTarget: aarch64-linux-android (Bionic)\nProject: %s\n' "$APP_DIR"
git clone --depth 1 https://github.com/laravel/rust.git "$APP_DIR"
cd "$APP_DIR"
grep -q 'database-postgres' Cargo.toml || fail "Upstream manifest changed; inspect the database features before adapting."
sed -i 's/"database-postgres"/"database-sqlite"/g' Cargo.toml
mkdir -p storage/app
if [ -f .env.example ] && [ ! -f .env ]; then cp .env.example .env; fi
if [ -f .env ]; then
    for setting in 'DB_CONNECTION=sqlite' 'DATABASE_URL=sqlite://storage/app/database.sqlite?mode=rwc'; do
        key="${setting%%=*}"
        if grep -q "^$key=" .env; then sed -i "s|^$key=.*|$setting|" .env; else printf '%s\n' "$setting" >> .env; fi
    done
fi
printf '\nBuilding with Termux Rust (Bionic); no glibc or patchelf is used.\n'
cargo build
printf '\nBuild complete. Run cargo run -- migrate, then cargo run.\n'
printf 'This source path builds the application skeleton, not the Laravel CLI.\n'
