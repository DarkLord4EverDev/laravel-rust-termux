#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
bash scripts/termux-check.sh
if [ ! -f .env ]; then
  printf 'Missing .env. Run bash scripts/termux-install.sh first.\n' >&2
  exit 1
fi
mkdir -p storage/app
HOST="${HOST:-127.0.0.1}"
PORT="${PORT:-8000}"
printf 'Starting Laravel Rust at http://%s:%s\n' "$HOST" "$PORT"
exec cargo run -- serve --host "$HOST" --port "$PORT"