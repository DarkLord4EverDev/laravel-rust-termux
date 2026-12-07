#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
bash scripts/termux-check.sh

printf '\nInstalling native build dependencies...\n'
pkg update
pkg install -y rust clang make pkg-config openssl sqlite

if [ ! -f .env ]; then
  cp .env.example .env
  printf '\nCreated .env from .env.example.\n'
fi
mkdir -p storage/app

printf '\nBuilding Laravel Rust application...\n'
cargo build --bin laravel-rust-skeleton

if grep -q '^APP_KEY=$' .env; then
  printf '\nGenerating application key...\n'
  cargo run -- key:generate
fi

printf '\nRunning database migrations...\n'
cargo run -- migrate
printf '\nInstallation complete. Start with: bash scripts/termux-start.sh\n'